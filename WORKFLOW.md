# PromptFit Workflow Diagram

This document visualizes the complete workflow of the PromptFit workout automation platform.

## System Workflow

```mermaid
flowchart TD
    Start([User Signs Up]) --> Setup[Create User Account]
    Setup --> Prefs[Set Preferences<br/>Mode, Type, Intensity, Windows]
    Prefs --> Store[(PostgreSQL<br/>User & Preferences)]
    
    Store --> Scheduler{Midnight Scheduler<br/>Cron: 0 0 * * *}
    
    Scheduler -->|Daily at Midnight| CheckActive{Check Active Days<br/>for Today}
    CheckActive -->|Not Active| Skip[Skip User]
    CheckActive -->|Active Day| GetHistory[Get Last 5 Workouts]
    
    GetHistory --> Check48hr{Check 48hr<br/>Rotation Rule}
    Check48hr --> BlockCategories[Block Categories<br/>Used in Last 48hrs]
    
    BlockCategories --> ResolveMode{Mode = AUTO?}
    ResolveMode -->|Yes| Rotate[Rotate DESK ↔ GYM]
    ResolveMode -->|No| UseMode[Use Selected Mode]
    Rotate --> UseMode
    
    UseMode --> GetExercises[Get Exercise Library<br/>Filter by Mode & Blocked]
    GetExercises --> CallGemini1[Call Gemini 2.5 Flash<br/>Generate Workout JSON]
    
    CallGemini1 --> SaveWorkout[(Save Workout<br/>to Database)]
    
    SaveWorkout --> CalcDelivery[Calculate Random<br/>Delivery Time<br/>Within User Window]
    CalcDelivery --> QueueDelivery[Queue Delivery Job<br/>BullMQ + Redis]
    
    QueueDelivery --> Wait[Wait for Delivery Time]
    Wait --> DeliveryWorker{Delivery Worker<br/>Processes Job}
    
    DeliveryWorker --> CallGemini2[Call Gemini 2.5 Flash<br/>Format Messages<br/>Email HTML + SMS Text]
    
    CallGemini2 --> CheckChannel{User Preferences}
    CheckChannel -->|Email Enabled| SendEmail[Send via SendGrid]
    CheckChannel -->|SMS Enabled| SendSMS[Send via Twilio]
    CheckChannel -->|Both| SendEmail
    SendEmail --> SendSMS
    
    SendEmail --> LogEmail[(Log Delivery<br/>Status: SENT)]
    SendSMS --> LogSMS[(Log Delivery<br/>Status: SENT)]
    
    LogEmail --> UpdateWorkout[Update Workout<br/>deliveredAt timestamp]
    LogSMS --> UpdateWorkout
    
    UpdateWorkout --> Analytics[Update Analytics<br/>Metrics]
    Analytics --> Dashboard[Dashboard SPA<br/>Displays Trends]
    
    Skip --> End([End])
    Dashboard --> End
    
    style Start fill:#e1f5ff
    style End fill:#ffe1f5
    style CallGemini1 fill:#fff4e1
    style CallGemini2 fill:#fff4e1
    style Scheduler fill:#e1ffe1
    style DeliveryWorker fill:#e1ffe1
    style Store fill:#f0f0f0
    style SaveWorkout fill:#f0f0f0
    style LogEmail fill:#f0f0f0
    style LogSMS fill:#f0f0f0
```

## On-Demand Workout Generation Flow

```mermaid
sequenceDiagram
    participant User
    participant API
    participant DB as PostgreSQL
    participant Gemini
    participant Email as SendGrid
    participant SMS as Twilio
    
    User->>API: POST /api/workouts/regenerate
    API->>DB: Get User Preferences
    DB-->>API: Preferences
    API->>DB: Get Last 5 Workouts
    DB-->>API: Workout History
    
    API->>API: Check 48hr Rotation Rule
    API->>API: Resolve AUTO Mode
    
    API->>Gemini: Generate Workout JSON
    Note over Gemini: Uses preferences,<br/>history, exercise library
    Gemini-->>API: Workout JSON
    
    API->>DB: Save Workout
    DB-->>API: Workout Created
    
    API->>Gemini: Format Messages
    Note over Gemini: Transform JSON to<br/>Email HTML + SMS Text
    Gemini-->>API: Formatted Messages
    
    alt Email Enabled
        API->>Email: Send Workout Email
        Email-->>User: Email Delivered
    end
    
    alt SMS Enabled
        API->>SMS: Send Workout SMS
        SMS-->>User: SMS Delivered
    end
    
    API->>DB: Log Delivery Status
    API-->>User: Workout Generated & Sent
```

## Scheduled Workflow (Daily Automation)

```mermaid
sequenceDiagram
    participant Cron as Midnight Cron
    participant Scheduler
    participant Redis as BullMQ/Redis
    participant Worker as Generation Worker
    participant DB as PostgreSQL
    participant Gemini
    participant DeliveryWorker
    participant Email as SendGrid
    participant SMS as Twilio
    participant User
    
    Cron->>Scheduler: Trigger (0 0 * * *)
    Scheduler->>DB: Get All Users with Preferences
    DB-->>Scheduler: User List
    
    loop For Each User
        Scheduler->>Scheduler: Check if Today is Active Day
        alt Active Day
            Scheduler->>DB: Get Last 5 Workouts
            DB-->>Scheduler: Workout History
            Scheduler->>Scheduler: Calculate Blocked Categories
            Scheduler->>Scheduler: Resolve Mode (AUTO/DESK/GYM)
            
            Scheduler->>Redis: Enqueue Generation Job
        end
    end
    
    Redis->>Worker: Process Generation Job
    Worker->>Gemini: Generate Workout
    Gemini-->>Worker: Workout JSON
    Worker->>DB: Save Workout
    
    Worker->>Worker: Calculate Random Delivery Time
    Worker->>Redis: Enqueue Delivery Job (Delayed)
    
    Note over Redis: Wait until Delivery Time
    
    Redis->>DeliveryWorker: Process Delivery Job
    DeliveryWorker->>Gemini: Format Messages
    Gemini-->>DeliveryWorker: Email HTML + SMS Text
    
    alt Email Enabled
        DeliveryWorker->>Email: Send Email
        Email-->>User: Workout Email
    end
    
    alt SMS Enabled
        DeliveryWorker->>SMS: Send SMS
        SMS-->>User: Workout SMS
    end
    
    DeliveryWorker->>DB: Log Delivery Status
```

## Component Architecture

```mermaid
graph TB
    subgraph "Frontend"
        Dashboard[SPA Dashboard<br/>Tailwind + Chart.js]
    end
    
    subgraph "Backend API"
        Express[Express Server<br/>Port 4000]
        Routes[API Routes<br/>/users, /workouts, /analytics]
        Controllers[Controllers<br/>Business Logic]
    end
    
    subgraph "Services"
        Generator[Workout Generator<br/>Gemini Integration]
        Scheduler[Scheduler Service<br/>BullMQ Workers]
        Notifications[Notification Service<br/>SendGrid + Twilio]
        Analytics[Analytics Service<br/>Metrics & Insights]
    end
    
    subgraph "Data Layer"
        Prisma[Prisma ORM]
        PostgreSQL[(PostgreSQL<br/>Database)]
        Redis[(Redis<br/>Job Queue)]
    end
    
    subgraph "External Services"
        Gemini[Google Gemini 2.5 Flash<br/>LLM API]
        SendGrid[SendGrid<br/>Email Service]
        Twilio[Twilio<br/>SMS Service]
    end
    
    Dashboard -->|HTTP Requests| Express
    Express --> Routes
    Routes --> Controllers
    Controllers --> Generator
    Controllers --> Notifications
    Controllers --> Analytics
    Controllers --> Prisma
    
    Scheduler --> Generator
    Scheduler --> Notifications
    Scheduler --> Redis
    Scheduler --> Prisma
    
    Generator --> Gemini
    Notifications --> SendGrid
    Notifications --> Twilio
    Analytics --> Prisma
    
    Prisma --> PostgreSQL
    
    style Dashboard fill:#e1f5ff
    style Express fill:#ffe1f5
    style Generator fill:#fff4e1
    style Scheduler fill:#e1ffe1
    style PostgreSQL fill:#f0f0f0
    style Redis fill:#f0f0f0
    style Gemini fill:#fff4e1
```

## Key Workflow Features

### 1. **48-Hour Rotation Rule**
- Prevents repeating the same muscle group/category within 48 hours
- Tracks last workouts to determine blocked categories
- Falls back to least recently used if all categories are blocked

### 2. **Randomized Delivery**
- Calculates random time within user's weekday/weekend windows
- Uses BullMQ delayed jobs for precise scheduling
- Ensures workouts arrive at varied times for better engagement

### 3. **Dual LLM Calls**
- **First Call**: Generate structured workout JSON from preferences
- **Second Call**: Transform JSON into formatted email HTML and SMS text
- Ensures personalized, motivational messaging

### 4. **Multi-Channel Delivery**
- Supports Email (SendGrid) and SMS (Twilio)
- User preferences control which channels are active
- Delivery logs track success/failure for analytics

### 5. **Analytics & Insights**
- Tracks workout trends, delivery performance, and adherence
- Generates qualitative insights using Gemini
- Dashboard visualizes data with Chart.js

## Workflow States

```mermaid
stateDiagram-v2
    [*] --> UserCreated: User Signs Up
    UserCreated --> PreferencesSet: Configure Preferences
    PreferencesSet --> Waiting: Wait for Active Day
    
    Waiting --> Scheduled: Midnight Scheduler Runs
    Scheduled --> Generating: Generation Job Queued
    Generating --> Generated: Workout Created
    Generated --> Queued: Delivery Job Scheduled
    
    Queued --> Delivering: Delivery Time Reached
    Delivering --> Delivered: Email/SMS Sent
    Delivered --> Completed: User Marks Complete
    
    Completed --> Waiting: Wait for Next Active Day
    Delivered --> Waiting: Wait for Next Active Day
    
    note right of Scheduled
        Checks active days,
        rotation rules,
        and user preferences
    end note
    
    note right of Generating
        Calls Gemini 2.5 Flash
        with user context
        and exercise library
    end note
    
    note right of Delivering
        Formats messages with Gemini,
        sends via SendGrid/Twilio
    end note
```

