import { Request, Response } from 'express';
import { Prisma, Mode } from '@prisma/client';
import { prisma } from '../db/prisma';
import { generateWorkout } from '../services/workoutGenerator';
import { formatMessages, sendEmail, sendSms } from '../services/notificationService';

export async function generateOnDemand(req: Request, res: Response) {
  const { userId } = req.body;
  try {
    const preference = await prisma.preference.findUniqueOrThrow({ where: { userId } });
    const recent = await prisma.workout.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 5
    });
    const blockedCategories = recent
      .filter((w) => Date.now() - w.createdAt.getTime() < 1000 * 60 * 60 * 48)
      .map((w) => w.category);

    // Resolve AUTO mode to DESK or GYM based on last workout
    let selectedMode = preference.mode;
    if (preference.mode === Mode.AUTO) {
      const lastMode = recent[0]?.mode ?? Mode.DESK;
      selectedMode = lastMode === Mode.DESK ? Mode.GYM : Mode.DESK;
    }

    const payload = await generateWorkout({
      userId,
      mode: selectedMode,
      preferredType: preference.workoutType,
      intensity: preference.intensity,
      lastMuscleGroups: blockedCategories,
      blockedCategories,
      targetDuration: preference.lengthMinutes
    });

    const workout = await prisma.workout.create({
      data: {
        userId,
        mode: selectedMode,
        category: payload.exercises?.[0]?.category ?? 'Full Body',
        workoutType: preference.workoutType,
        payload: payload as Prisma.InputJsonValue
      },
      include: { user: true }
    });

    // Send email/SMS immediately for on-demand workouts
    try {
      const formatted = await formatMessages(JSON.stringify(workout.payload));
      
      if (preference.emailEnabled && workout.user.email) {
        await sendEmail(workout.user.email, formatted.email_subject, formatted.email_html);
        
        // Update workout as delivered
        await prisma.workout.update({
          where: { id: workout.id },
          data: { deliveredAt: new Date() }
        });

        // Create delivery log
        await prisma.deliveryLog.create({
          data: {
            userId: workout.userId,
            workoutId: workout.id,
            channel: 'EMAIL',
            status: 'SENT',
            sentAt: new Date(),
            scheduledFor: new Date(),
            meta: formatted
          }
        });
      }
      
      if (preference.smsEnabled && workout.user.phone) {
        await sendSms(workout.user.phone, formatted.sms_text);
      }
    } catch (deliveryError) {
      console.error('Failed to send workout email:', deliveryError);
      // Don't fail the request if email fails, just log it
    }

    res.status(201).json(workout);
  } catch (error) {
    res.status(500).json({ error: 'Failed to generate workout', details: (error as Error).message });
  }
}

export async function getHistory(req: Request, res: Response) {
  try {
    const { userId } = req.query;
    if (!userId || typeof userId !== 'string') {
      return res.status(400).json({ error: 'userId required' });
    }
    const workouts = await prisma.workout.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 20
    });
    res.json(workouts);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch history', details: (error as Error).message });
  }
}

export async function regenerateTodayWorkout(req: Request, res: Response) {
  const { userId } = req.body;
  console.log('Regenerate workout request for userId:', userId);
  try {
    if (!userId) {
      return res.status(400).json({ error: 'userId is required' });
    }
    // Get start and end of today
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    // Find all workouts created today
    const todayWorkouts = await prisma.workout.findMany({
      where: {
        userId,
        createdAt: {
          gte: today,
          lt: tomorrow
        }
      }
    });

    // Delete associated delivery logs first (foreign key constraint)
    if (todayWorkouts.length > 0) {
      const workoutIds = todayWorkouts.map(w => w.id);
      await prisma.deliveryLog.deleteMany({
        where: {
          workoutId: { in: workoutIds }
        }
      });

      // Delete today's workouts
      await prisma.workout.deleteMany({
        where: {
          userId,
          createdAt: {
            gte: today,
            lt: tomorrow
          }
        }
      });
    }

    // Get user preferences
    const preference = await prisma.preference.findUniqueOrThrow({ where: { userId } });
    
    // Get recent workouts (excluding today's which we just deleted) for blocking categories
    const recent = await prisma.workout.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 5
    });
    const blockedCategories = recent
      .filter((w) => Date.now() - w.createdAt.getTime() < 1000 * 60 * 60 * 48)
      .map((w) => w.category);

    // Resolve AUTO mode to DESK or GYM based on last workout
    let selectedMode = preference.mode;
    if (preference.mode === Mode.AUTO) {
      const lastMode = recent[0]?.mode ?? Mode.DESK;
      selectedMode = lastMode === Mode.DESK ? Mode.GYM : Mode.DESK;
    }

    // Generate new workout
    const payload = await generateWorkout({
      userId,
      mode: selectedMode,
      preferredType: preference.workoutType,
      intensity: preference.intensity,
      lastMuscleGroups: blockedCategories,
      blockedCategories,
      targetDuration: preference.lengthMinutes
    });

    const workout = await prisma.workout.create({
      data: {
        userId,
        mode: selectedMode,
        category: payload.exercises?.[0]?.category ?? 'Full Body',
        workoutType: preference.workoutType,
        payload: payload as Prisma.InputJsonValue
      },
      include: { user: true }
    });

    // Send email/SMS immediately
    try {
      const formatted = await formatMessages(JSON.stringify(workout.payload));
      
      if (preference.emailEnabled && workout.user.email) {
        await sendEmail(workout.user.email, formatted.email_subject, formatted.email_html);
        
        // Update workout as delivered
        await prisma.workout.update({
          where: { id: workout.id },
          data: { deliveredAt: new Date() }
        });

        // Create delivery log
        await prisma.deliveryLog.create({
          data: {
            userId: workout.userId,
            workoutId: workout.id,
            channel: 'EMAIL',
            status: 'SENT',
            sentAt: new Date(),
            scheduledFor: new Date(),
            meta: formatted
          }
        });
      }
      
      if (preference.smsEnabled && workout.user.phone) {
        await sendSms(workout.user.phone, formatted.sms_text);
      }
    } catch (deliveryError) {
      console.error('Failed to send workout email:', deliveryError);
      // Don't fail the request if email fails, just log it
    }

    console.log('Workout regenerated successfully:', workout.id);
    res.status(201).json({ 
      success: true,
      workout,
      deletedCount: todayWorkouts.length,
      message: `Deleted ${todayWorkouts.length} workout(s) from today and created a new one`
    });
  } catch (error) {
    console.error('Error regenerating workout:', error);
    res.status(500).json({ error: 'Failed to regenerate workout', details: (error as Error).message });
  }
}

export async function sendExistingWorkout(req: Request, res: Response) {
  try {
    const { workoutId } = req.body;
    if (!workoutId) {
      return res.status(400).json({ error: 'workoutId required' });
    }

    const workout = await prisma.workout.findUniqueOrThrow({
      where: { id: workoutId },
      include: { user: { include: { preferences: true } } }
    });

    const preference = workout.user.preferences;
    if (!preference) {
      return res.status(400).json({ error: 'User preferences not found' });
    }

    if (!preference.emailEnabled) {
      return res.status(400).json({ error: 'Email is not enabled for this user' });
    }

    if (!workout.user.email) {
      return res.status(400).json({ error: 'User email not found' });
    }

    const formatted = await formatMessages(JSON.stringify(workout.payload));
    
    await sendEmail(workout.user.email, formatted.email_subject, formatted.email_html);
    
    // Update workout as delivered
    await prisma.workout.update({
      where: { id: workout.id },
      data: { deliveredAt: new Date() }
    });

    // Create delivery log
    const existingLog = await prisma.deliveryLog.findFirst({
      where: {
        workoutId: workout.id,
        channel: 'EMAIL'
      }
    });

    if (existingLog) {
      await prisma.deliveryLog.update({
        where: { id: existingLog.id },
        data: {
          status: 'SENT',
          sentAt: new Date(),
          meta: formatted
        }
      });
    } else {
      await prisma.deliveryLog.create({
        data: {
          userId: workout.userId,
          workoutId: workout.id,
          channel: 'EMAIL',
          status: 'SENT',
          sentAt: new Date(),
          scheduledFor: new Date(),
          meta: formatted
        }
      });
    }

    res.json({ success: true, message: 'Workout sent successfully' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to send workout', details: (error as Error).message });
  }
}

export async function completeWorkout(req: Request, res: Response) {
  try {
    const { workoutId } = req.body;
    if (!workoutId) {
      return res.status(400).json({ error: 'workoutId required' });
    }

    const workout = await prisma.workout.update({
      where: { id: workoutId },
      data: { completedAt: new Date() }
    });

    res.json({ success: true, workout });
  } catch (error) {
    res.status(500).json({ error: 'Failed to mark workout complete', details: (error as Error).message });
  }
}

