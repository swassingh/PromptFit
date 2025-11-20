import { Request, Response } from 'express';
import { prisma } from '../db/prisma';

export async function upsertPreferences(req: Request, res: Response) {
  const { userId } = req.params;
  try {
    const preference = await prisma.preference.upsert({
      where: { userId },
      update: req.body,
      create: {
        userId,
        ...req.body
      }
    });
    res.json(preference);
  } catch (error) {
    res.status(500).json({ error: 'Failed to save preferences', details: (error as Error).message });
  }
}

