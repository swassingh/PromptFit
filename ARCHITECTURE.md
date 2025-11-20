## PromptFit System Architecture

### 1. Technology Stack
- **Backend:** Node.js 20 + Express + TypeScript
- **Database:** PostgreSQL (Prisma ORM)
- **LLM:** Google Gemini 2.5 Flash (REST API via `@google-ai/generative-language`)
- **Email:** SendGrid (HTML template rendering)
- **SMS:** Twilio (condensed text payloads)
- **Scheduler:** BullMQ + Redis for delayed jobs
- **Frontend SPA:** Tailwind CSS + Chart.js + vanilla JS

### 2. High-Level Flow
1. **Midnight scheduler** evaluates each user’s active day rules.
2. For qualifying users, the scheduler:
   - Chooses a category that respects the 48-hour rotation rule.
   - Calls Gemini 2.5 Flash with preferences + recent history + exercise subset.
   - Persists the structured workout JSON to `workouts`.
   - Enqueues a job with randomized delivery time between user windows.
3. **Delivery worker** dequeues jobs at run time:
   - Calls Gemini again to transform the workout JSON into email HTML and SMS copy.
   - Sends via SendGrid/Twilio.
   - Writes successes/failures to `delivery_logs`, updates engagement metrics.
4. **Dashboard SPA** reads analytics aggregates from `/api/analytics?region=NA|EMEA|APAC`.

### 3. Data Model (Prisma)

```
model User {
  id          String   @id @default(cuid())
  email       String   @unique
  phone       String?
  password    String?  // optional if using magic link
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
  preferences Preference?
  workouts    Workout[]
  deliveries  DeliveryLog[]
}

model Preference {
  id                 String   @id @default(cuid())
  userId             String   @unique
  mode               Mode
  workoutType        WorkoutType
  intensity          Intensity
  lengthMinutes      Int
  activeDays         String[] // ["Mon","Wed",...]
  weekdayWindow      TimeWindow
  weekendWindow      TimeWindow
  emailEnabled       Boolean  @default(true)
  smsEnabled         Boolean  @default(false)
  lastMuscleGroups   String[] @default([])
  user               User     @relation(fields: [userId], references: [id])
}

model Workout {
  id           String   @id @default(cuid())
  userId       String
  mode         Mode
  category     String
  workoutType  WorkoutType
  payload      Json     // Gemini response (warmup/exercises/etc.)
  deliveredAt  DateTime?
  createdAt    DateTime @default(now())
  user         User     @relation(fields: [userId], references: [id])
}

model DeliveryLog {
  id            String   @id @default(cuid())
  userId        String
  workoutId     String
  channel       Channel
  status        DeliveryStatus
  scheduledFor  DateTime
  sentAt        DateTime?
  meta          Json?
  user          User     @relation(fields: [userId], references: [id])
  workout       Workout  @relation(fields: [workoutId], references: [id])
}

model Exercise {
  id           String   @id @default(cuid())
  name         String
  mode         Mode
  category     String
  equipment    String?
  defaultSet   String
  difficulty   String?
  isActive     Boolean  @default(true)
}
```

### 4. API Surface
- `POST /api/users` – create user + preferences
- `PUT /api/preferences/:userId`
- `POST /api/workouts/generate` – on-demand generation
- `GET /api/workouts/history?userId=...`
- `GET /api/analytics?region=NA` – aggregates for SPA

### 5. Gemini 2.5 Flash Usage
- **Generation Prompt:** includes user profile, last categories, relevant exercises (25–30). Instruct model to output JSON schema.
- **Messaging Prompt:** takes stored workout JSON + tone guidelines → returns HTML email, SMS text, motivational line.
- **Analytics Prompt (optional):** summarise trends into qualitative findings.

### 6. Rotation Logic
- Maintain `lastMuscleGroups` array in preferences.
- When generating a new workout, filter candidate categories whose last occurrence is >48h ago (tracked via `workouts` table).
- If all categories blocked, fallback to least recently used.

### 7. Scheduler Strategy
- Use BullMQ queue `workoutGeneration`. Midnight job enqueues per-user tasks.
- Each task schedules a delayed `delivery` job at random timestamp between Time A/B.
- Worker concurrency handles scaling horizontally.

### 8. Analytics Metrics
- Completed sessions per user per week (uses `DeliveryLog.status === 'completed'`).
- Category diversity (rolling counts).
- Email open / SMS click rates (ingested from provider webhooks).
- Unsubscribes / channel opt-outs.

### 9. Security & Auth
- Password or magic-link login; JWT stored in HttpOnly cookie.
- Rate limit generation endpoints.
- Encrypt phone numbers at rest (PGP or KMS).

### 10. Frontend SPA
- One-page dashboard pulling `dataStore` (mock) or `/api/analytics`.
- Region selector triggers re-render of charts/cards.
- Chart.js line + grouped bar per requirements.
- Grid of qualitative findings with detail reveal.

