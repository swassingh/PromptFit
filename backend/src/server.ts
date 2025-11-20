import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import pino from 'pino';
import usersRoute from './routes/users';
import preferencesRoute from './routes/preferences';
import workoutsRoute from './routes/workouts';
import analyticsRoute from './routes/analytics';
import { scheduleMidnightJob } from './services/scheduler';
import { sendEmail } from './services/notificationService';

const logger = pino({ name: 'promptfit-server' });
const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/users', usersRoute);
app.use('/api/preferences', preferencesRoute);
app.use('/api/workouts', workoutsRoute);
app.use('/api/analytics', analyticsRoute);

app.get('/health', (_req, res) => res.json({ status: 'ok' }));

// Test email endpoint
app.post('/api/test-email', async (req, res) => {
  try {
    const { email } = req.body;
    if (!email) {
      return res.status(400).json({ error: 'Email address required' });
    }

    // Check SendGrid configuration
    const sendgridKey = process.env.SENDGRID_API_KEY;
    const sendgridFrom = process.env.SENDGRID_FROM;

    if (!sendgridKey) {
      return res.status(400).json({ 
        error: 'SendGrid not configured', 
        details: 'SENDGRID_API_KEY is not set in .env file',
        fix: 'Add SENDGRID_API_KEY to your backend/.env file'
      });
    }

    if (!sendgridFrom) {
      return res.status(400).json({ 
        error: 'SendGrid sender not configured', 
        details: 'SENDGRID_FROM is not set in .env file',
        fix: 'Add SENDGRID_FROM="your-verified-email@example.com" to your backend/.env file'
      });
    }

    const result = await sendEmail(
      email,
      'PromptFit Test Email',
      '<h1>Test Email from PromptFit</h1><p>If you received this, your email configuration is working!</p>'
    );

    if (result.skipped) {
      return res.status(400).json({ 
        error: 'Email sending skipped', 
        reason: result.reason || 'SendGrid not configured' 
      });
    }

    res.json({ success: true, message: 'Test email sent! Check your inbox (and spam folder).' });
  } catch (error: any) {
    logger.error(error, 'Test email failed');
    const errorMessage = error.message || 'Unknown error';
    const sendgridError = error.sendgridError || error.response?.body || null;
    const sendgridErrors = sendgridError?.errors || [];
    
    // Extract specific error messages from SendGrid
    let specificErrors = '';
    if (Array.isArray(sendgridErrors) && sendgridErrors.length > 0) {
      specificErrors = sendgridErrors.map((e: any) => e.message || JSON.stringify(e)).join('; ');
    }
    
    res.status(500).json({ 
      error: 'Failed to send test email', 
      details: errorMessage,
      sendgridError: sendgridError,
      sendgridErrors: specificErrors || 'No specific errors returned',
      troubleshooting: {
        step1: 'Check that SENDGRID_API_KEY has "Mail Send" permission enabled',
        step2: 'Verify your sender email (swastik.singh@gmail.com) is verified in SendGrid',
        step3: 'Check server terminal for detailed error logs',
        step4: 'For "Forbidden" errors, ensure API key has correct permissions'
      }
    });
  }
});

const port = Number(process.env.PORT ?? 4000);

app.listen(port, () => {
  logger.info(`PromptFit API listening on ${port}`);
  scheduleMidnightJob().catch((error) => logger.error(error, 'Failed to schedule jobs'));
});

