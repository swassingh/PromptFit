import { Mode, WorkoutType, Intensity } from '@prisma/client';
import { getExercisesByMode } from '../data/exerciseLibrary';
import { callGemini } from './geminiClient';

export type WorkoutContext = {
  userId: string;
  mode: Mode;
  preferredType: WorkoutType;
  intensity: Intensity;
  lastMuscleGroups: string[];
  blockedCategories: string[];
  targetDuration: number;
};

export type WorkoutPayload = {
  warmup: { description: string; duration_minutes: number };
  exercises: Array<{ name: string; sets: number; repsOrTime: string; notes?: string; category: string }>;
  cooldown: { description: string; duration_minutes: number };
  estimated_duration_minutes: number;
  intensity_level: string;
};

const generationInstruction = `
You are PromptFit, a certified strength coach.
Generate a JSON object with fields:
- warmup: { description, duration_minutes }
- exercises: array of { name, sets, repsOrTime, notes, category }
- cooldown: { description, duration_minutes }
- estimated_duration_minutes
- intensity_level (Beginner|Intermediate|Advanced)
Ensure 5-8 exercises, include rest cues, respect provided constraints, and never repeat the same muscle group trained within the last 48 hours.
`.trim();

export async function generateWorkout(context: WorkoutContext) {
  if (context.mode === 'AUTO') {
    throw new Error('AUTO mode must be resolved to DESK or GYM before generating workout');
  }
  const exercises = getExercisesByMode(context.mode as 'DESK' | 'GYM')
    .filter((exercise) => !context.blockedCategories.includes(exercise.category))
    .slice(0, 30);

  const prompt = `
User ID: ${context.userId}
Mode: ${context.mode}
Preferred Type: ${context.preferredType}
Intensity: ${context.intensity}
Last Muscle Groups: ${context.lastMuscleGroups.join(', ') || 'None'}
Target Duration: ${context.targetDuration} minutes

Exercise Library Context:
${exercises.map((ex) => `- ${ex.name} (${ex.category}) | Equipment: ${ex.equipment.join(', ') || 'Bodyweight'} | Default: ${ex.defaultPrescription}`).join('\n')}

Return JSON only.
`;

const responseText = await callGemini(prompt, {
  systemInstruction: generationInstruction,
  json: true
});

return JSON.parse(responseText) as WorkoutPayload;
}

