import { Router } from 'express';
import { createUser, getUserByEmail, login } from '../controllers/userController';

const router = Router();

router.post('/', createUser);
router.get('/by-email', getUserByEmail);
router.post('/login', login);

export default router;

