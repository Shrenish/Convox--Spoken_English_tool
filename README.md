# CONVOX — Speak. Learn. Conquer.

CONVOX is a voice-first communication practice application for college students. It places learners in simulated everyday and professional conversations with AI personas, then evaluates the completed interaction with evidence-linked feedback.

## Overview

CONVOX separates the live conversation experience from the more detailed post-session evaluation:

1. A learner starts a scenario and interacts with an AI persona.
2. The conversation engine manages turns, scenario objectives, and controlled events.
3. The learner can respond using audio or text.
4. The evaluation pipeline reviews the conversation and generates a structured CORE report.
5. The learner model records skill trends and helps select a suitable next scenario.

The application is designed to support communication practice. Its feedback is learning guidance, not a formal language certification.

## Core capabilities

- **Scenario-based conversations:** Practice with different personas and contexts, including academic, interview, travel, and everyday situations.
- **Controlled conversation events:** Scenarios can introduce interruptions, misunderstandings, disagreement, time pressure, or unfamiliar topics.
- **CORE evaluation:** A 14-dimension rubric covering language and interaction skills, with quoted conversation evidence.
- **Conversation review:** Inspect the session timeline, event responses, dimension-level feedback, and suggested alternatives.
- **Learner model:** Track skill dimensions and recurring errors across sessions.
- **Adaptive scenario selection:** Recommend subsequent practice based on weaker dimensions.
- **Progress dashboard:** Review readiness trends and language/interaction summaries.
- **Travel / Global Survival journey:** Practice staged travel-related situations.
- **Graceful voice fallback:** Text-based interaction remains available when speech-provider credentials are not configured.

## Architecture

```text
Next.js frontend
  ├── Conversation and voice interface
  ├── Autopsy and progress views
  └── API client
          |
          v
FastAPI backend
  ├── Conversation and scenario services
  ├── Evaluation and CORE pipeline
  ├── Learner model and progress services
  ├── Speech / LLM provider integrations
  └── SQLAlchemy data layer
          |
          v
       SQLite
  conversations · scenarios · evaluations
  learner profiles · travel journeys
```

The live conversation flow and detailed evaluation flow are separated so that session interaction does not need to wait for the complete evaluation report.

## Technology stack

| Layer | Technologies |
|---|---|
| Backend | Python, FastAPI, Pydantic, SQLAlchemy |
| Database | SQLite, aiosqlite |
| Frontend | Next.js 14, React 18, TypeScript, Tailwind CSS |
| Language models | Anthropic API |
| Speech-to-text | Groq Whisper endpoint |
| Text-to-speech | OpenAI TTS |
| Testing | pytest, pytest-asyncio |

The frontend dependency manifest and backend requirements file define the installed versions and packages.

## Getting started

### Quick setup on Windows PowerShell

From the repository root, run:

```powershell
.\setup.ps1
```

The script creates the backend virtual environment, installs Python dependencies, runs the backend tests, installs frontend dependencies with `npm ci`, and runs the production frontend build. It does not create or populate `backend/.env`; add your own provider credentials there when needed.


### Requirements

- Python 3.10+ (use a version supported by the backend dependencies)
- Node.js and npm
- API credentials for configured language and voice providers if you want provider-backed responses and audio

### 1. Backend

```bash
cd backend
python -m venv .venv
```

Activate the environment:

```bash
# Windows PowerShell
.venv\Scripts\Activate.ps1

# macOS / Linux
source .venv/bin/activate
```

Install dependencies:

```bash
python -m pip install -r requirements.txt
```

Copy backend/.env.example to backend/.env and add the provider credentials you intend to use. Do not commit the populated .env file.

Start the API:

```bash
uvicorn app.main:app --reload --port 8000
```

API documentation: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs).

### 2. Frontend

Open another terminal:

```bash
cd frontend
npm ci
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

### 3. Backend tests

From the backend directory, with the virtual environment active:

```bash
python -m pytest
```

The test suite includes API, evaluation-pipeline, aggregate, and travel-flow coverage. Provider calls are stubbed in the test setup where appropriate.

## API overview

The FastAPI application exposes endpoints for conversation sessions, scenario recommendations, evaluation reports, learner progress, and travel stages. The interactive API contract is available from the running backend at /docs.

## Security and configuration

- Keep provider credentials in the ignored local .env file.
- Use .env.example as the configuration reference.
- The current application is configured as a local, single-user experience; do not assume production authentication or multi-user isolation.
- Audio upload and provider behaviour depend on backend configuration.

## Current scope and future work

The repository documents the current v1 implementation. Streaming voice, multi-user authentication, PostgreSQL/pgvector scenario matching, exam modes, and teacher dashboards are future directions rather than claims about the current release.

## Project structure

```text
backend/
└── app/
    ├── api/        # HTTP route handlers
    ├── models/     # Database models
    ├── schemas/    # Request and response schemas
    ├── services/   # Conversation, evaluation, learner, travel, and provider logic
    └── utils/      # Audio and prompt utilities
frontend/
├── app/            # Application routes
├── components/     # UI, voice, conversation, and progress components
└── lib/            # API client, audio helpers, and types
```
