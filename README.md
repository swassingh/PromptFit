## PromptFit

PromptFit is a Gemini 2.5 Flash–powered workout automation platform that:

- Generates smart Desk or Gym workouts with rotation safeguards
- Randomizes delivery times inside user-defined windows
- Sends formatted plans over email/SMS with motivational copy
- Stores full history, preferences, and analytics
- Exposes an interactive Tailwind/Chart.js dashboard

### Structure

```
backend/   # Node.js + Express + Prisma API, schedulers, integrations
frontend/  # Dashboard SPA (Tailwind, Chart.js, vanilla JS)
```

Refer to:
- `ARCHITECTURE.md` for system design details
- `WORKFLOW.md` for visual workflow diagrams
- `frontend/dashboard.html` for the SPA implementation

