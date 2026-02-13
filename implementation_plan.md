# Job Match Platform Implementation Plan

Based on the provided architecture, we will build an MVP job matching platform focusing on reliability and simplicity.

## Goals
- Aggregate jobs from multiple sources (Lever, Greenhouse, LinkedIn).
- Store job data in Firestore.
- Match jobs to user-defined roles based on title and keywords.
- send email notifications for matches.
- Deploy to Cloud Run with Cloud Scheduler.

## User Review Required
> [!IMPORTANT]
> **LinkedIn Integration**: The plan suggests using RapidAPI for LinkedIn as direct scraping is blocked and the official API requires partnership. You will need a RapidAPI key.
> **Firestore**: Ensure a Google Cloud Project is set up with Firestore in Datastore mode (or Native mode) and a service account is available.

## Proposed Changes

### 1. Project Initialization
#### [NEW] [Rails New](file:///home/cobraball/platforms/job-match)
- Initialize a new Rails API-only application.
- Configure `google-cloud-firestore` and `httparty`.
- Setup RSpec for testing.

### 2. Core Infrastructure
#### [NEW] [Base Repository](file:///home/cobraball/platforms/job-match/app/repositories/base_repository.rb)
- Implement `BaseRepository` to handle Firestore connections and common CRUD operations.
#### [NEW] [Repositories](file:///home/cobraball/platforms/job-match/app/repositories)
- Implement specific repositories: `CompaniesRepository`, `JobsRepository`, `RolesRepository`, `MatchesRepository`, `RunsRepository`.

### 3. Service Layer (Connectors & Matching)
#### [NEW] [Connectors](file:///home/cobraball/platforms/job-match/app/services/connectors)
- `BaseConnector` pattern.
- Implement `LeverConnector` and `GreenhouseConnector`.
- Implement `LinkedinConnector` (RapidAPI).
#### [NEW] [Matching Service](file:///home/cobraball/platforms/job-match/app/services/matching/scorer.rb)
- Implement scoring logic based on title and keywords.
#### [NEW] [Orchestrator](file:///home/cobraball/platforms/job-match/app/services/runs/orchestrator.rb)
- Manage the job fetching and matching workflow.

### 4. API & Webhooks
#### [NEW] [Controllers](file:///home/cobraball/platforms/job-match/app/controllers)
- CRUD controllers for Companies, Roles, Jobs.
- `Api::WebhooksController` for Cloud Scheduler triggers.

### 5. Notifications
#### [NEW] [Mailers](file:///home/cobraball/platforms/job-match/app/mailers/job_alerts_mailer.rb)
- Email templates for new matches.

## Verification Plan

### Automated Tests
- Unit tests for Connectors (mocking HTTP requests).
- Unit tests for the Scorer logic.
- Integration tests for the Orchestrator flow.

### Manual Verification
- Run the orchestrator manually via Rails console.
- Verify data in Firestore console.
- Trigget the webhook endpoint locally.
