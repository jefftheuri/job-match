module Notifications
  class EmailService
    def initialize(
      matches_repo: MatchesRepository.new,
      jobs_repo: JobsRepository.new,
      roles_repo: RolesRepository.new,
      companies_repo: CompaniesRepository.new
    )
      @matches_repo = matches_repo
      @jobs_repo = jobs_repo
      @roles_repo = roles_repo
      @companies_repo = companies_repo
    end

    def send_pending_notifications
      unnotified = @matches_repo.unnotified
      return { notified: 0 } if unnotified.empty?

      # Group matches by role
      grouped = unnotified.group_by { |m| m[:role_id] }
      total_notified = 0

      grouped.each do |role_id, matches|
        role = @roles_repo.find(role_id)
        next unless role
        next unless role[:notification_email]

        enriched_matches = enrich_matches(matches)

        JobAlertsMailer.new_matches_email(
          to: role[:notification_email],
          role: role,
          matches: enriched_matches
        ).deliver_now

        # Mark as notified
        matches.each do |match|
          @matches_repo.update(match[:id], attributes: { notified: true, notified_at: Time.current.iso8601 })
        end

        total_notified += matches.size
        Rails.logger.info("[EmailService] Sent #{matches.size} match alerts for role '#{role[:title]}' to #{role[:notification_email]}")
      end

      { notified: total_notified }
    end

    private

    def enrich_matches(matches)
      matches.map do |match|
        job = @jobs_repo.find(match[:job_id]) || {}
        company = job[:company_id] ? @companies_repo.find(job[:company_id]) : nil

        {
          job_title: job[:title] || "Unknown",
          company_name: company ? company[:name] : "Unknown",
          location: job[:location],
          url: job[:url],
          score: match[:score]
        }
      end
    end
  end
end
