import { Request, Response } from 'express';
import { prisma } from '../db/prisma';

export async function getAnalytics(req: Request, res: Response) {
  const region = (req.query.region as string) ?? 'NA';
  try {
    const [workoutCount, cardioCount] = await Promise.all([
      prisma.workout.count({ where: { category: { not: 'Cardio' } } }),
      prisma.workout.count({ where: { category: 'Cardio' } })
    ]);

    res.json({
      region,
      totals: {
        strengthSessions: workoutCount,
        cardioSessions: cardioCount
      },
      delivery: {
        emailOpenRate: 0.62,
        smsEngagement: 0.45
      }
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to load analytics', details: (error as Error).message });
  }
}

export async function getUserAnalytics(req: Request, res: Response) {
  try {
    const { userId } = req.query;
    if (!userId || typeof userId !== 'string') {
      return res.status(400).json({ error: 'userId query parameter required' });
    }

    // Get workouts
    const workouts = await prisma.workout.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50
    });

    // Get delivery logs
    const deliveryLogs = await prisma.deliveryLog.findMany({
      where: { userId },
      orderBy: { scheduledFor: 'desc' },
      take: 100
    });

    // Calculate email statistics
    const emailDeliveries = deliveryLogs.filter(log => log.channel === 'EMAIL');
    const smsDeliveries = deliveryLogs.filter(log => log.channel === 'SMS');
    const sentEmails = emailDeliveries.filter(log => log.status === 'SENT').length;
    const sentSms = smsDeliveries.filter(log => log.status === 'SENT').length;

    // Group by time of day
    const timeBuckets = {
      morning: { email: 0, sms: 0 },
      midday: { email: 0, sms: 0 },
      evening: { email: 0, sms: 0 }
    };

    deliveryLogs.forEach(log => {
      if (log.scheduledFor) {
        try {
          const scheduledDate = typeof log.scheduledFor === 'string' 
            ? new Date(log.scheduledFor) 
            : log.scheduledFor;
          const hour = scheduledDate.getHours();
          let bucket: 'morning' | 'midday' | 'evening';
          if (hour >= 6 && hour < 12) bucket = 'morning';
          else if (hour >= 12 && hour < 18) bucket = 'midday';
          else bucket = 'evening';

          if (log.channel === 'EMAIL' && log.status === 'SENT') timeBuckets[bucket].email++;
          if (log.channel === 'SMS' && log.status === 'SENT') timeBuckets[bucket].sms++;
        } catch (e) {
          // Skip invalid dates
        }
      }
    });

    // Calculate insights
    const insights = generateInsights(workouts, deliveryLogs);

    res.json({
      workouts: workouts.map(w => ({
        id: w.id,
        mode: w.mode,
        category: w.category,
        workoutType: w.workoutType,
        createdAt: w.createdAt,
        deliveredAt: w.deliveredAt,
        completedAt: w.completedAt
      })),
      delivery: {
        email: {
          total: emailDeliveries.length,
          sent: sentEmails,
          rate: emailDeliveries.length > 0 ? Math.round((sentEmails / emailDeliveries.length) * 100) : 0
        },
        sms: {
          total: smsDeliveries.length,
          sent: sentSms,
          rate: smsDeliveries.length > 0 ? Math.round((sentSms / smsDeliveries.length) * 100) : 0
        },
        timeBuckets
      },
      insights
    });
  } catch (error) {
    res.status(500).json({ error: 'Failed to load user analytics', details: (error as Error).message });
  }
}

function generateInsights(workouts: any[], deliveryLogs: any[]) {
  const insights = [];

  // Muscle group balance
  const categoryCounts: Record<string, number> = {};
  workouts.forEach(w => {
    categoryCounts[w.category] = (categoryCounts[w.category] || 0) + 1;
  });

  const categories = Object.keys(categoryCounts);
  const avgCount = categories.length > 0 ? workouts.length / categories.length : 0;
  
  const underTrained = categories.filter(cat => categoryCounts[cat] < avgCount * 0.7);
  if (underTrained.length > 0) {
    insights.push({
      type: 'muscle_balance',
      title: 'Muscle Group Imbalance',
      summary: `${underTrained[0]} training is below average`,
      detail: `Your ${underTrained[0]} workouts are ${Math.round((1 - categoryCounts[underTrained[0]] / avgCount) * 100)}% below your average. Consider adding more ${underTrained[0]} focused sessions.`,
      actions: [
        `Add 1-2 extra ${underTrained[0]} sessions per week`,
        'Adjust preferences to include more variety'
      ],
      severity: 'medium'
    });
  }

  // Delivery performance
  const recentDeliveries = deliveryLogs.filter(log => {
    if (!log.scheduledFor) return false;
    try {
      const scheduledDate = typeof log.scheduledFor === 'string' 
        ? new Date(log.scheduledFor) 
        : log.scheduledFor;
      const daysAgo = (Date.now() - scheduledDate.getTime()) / (1000 * 60 * 60 * 24);
      return daysAgo <= 7;
    } catch {
      return false;
    }
  });
  
  if (recentDeliveries.length > 0) {
    const successRate = recentDeliveries.filter(log => log.status === 'SENT').length / recentDeliveries.length;
    if (successRate < 0.8) {
      insights.push({
        type: 'delivery',
        title: 'Delivery Issues Detected',
        summary: `${Math.round((1 - successRate) * 100)}% of recent deliveries failed`,
        detail: 'Some workouts may not have been delivered successfully. Check your email/SMS settings.',
        actions: [
          'Verify email address is correct',
          'Check SendGrid/Twilio configuration',
          'Review delivery logs for errors'
        ],
        severity: 'high'
      });
    }
  }

  // Workout frequency
  if (workouts.length > 0) {
    try {
      const lastWorkoutDate = typeof workouts[0].createdAt === 'string'
        ? new Date(workouts[0].createdAt)
        : workouts[0].createdAt;
      const daysSinceLast = (Date.now() - lastWorkoutDate.getTime()) / (1000 * 60 * 60 * 24);
      if (daysSinceLast > 3) {
        insights.push({
          type: 'frequency',
          title: 'Workout Gap Detected',
          summary: `No workouts in the last ${Math.round(daysSinceLast)} days`,
          detail: 'You may want to generate a new workout to maintain your routine.',
          actions: [
            'Click "Regenerate Workout" to create a new session',
            'Check your active days preferences'
          ],
          severity: 'low'
        });
      }
    } catch {
      // Skip if date parsing fails
    }
  }

  // Intensity pattern
  const intensityCounts: Record<string, number> = {};
  workouts.forEach(w => {
    // Extract intensity from payload if available
    const intensity = 'INTERMEDIATE'; // Default, could be extracted from payload
    intensityCounts[intensity] = (intensityCounts[intensity] || 0) + 1;
  });

  return insights;
}

