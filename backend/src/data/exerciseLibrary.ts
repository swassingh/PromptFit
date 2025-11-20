export type ExerciseRecord = {
  name: string;
  mode: 'DESK' | 'GYM';
  category: string;
  equipment: string[];
  defaultPrescription: string;
  difficulty: 'BEGINNER' | 'INTERMEDIATE' | 'ADVANCED';
};

const deskExercises: ExerciseRecord[] = [
  { name: 'Chair Squats', mode: 'DESK', category: 'Legs', equipment: ['Chair'], defaultPrescription: '3 x 12', difficulty: 'BEGINNER' },
  { name: 'Desk Push-ups', mode: 'DESK', category: 'Arms', equipment: ['Desk'], defaultPrescription: '3 x 10', difficulty: 'BEGINNER' },
  { name: 'Wall Sits', mode: 'DESK', category: 'Legs', equipment: ['Wall'], defaultPrescription: '3 x 45s', difficulty: 'INTERMEDIATE' },
  { name: 'Seated Knee Extensions', mode: 'DESK', category: 'Legs', equipment: ['Chair'], defaultPrescription: '3 x 15', difficulty: 'BEGINNER' },
  { name: 'Standing Calf Raises', mode: 'DESK', category: 'Legs', equipment: [], defaultPrescription: '4 x 15', difficulty: 'BEGINNER' },
  { name: 'Desk Tricep Dips', mode: 'DESK', category: 'Arms', equipment: ['Chair'], defaultPrescription: '3 x 12', difficulty: 'INTERMEDIATE' },
  { name: 'Forearm Plank', mode: 'DESK', category: 'Core', equipment: [], defaultPrescription: '4 x 45s', difficulty: 'INTERMEDIATE' },
  { name: 'Mountain Climbers', mode: 'DESK', category: 'Cardio', equipment: [], defaultPrescription: '3 x 40s', difficulty: 'INTERMEDIATE' },
  { name: 'High Knees', mode: 'DESK', category: 'Cardio', equipment: [], defaultPrescription: '3 x 60s', difficulty: 'BEGINNER' },
  { name: 'Desk Shoulder Taps', mode: 'DESK', category: 'Core', equipment: ['Desk'], defaultPrescription: '3 x 20', difficulty: 'BEGINNER' },
  { name: 'Standing Hip Abduction', mode: 'DESK', category: 'Legs', equipment: [], defaultPrescription: '3 x 15/side', difficulty: 'BEGINNER' },
  { name: 'Reverse Lunges', mode: 'DESK', category: 'Legs', equipment: [], defaultPrescription: '3 x 12/side', difficulty: 'INTERMEDIATE' },
  { name: 'Figure-4 Stretch', mode: 'DESK', category: 'Mobility', equipment: ['Chair'], defaultPrescription: '2 x 60s', difficulty: 'BEGINNER' },
  { name: 'T-Spine Openers', mode: 'DESK', category: 'Mobility', equipment: [], defaultPrescription: '2 x 10/side', difficulty: 'BEGINNER' },
  { name: 'Seated Cat-Cow', mode: 'DESK', category: 'Mobility', equipment: ['Chair'], defaultPrescription: '2 x 12', difficulty: 'BEGINNER' },
  { name: 'Desk Rows', mode: 'DESK', category: 'Back', equipment: ['Desk'], defaultPrescription: '3 x 12', difficulty: 'INTERMEDIATE' },
  { name: 'Standing Chest Opener', mode: 'DESK', category: 'Mobility', equipment: [], defaultPrescription: '3 x 45s', difficulty: 'BEGINNER' },
  { name: 'Single-Leg Romanian Deadlift', mode: 'DESK', category: 'Legs', equipment: [], defaultPrescription: '3 x 10/side', difficulty: 'ADVANCED' },
  { name: 'Shoulder CARs', mode: 'DESK', category: 'Mobility', equipment: [], defaultPrescription: '2 x 6/side', difficulty: 'BEGINNER' },
  { name: 'Glute Bridge', mode: 'DESK', category: 'Legs', equipment: [], defaultPrescription: '4 x 15', difficulty: 'BEGINNER' },
  { name: 'Dead Bug', mode: 'DESK', category: 'Core', equipment: [], defaultPrescription: '3 x 12/side', difficulty: 'BEGINNER' },
  { name: 'Side Plank', mode: 'DESK', category: 'Core', equipment: [], defaultPrescription: '3 x 40s/side', difficulty: 'INTERMEDIATE' },
  { name: 'Wall Angels', mode: 'DESK', category: 'Shoulders', equipment: ['Wall'], defaultPrescription: '3 x 12', difficulty: 'BEGINNER' },
  { name: 'Marching In Place', mode: 'DESK', category: 'Cardio', equipment: [], defaultPrescription: '3 x 90s', difficulty: 'BEGINNER' },
  { name: 'Standing Oblique Crunch', mode: 'DESK', category: 'Core', equipment: [], defaultPrescription: '3 x 15/side', difficulty: 'BEGINNER' },
  { name: 'Chair Glute Stretch', mode: 'DESK', category: 'Mobility', equipment: ['Chair'], defaultPrescription: '2 x 45s', difficulty: 'BEGINNER' },
  { name: 'Hamstring Scoop', mode: 'DESK', category: 'Mobility', equipment: [], defaultPrescription: '2 x 10/side', difficulty: 'BEGINNER' },
  { name: 'Jumping Jacks', mode: 'DESK', category: 'Cardio', equipment: [], defaultPrescription: '3 x 50', difficulty: 'BEGINNER' },
  { name: 'Iso Bicep Hold', mode: 'DESK', category: 'Arms', equipment: ['Desk'], defaultPrescription: '3 x 40s', difficulty: 'INTERMEDIATE' },
  { name: 'Standing Wrist Mobility', mode: 'DESK', category: 'Mobility', equipment: [], defaultPrescription: '2 x 45s', difficulty: 'BEGINNER' }
];

const gymExercises: ExerciseRecord[] = [
  { name: 'Back Squat', mode: 'GYM', category: 'Legs', equipment: ['Barbell'], defaultPrescription: '4 x 8', difficulty: 'INTERMEDIATE' },
  { name: 'Barbell Deadlift', mode: 'GYM', category: 'Back', equipment: ['Barbell'], defaultPrescription: '4 x 6', difficulty: 'ADVANCED' },
  { name: 'Bench Press', mode: 'GYM', category: 'Chest', equipment: ['Barbell'], defaultPrescription: '4 x 8', difficulty: 'INTERMEDIATE' },
  { name: 'Incline Dumbbell Press', mode: 'GYM', category: 'Chest', equipment: ['Dumbbells'], defaultPrescription: '3 x 12', difficulty: 'INTERMEDIATE' },
  { name: 'Lat Pulldown', mode: 'GYM', category: 'Back', equipment: ['Cable'], defaultPrescription: '4 x 10', difficulty: 'BEGINNER' },
  { name: 'Seated Cable Row', mode: 'GYM', category: 'Back', equipment: ['Cable'], defaultPrescription: '4 x 12', difficulty: 'INTERMEDIATE' },
  { name: 'Leg Press', mode: 'GYM', category: 'Legs', equipment: ['Machine'], defaultPrescription: '4 x 12', difficulty: 'BEGINNER' },
  { name: 'Walking Lunges', mode: 'GYM', category: 'Legs', equipment: ['Dumbbells'], defaultPrescription: '3 x 14/side', difficulty: 'INTERMEDIATE' },
  { name: 'Romanian Deadlift', mode: 'GYM', category: 'Hamstrings', equipment: ['Barbell'], defaultPrescription: '4 x 10', difficulty: 'INTERMEDIATE' },
  { name: 'Cable Face Pull', mode: 'GYM', category: 'Shoulders', equipment: ['Cable'], defaultPrescription: '3 x 15', difficulty: 'BEGINNER' },
  { name: 'Dumbbell Shoulder Press', mode: 'GYM', category: 'Shoulders', equipment: ['Dumbbells'], defaultPrescription: '4 x 10', difficulty: 'INTERMEDIATE' },
  { name: 'Lateral Raise', mode: 'GYM', category: 'Shoulders', equipment: ['Dumbbells'], defaultPrescription: '4 x 15', difficulty: 'BEGINNER' },
  { name: 'Cable Tricep Pushdown', mode: 'GYM', category: 'Arms', equipment: ['Cable'], defaultPrescription: '4 x 12', difficulty: 'BEGINNER' },
  { name: 'EZ-Bar Curl', mode: 'GYM', category: 'Arms', equipment: ['EZ Bar'], defaultPrescription: '4 x 12', difficulty: 'BEGINNER' },
  { name: 'Hammer Curl', mode: 'GYM', category: 'Arms', equipment: ['Dumbbells'], defaultPrescription: '3 x 12', difficulty: 'BEGINNER' },
  { name: 'Cable Woodchop', mode: 'GYM', category: 'Core', equipment: ['Cable'], defaultPrescription: '3 x 12/side', difficulty: 'INTERMEDIATE' },
  { name: 'Hanging Leg Raise', mode: 'GYM', category: 'Core', equipment: ['Pull-up Bar'], defaultPrescription: '4 x 12', difficulty: 'ADVANCED' },
  { name: 'Treadmill Interval Run', mode: 'GYM', category: 'Cardio', equipment: ['Treadmill'], defaultPrescription: '20 min', difficulty: 'INTERMEDIATE' },
  { name: 'RowErg Sprints', mode: 'GYM', category: 'Cardio', equipment: ['Rower'], defaultPrescription: '10 x 250m', difficulty: 'INTERMEDIATE' },
  { name: 'Assault Bike Intervals', mode: 'GYM', category: 'Cardio', equipment: ['Fan Bike'], defaultPrescription: '12 x 30s/30s', difficulty: 'ADVANCED' },
  { name: 'Stair Climber', mode: 'GYM', category: 'Cardio', equipment: ['Machine'], defaultPrescription: '15 min', difficulty: 'BEGINNER' },
  { name: 'Cable Kickback', mode: 'GYM', category: 'Legs', equipment: ['Cable'], defaultPrescription: '3 x 15/side', difficulty: 'BEGINNER' },
  { name: 'Hip Thrust', mode: 'GYM', category: 'Glutes', equipment: ['Barbell'], defaultPrescription: '4 x 10', difficulty: 'INTERMEDIATE' },
  { name: 'Chest Supported Row', mode: 'GYM', category: 'Back', equipment: ['Machine'], defaultPrescription: '4 x 10', difficulty: 'INTERMEDIATE' },
  { name: 'Cable Fly', mode: 'GYM', category: 'Chest', equipment: ['Cable'], defaultPrescription: '3 x 15', difficulty: 'BEGINNER' },
  { name: 'Pull-ups', mode: 'GYM', category: 'Back', equipment: ['Pull-up Bar'], defaultPrescription: '4 x max', difficulty: 'ADVANCED' },
  { name: 'Sled Push', mode: 'GYM', category: 'Full Body', equipment: ['Sled'], defaultPrescription: '6 x 20m', difficulty: 'INTERMEDIATE' },
  { name: 'Battle Rope Slams', mode: 'GYM', category: 'Cardio', equipment: ['Battle Rope'], defaultPrescription: '8 x 40s', difficulty: 'INTERMEDIATE' },
  { name: 'Medicine Ball Slams', mode: 'GYM', category: 'Full Body', equipment: ['Med Ball'], defaultPrescription: '4 x 15', difficulty: 'BEGINNER' },
  { name: 'Cable Reverse Fly', mode: 'GYM', category: 'Shoulders', equipment: ['Cable'], defaultPrescription: '3 x 15', difficulty: 'BEGINNER' },
  { name: 'Seated Calf Raise', mode: 'GYM', category: 'Legs', equipment: ['Machine'], defaultPrescription: '4 x 15', difficulty: 'BEGINNER' }
];

export const exerciseLibrary = [...deskExercises, ...gymExercises];

export const getExercisesByMode = (mode: 'DESK' | 'GYM') =>
  exerciseLibrary.filter((exercise) => exercise.mode === mode);

