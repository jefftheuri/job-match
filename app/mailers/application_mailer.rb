class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAILER_FROM", "jobmatch@example.com")
  layout "mailer"
end
