import { Router } from 'express';
import { getAnalytics, getUserAnalytics } from '../controllers/analyticsController';

const router = Router();

router.get('/', getAnalytics);
router.get('/user', getUserAnalytics);

export default router;

