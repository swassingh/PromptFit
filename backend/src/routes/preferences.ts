import { Router } from 'express';
import { upsertPreferences } from '../controllers/preferencesController';

const router = Router();

router.put('/:userId', upsertPreferences);

export default router;

