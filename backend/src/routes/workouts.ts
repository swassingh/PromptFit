import { Router } from 'express';
import { generateOnDemand, getHistory, sendExistingWorkout, regenerateTodayWorkout, completeWorkout } from '../controllers/workoutController';

const router = Router();

router.post('/generate', generateOnDemand);
router.post('/regenerate', regenerateTodayWorkout);
router.get('/history', getHistory);
router.post('/send', sendExistingWorkout);
router.post('/complete', completeWorkout);

export default router;

