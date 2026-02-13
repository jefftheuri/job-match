# Job Match Platform

A Rails API application that aggregates job postings from multiple sources, matches them against user-defined roles using title and keyword scoring, and sends email alerts for new matches.

## Architecture

```
Cloud Scheduler (cron)
        |
        v
  POST /api/webhooks/run
        |
        v
  Runs::Orchestrator
   |         |         |
   v         v         v
 Lever   Greenhouse  LinkedIn
   |         |         |
   v         v         v
  Matching::Scorer  (title + keyword scoring)
        |
        v
  Firestore (jobs, matches, runs)
        |
        v
  Notifications::EmailService
        |
        v
  Email alerts per role
```

## Tech Stack

- **Ruby** 3.3.10
- **Rails** 8.1 (API-only)
- **Google Cloud Firestore** — document database (no ActiveRecord)
- **HTTParty** — HTTP client for external APIs
- **RSpec** — test framework (88 specs)
- **Google Cloud Run** — deployment target
- **Cloud Scheduler** — triggers periodic job fetching runs

## Prerequisites

- Ruby 3.3.10 (via rbenv)
- A Google Cloud project with Firestore enabled
- A service account with Firestore access (for local development)
- A RapidAPI key (for LinkedIn job search)
- SMTP credentials (for email notifications)

## Setup

```bash
# Clone the repo
git clone https://github.com/yourusername/job-match.git
cd job-match

# Install dependencies
bundle install

# Copy and configure environment variables
cp .env.example .env
# Edit .env with your credentials

# Run the test suite
bundle exec rspec
```

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| `GCP_PROJECT_ID` | Yes | Google Cloud project ID |
| `GCP_CREDENTIALS` | Local only | Path to service account JSON (Cloud Run uses default SA) |
| `RAILS_MASTER_KEY` | Yes | Rails master key for credentials |
| `RAPIDAPI_KEY` | Yes | RapidAPI key for LinkedIn job search |
| `MAILER_FROM` | No | Sender email address (default: `jobmatch@example.com`) |
| `SMTP_ADDRESS` | Production | SMTP server address |
| `SMTP_PORT` | Production | SMTP port (default: 587) |
| `SMTP_USERNAME` | Production | SMTP username |
| `SMTP_PASSWORD` | Production | SMTP password |

## API Endpoints

### Companies (CRUD)
```
GET    /api/companies          # List all companies
POST   /api/companies          # Create a company
GET    /api/companies/:id      # Show a company
PATCH  /api/companies/:id      # Update a company
DELETE /api/companies/:id      # Delete a company
```

### Roles (CRUD)
```
GET    /api/roles              # List all roles
POST   /api/roles              # Create a role
GET    /api/roles/:id          # Show a role
PATCH  /api/roles/:id          # Update a role
DELETE /api/roles/:id          # Delete a role
```

### Jobs (read-only)
```
GET    /api/jobs               # List recent jobs (?limit=50)
GET    /api/jobs/:id           # Show a job
```

### Matches (read-only)
```
GET    /api/matches            # List all matches (?role_id=X or ?run_id=X)
GET    /api/matches/:id        # Show a match
```

### Webhooks
```
POST   /api/webhooks/run       # Trigger a full fetch + match + notify run
```

### Health
```
GET    /up                     # Health check (returns 200 if app is live)
```

## Usage

### 1. Create a company

```bash
curl -X POST http://localhost:3000/api/companies \
  -H "Content-Type: application/json" \
  -d '{
    "company": {
      "name": "Acme Corp",
      "connector_type": "lever",
      "lever_id": "acme",
      "active": true
    }
  }'
```

Supported `connector_type` values: `lever`, `greenhouse`, `linkedin`

### 2. Create a role to match against

```bash
curl -X POST http://localhost:3000/api/roles \
  -H "Content-Type: application/json" \
  -d '{
    "role": {
      "title": "Senior Ruby Engineer",
      "keywords": ["ruby", "rails", "api", "backend"],
      "notification_email": "you@example.com",
      "active": true
    }
  }'
```

### 3. Trigger a run

```bash
curl -X POST http://localhost:3000/api/webhooks/run
```

This will:
1. Fetch jobs from all active companies via their connectors
2. Score each job against all active roles (title + keyword matching)
3. Store new matches in Firestore
4. Send email alerts for unnotified matches to each role's `notification_email`

## Connectors

| Connector | Source | API | Auth |
|-----------|--------|-----|------|
| `LeverConnector` | Lever | Public postings API (`/v0/postings/{company}`) | None (public) |
| `GreenhouseConnector` | Greenhouse | Board API (`/v1/boards/{token}/jobs`) | None (public) |
| `LinkedinConnector` | LinkedIn | RapidAPI (`linkedin-jobs-search`) | `RAPIDAPI_KEY` header |

## Matching Engine

Jobs are scored against roles using two weighted signals:

| Signal | Weight | Logic |
|--------|--------|-------|
| **Title match** | 50% | Tokenize both titles, compute overlap ratio |
| **Keyword match** | 50% | Check how many role keywords appear in job title + description |

Matches scoring **30 or above** (out of 100) are stored. Each match includes a score breakdown.

## Project Structure

```
app/
  controllers/api/       # API controllers (Companies, Roles, Jobs, Matches, Webhooks)
  mailers/               # JobAlertsMailer
  repositories/          # Firestore repositories (Base + 5 specialized)
  services/
    connectors/          # Lever, Greenhouse, LinkedIn connectors
    matching/            # Scorer (title + keyword logic)
    notifications/       # EmailService
    runs/                # Orchestrator (fetch -> match -> notify pipeline)
  views/job_alerts_mailer/  # Email templates (HTML + text)
config/
  initializers/firestore.rb # Firestore client setup
  routes.rb                 # API routes
spec/                       # 88 RSpec examples
```

## Testing

```bash
# Run all specs
bundle exec rspec

# Run with documentation format
bundle exec rspec --format documentation

# Run specific module
bundle exec rspec spec/repositories/
bundle exec rspec spec/services/connectors/
bundle exec rspec spec/services/matching/
bundle exec rspec spec/services/runs/
bundle exec rspec spec/services/notifications/
bundle exec rspec spec/requests/
bundle exec rspec spec/mailers/
```

All external HTTP calls are stubbed with WebMock. Firestore is mocked with an in-memory `FirestoreMock` — no cloud services needed to run tests.

## Deployment (Google Cloud Run)

### Via Cloud Build

```bash
gcloud builds submit --config cloudbuild.yaml \
  --substitutions=_RAILS_MASTER_KEY=your-master-key,_REGION=us-central1
```

### Via Docker

```bash
docker build -t job-match .
docker run -d -p 8080:8080 \
  -e RAILS_MASTER_KEY=your-key \
  -e GCP_PROJECT_ID=your-project \
  -e RAPIDAPI_KEY=your-key \
  --name job-match job-match
```

### Cloud Scheduler

Create a scheduler job to trigger runs periodically:

```bash
gcloud scheduler jobs create http job-match-run \
  --schedule="0 */6 * * *" \
  --uri="https://your-service-url/api/webhooks/run" \
  --http-method=POST \
  --location=us-central1
```

## License

MIT
