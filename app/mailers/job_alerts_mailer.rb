class JobAlertsMailer < ApplicationMailer
  def new_matches_email(to:, role:, matches:)
    @role = role
    @matches = matches

    mail(
      to: to,
      subject: "#{matches.length} new job match#{'es' if matches.length > 1} for \"#{role[:title]}\""
    )
  end
end
