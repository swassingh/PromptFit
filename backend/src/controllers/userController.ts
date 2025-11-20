import { Request, Response } from 'express';
import { prisma } from '../db/prisma';

export async function createUser(req: Request, res: Response) {
  try {
    const { email, phone, password, preferences } = req.body;

    const user = await prisma.user.create({
      data: {
        email,
        phone,
        password,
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

