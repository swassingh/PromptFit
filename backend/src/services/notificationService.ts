import sgMail from '@sendgrid/mail';
import twilio from 'twilio';
import { callGemini } from './geminiClient';

const sendgridKey = process.env.SENDGRID_API_KEY;
if (sendgridKey) {
  sgMail.setApiKey(sendgridKey);
}

const twilioSid = process.env.TWILIO_SID;
const twilioToken = process.env.TWILIO_TOKEN;
const twilioFrom = process.env.TWILIO_FROM;

const twilioClient = twilioSid && twilioToken ? twilio(twilioSid, twilioToken) : null;

type DeliveryPayload = {
  userEmail: string;
  userPhone?: string | null;
  workoutJson: string;
};

const messagingInstruction = `
You are PromptFit's motivational copywriter.
Given a workout JSON with warmup, exercises (name, sets, repsOrTime, notes, category), cooldown, estimated_duration_minutes, and intensity_level, create an email that includes:

1. A clear, non-spammy subject line (avoid words like "FREE", "URGENT", excessive punctuation, or all caps)

2. An HTML email body that MUST:
   - Use proper HTML structure with DOCTYPE, html, head, and body tags
   - Include a plain text-friendly version in the body
   - Have a brief motivational introduction (1-2 sentences)
   - Include the FULL workout plan with:
     * Warmup section with description and duration
     * Each exercise listed with: name, sets, reps/time, and any notes
     * Cooldown section with description and duration
     * Total estimated duration
   - Format exercises in a clear, easy-to-read format (use HTML lists, tables, or structured divs with inline CSS for email clients)
   - Include a brief motivational closing (1-2 sentences)
   - Include an unsubscribe link or footer
   - Use professional styling (avoid bright colors, excessive images, or spam-trigger words)

3. A condensed SMS version (up to 320 characters) with key exercises
4. A short emoji motivation line

IMPORTANT FOR DELIVERABILITY:
- Use proper HTML email structure
- Avoid spam trigger words
- Keep subject line clear and professional
- Include text content, not just HTML
- Use professional styling

Return JSON:
{
  "email_subject": "...",
  "email_html": "<!DOCTYPE html><html><head><meta charset='UTF-8'><style>...</style></head><body>...full workout plan...</body></html>",
  "sms_text": "up to 320 characters",
  "motivation": "Short emoji line"
}
`.trim();

export async function formatMessages(workoutJson: string) {
  const prompt = `Transform this workout JSON into a complete email with full workout plan details.

Workout Data:
${workoutJson}

IMPORTANT: The email_html must include the COMPLETE workout plan:
- All warmup details
- ALL exercises with their sets, reps/time, and notes
- All cooldown details
- Total duration

Format the exercises in a clear, structured HTML format (use lists, tables, or well-structured divs). Make it easy to read and follow.`;
  
  const text = await callGemini(prompt, {
    systemInstruction: messagingInstruction,
    json: true
  });
  return JSON.parse(text) as {
    email_subject: string;
    email_html: string;
    sms_text: string;
    motivation: string;
  };
}

export async function sendEmail(to: string, subject: string, html: string) {
  if (!sendgridKey) {
    console.warn('SendGrid key missing, skipping email send.');
    return { skipped: true, reason: 'No API key' };
  }

  const fromEmail = process.env.SENDGRID_FROM ?? 'workouts@promptfit.ai';
  
  // Extract plain text from HTML for better deliverability
  const plainText = html
    .replace(/<style[^>]*>.*?<\/style>/gi, '')
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  
  try {
    await sgMail.send({
      to,
      from: {
        email: fromEmail,
        name: 'PromptFit' // Friendly name improves deliverability
      },
      subject,
      html,
      text: plainText, // Plain text version for better deliverability
      // Add headers for better deliverability
      headers: {
        'X-Entity-Ref-ID': `workout-${Date.now()}`, // Unique ID for tracking
      },
      // Set mail settings for better deliverability
      mailSettings: {
        sandboxMode: {
          enable: false // Set to true only for testing
        }
      }
    });
    console.log(`Email sent successfully to ${to}`);
    return { success: true };
  } catch (error: any) {
    console.error('Failed to send email:', error);
    let errorMessage = error.message || 'Unknown error';
    let errorDetails: any = null;
    
    if (error.response) {
      errorDetails = error.response.body;
      console.error('SendGrid error details:', JSON.stringify(errorDetails, null, 2));
      
      // Extract more specific error information
      if (errorDetails?.errors && Array.isArray(errorDetails.errors)) {
        const errorMessages = errorDetails.errors.map((e: any) => e.message || e).join('; ');
        errorMessage = `${error.message}: ${errorMessages}`;
      }
    }
    
    // Attach error details to the error object for better debugging
    const enhancedError = new Error(`Email send failed: ${errorMessage}`);
    (enhancedError as any).sendgridError = errorDetails;
    (enhancedError as any).response = error.response;
    throw enhancedError;
  }
}

export async function sendSms(to: string, body: string) {
  if (!twilioClient || !twilioFrom) {
    console.warn('Twilio credentials missing, skipping SMS send.');
    return { skipped: true };
  }
  await twilioClient.messages.create({
    to,
    from: twilioFrom,
    body
  });
  return { success: true };
}

