import { GoogleGenerativeAI } from '@google/generative-ai';
import pino from 'pino';

const logger = pino({ name: 'gemini-client' });

const apiKey = process.env.GEMINI_API_KEY;

if (!apiKey) {
  logger.warn('GEMINI_API_KEY is not set. Gemini calls will fail.');
}

const client = new GoogleGenerativeAI(apiKey ?? '');

type GeminiCallOptions = {
  systemInstruction?: string;
  json?: boolean;
};

export async function callGemini(prompt: string, options: GeminiCallOptions = {}) {
  try {
    // Build the full prompt with system instruction if provided
    let fullPrompt = prompt;
    if (options.systemInstruction) {
      fullPrompt = `${options.systemInstruction}\n\n${prompt}`;
    }

    // Request JSON format in the prompt if needed
    if (options.json) {
      fullPrompt += '\n\nReturn your response as valid JSON only, with no additional text or markdown formatting.';
    }

    // Create model - use gemini-pro or gemini-1.5-flash if gemini-2.5-flash doesn't work
    const model = client.getGenerativeModel({ 
      model: 'gemini-2.5-flash' // Changed from gemini-2.5-flash as it might not exist
    });

    const response = await model.generateContent(fullPrompt);

    let text = response.response?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!text) {
      throw new Error('Empty Gemini response');
    }

    // Clean up JSON if it's wrapped in markdown code blocks
    if (options.json) {
      text = text.trim();
      // Remove markdown code blocks if present
      if (text.startsWith('```json')) {
        text = text.replace(/^```json\s*/, '').replace(/\s*```$/, '');
      } else if (text.startsWith('```')) {
        text = text.replace(/^```\s*/, '').replace(/\s*```$/, '');
      }
      text = text.trim();
    }

    return text;
  } catch (error) {
    logger.error(error, 'Gemini call failed');
    throw error;
  }
}

