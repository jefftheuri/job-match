module Runs
  class Orchestrator
    CONNECTOR_MAP = {
      "lever" => Connectors::LeverConnector,
      "greenhouse" => Connectors::GreenhouseConnector,
      "linkedin" => Connectors::LinkedinConnector
    }.freeze

    def initialize(
      companies_repo: CompaniesRepository.new,
      jobs_repo: JobsRepository.new,
      roles_repo: RolesRepository.new,
      matches_repo: MatchesRepository.new,
      runs_repo: RunsRepository.new,
      scorer: Matching::Scorer.new,
      email_service: nil
    )
      @companies_repo = companies_repo
      @jobs_repo = jobs_repo
      @roles_repo = roles_repo
      @matches_repo = matches_repo
      @runs_repo = runs_repo
      @scorer = scorer
      @email_service = email_service
    end

    def execute
      run = @runs_repo.create(attributes: { status: "running", started_at: Time.current.iso8601 })
      run_id = run[:id]
      stats = { companies_processed: 0, jobs_fetched: 0, jobs_new: 0, matches_found: 0 }

      begin
        companies = @companies_repo.active
        roles = @roles_repo.active

        companies.each do |company|
          process_company(company, roles, run_id, stats)
          stats[:companies_processed] += 1
        end

        @runs_repo.mark_completed(run_id, stats: stats)

        # Send notifications for new matches
        if @email_service && stats[:matches_found] > 0
          notification_result = @email_service.send_pending_notifications
          stats[:notifications_sent] = notification_result[:notified]
        end

        Rails.logger.info("[Orchestrator] Run #{run_id} completed: #{stats}")
      rescue => e
        @runs_repo.mark_failed(run_id, error: "#{e.class}: #{e.message}")
        Rails.logger.error("[Orchestrator] Run #{run_id} failed: #{e.message}")
        raise
      end

      { run_id: run_id, stats: stats }
    end

    private

    def process_company(company, roles, run_id, stats)
      connector = resolve_connector(company[:connector_type])
      return unless connector

      begin
        raw_jobs = connector.fetch_jobs(company)
        stats[:jobs_fetched] += raw_jobs.size

        raw_jobs.each do |job_attrs|
          job = upsert_job(job_attrs)
          stats[:jobs_new] += 1 if job[:_new]

          match_results = @scorer.score_against_roles(job: job, roles: roles)
          match_results.each do |match|
            create_match(job, match, run_id)
            stats[:matches_found] += 1
          end
        end
      rescue Connectors::BaseConnector::ConnectorError => e
        Rails.logger.warn("[Orchestrator] Skipping #{company[:name]}: #{e.message}")
      end
    end

    def resolve_connector(connector_type)
      klass = CONNECTOR_MAP[connector_type]
      unless klass
        Rails.logger.warn("[Orchestrator] Unknown connector type: #{connector_type}")
        return nil
      end
      klass.new
    end

    def upsert_job(job_attrs)
      existing = @jobs_repo.find_by_external_id(job_attrs[:external_id])

      if existing
        @jobs_repo.update(existing[:id], attributes: job_attrs)
        existing.merge(job_attrs).merge(_new: false)
      else
        created = @jobs_repo.create(attributes: job_attrs)
        created.merge(_new: true)
      end
    end

    def create_match(job, match, run_id)
      @matches_repo.create(attributes: {
        job_id: job[:id],
        role_id: match[:role_id],
        score: match[:score],
        breakdown: match[:breakdown],
        run_id: run_id,
        notified: false
      })
    end
  end
end
