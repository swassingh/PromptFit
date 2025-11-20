import { Queue, Worker, JobsOptions, Job } from 'bullmq';
import { randomInt } from 'crypto';
import { Mode, Prisma } from '@prisma/client';
import { prisma } from '../db/prisma';
import { generateWorkout } from './workoutGenerator';
import { formatMessages, sendEmail, sendSms } from './notificationService';

const connection = {
  connection: {
    host: process.env.REDIS_HOST ?? '127.0.0.1',
    port: Number(process.env.REDIS_PORT ?? 6379),
    ...(process.env.REDIS_PASSWORD && { password: process.env.REDIS_PASSWORD }),
    ...(process.env.REDIS_USERNAME && { username: process.env.REDIS_USERNAME })
  }
};

export const generationQueue = new Queue('workout-generation', connection);
export const deliveryQueue = new Queue('workout-delivery', connection);

export async function scheduleMidnightJob() {
  await generationQueue.add(
    'midnight-scan',
    {},
    { repeat: { pattern: process.env.MIDNIGHT_CRON ?? '0 0 * * *' } }
  );
}

new Worker(
  'workout-generation',
  async (job: Job) => {
    const users = await prisma.preference.findMany({
      include: { user: true }
    });

    const now = new Date();
    const weekday = now.toLocaleDateString('en-US', { weekday: 'short' });

    for (const preference of users) {
      if (!preference.activeDays.includes(weekday)) {
        continue;
      }

      const lastWorkouts = await prisma.workout.findMany({
        where: { userId: preference.userId },
        orderBy: { createdAt: 'desc' },
        take: 5
      });

      const blockedCategories = lastWorkouts
        .filter((w) => Date.now() - w.createdAt.getTime() < 1000 * 60 * 60 * 48)
        .map((w) => w.category);

      const selectedMode = preference.mode === Mode.AUTO ? ModeRotation.pick(lastWorkouts) : preference.mode;

      const workoutPayload = await generateWorkout({
        userId: preference.userId,
        mode: selectedMode,
        preferredType: preference.workoutType,
        intensity: preference.intensity,
        lastMuscleGroups: blockedCategories,
        blockedCategories,
        targetDuration: preference.lengthMinutes
      });

      const workout = await prisma.workout.create({
        data: {
          userId: preference.userId,
          mode: selectedMode,
          category: workoutPayload.exercises?.[0]?.category ?? 'Full Body',
          workoutType: preference.workoutType,
          payload: workoutPayload as Prisma.InputJsonValue
        }
      });

      const deliveryWindow = preference.weekdayWindow as { start: string; end: string };
      const deliveryTime = randomTimeBetween(deliveryWindow.start, deliveryWindow.end);

      const delay = deliveryTime.getTime() - Date.now();

      const jobOptions: JobsOptions = { delay: Math.max(delay, 0) };

      await deliveryQueue.add('send-delivery', { workoutId: workout.id, preferenceId: preference.id }, jobOptions);

      await prisma.deliveryLog.create({
        data: {
          userId: preference.userId,
          workoutId: workout.id,
          channel: preference.emailEnabled ? 'EMAIL' : 'SMS',
          scheduledFor: deliveryTime
        }
      });
    }
  },
  connection
);

new Worker(
  'workout-delivery',
  async (job) => {
    const { workoutId, preferenceId } = job.data as { workoutId: string; preferenceId: string };
    const workout = await prisma.workout.findUniqueOrThrow({ where: { id: workoutId }, include: { user: true } });
    const preference = await prisma.preference.findUniqueOrThrow({ where: { id: preferenceId } });

    const formatted = await formatMessages(JSON.stringify(workout.payload));

    if (preference.emailEnabled && workout.user.email) {
      await sendEmail(workout.user.email, formatted.email_subject, formatted.email_html);
    }
    if (preference.smsEnabled && workout.user.phone) {
      await sendSms(workout.user.phone, formatted.sms_text);
    }

    await prisma.workout.update({
      where: { id: workoutId },
      data: { deliveredAt: new Date() }
    });

    await prisma.deliveryLog.updateMany({
      where: { workoutId },
      data: { status: 'SENT', sentAt: new Date(), meta: formatted }
    });
  },
  connection
);

const ModeRotation = {
  pick(lastWorkouts: { mode: Mode }[]) {
    const lastMode = lastWorkouts[0]?.mode ?? Mode.DESK;
    return lastMode === Mode.DESK ? Mode.GYM : Mode.DESK;
  }
};

function randomTimeBetween(start: string, end: string) {
  const [startHours, startMinutes] = start.split(':').map(Number);
  const [endHours, endMinutes] = end.split(':').map(Number);

  const startDate = new Date();
  startDate.setHours(startHours, startMinutes, 0, 0);

  const endDate = new Date();
  endDate.setHours(endHours, endMinutes, 0, 0);

  const diff = endDate.getTime() - startDate.getTime();
  const randomOffset = randomInt(diff);

  return new Date(startDate.getTime() + randomOffset);
}

