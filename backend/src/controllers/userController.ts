import { Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import { prisma } from '../db/prisma';

const SALT_ROUNDS = 10;

export async function createUser(req: Request, res: Response) {
  try {
    const { email, phone, password, preferences } = req.body;

    if (!email) {
      return res.status(400).json({ error: 'Email is required' });
    }

    const existing = await prisma.user.findUnique({ where: { email } });
    if (existing) {
      return res.status(409).json({ error: 'User with this email already exists' });
    }

    let hashedPassword: string | undefined;
    if (password) {
      hashedPassword = await bcrypt.hash(password, SALT_ROUNDS);
    }

    const user = await prisma.user.create({
      data: {
        email,
        phone,
        password: hashedPassword,
        preferences: preferences
          ? {
              create: preferences
            }
          : undefined
      },
      include: { preferences: true }
    });

    res.status(201).json(user);
  } catch (error) {
    res.status(500).json({ error: 'Failed to create user', details: (error as Error).message });
  }
}

export async function getUserByEmail(req: Request, res: Response) {
  try {
    const { email } = req.query;
    if (!email || typeof email !== 'string') {
      return res.status(400).json({ error: 'Email query parameter required' });
    }

    const user = await prisma.user.findUnique({
      where: { email },
      include: { 
        preferences: true,
        workouts: {
          orderBy: { createdAt: 'desc' },
          take: 10
        }
      }
    });

    if (!user) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(user);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch user', details: (error as Error).message });
  }
}

export async function login(req: Request, res: Response) {
  try {
    const { email, password, phone, preferences } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    let user = await prisma.user.findUnique({
      where: { email },
      include: {
        preferences: true,
        workouts: {
          orderBy: { createdAt: 'desc' },
          take: 10
        }
      }
    });

    // If user doesn't exist yet, treat this as a sign-up via login
    if (!user) {
      const hashedPassword = await bcrypt.hash(password, SALT_ROUNDS);

      // Use provided preferences if present, otherwise fall back to sensible defaults
      const defaultPreferences = preferences ?? {
        mode: 'DESK',
        workoutType: 'STRENGTH',
        intensity: 'BEGINNER',
        lengthMinutes: 20,
        activeDays: ['Mon', 'Wed', 'Fri'],
        weekdayWindow: { start: '08:00', end: '20:00' },
        weekendWindow: { start: '09:00', end: '21:00' },
        emailEnabled: true,
        smsEnabled: false
      };

      user = await prisma.user.create({
        data: {
          email,
          phone,
          password: hashedPassword,
          preferences: {
            create: defaultPreferences
          }
        },
        include: {
          preferences: true,
          workouts: {
            orderBy: { createdAt: 'desc' },
            take: 10
          }
        }
      });

      // Return 201 to indicate this was an implicit sign-up
      return res.status(201).json(user);
    }

    if (!user.password) {
      return res.status(401).json({ error: 'Password login not configured for this account' });
    }

    const match = await bcrypt.compare(password, user.password);
    if (!match) {
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    // In a real app, you would issue a JWT here. For now we just return the user payload.
    res.json(user);
  } catch (error) {
    res.status(500).json({ error: 'Failed to login', details: (error as Error).message });
  }
}

