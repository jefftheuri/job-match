require "rails_helper"
require_relative "../../support/firestore_mock"

RSpec.describe Notifications::EmailService do
  let(:firestore) { FirestoreMock.new }
  let(:matches_repo) { MatchesRepository.new(firestore: firestore) }
  let(:jobs_repo) { JobsRepository.new(firestore: firestore) }
  let(:roles_repo) { RolesRepository.new(firestore: firestore) }
  let(:companies_repo) { CompaniesRepository.new(firestore: firestore) }

  let(:service) do
    described_class.new(
      matches_repo: matches_repo,
      jobs_repo: jobs_repo,
      roles_repo: roles_repo,
      companies_repo: companies_repo
    )
  end

  before do
    companies_repo.create(id: "c1", attributes: { name: "Acme Corp" })
    roles_repo.create(id: "r1", attributes: {
      title: "Ruby Engineer", notification_email: "user@example.com", active: true
    })
    jobs_repo.create(id: "j1", attributes: {
      title: "Senior Ruby Dev", company_id: "c1", location: "Remote", url: "https://example.com/j1"
    })
    jobs_repo.create(id: "j2", attributes: {
      title: "Rails Developer", company_id: "c1", location: "NYC", url: "https://example.com/j2"
    })
  end

  describe "#send_pending_notifications" do
    context "with unnotified matches" do
      before do
        matches_repo.create(id: "m1", attributes: {
          role_id: "r1", job_id: "j1", score: 90, run_id: "run1", notified: false
        })
        matches_repo.create(id: "m2", attributes: {
          role_id: "r1", job_id: "j2", score: 75, run_id: "run1", notified: false
        })
      end

      it "sends an email and marks matches as notified" do
        result = service.send_pending_notifications

        expect(result[:notified]).to eq(2)

        # Verify matches are marked as notified
        m1 = matches_repo.find("m1")
        m2 = matches_repo.find("m2")
        expect(m1[:notified]).to be true
        expect(m1[:notified_at]).to be_present
        expect(m2[:notified]).to be true
      end

      it "sends the email with correct content" do
        service.send_pending_notifications

        mail = ActionMailer::Base.deliveries.last
        expect(mail).not_to be_nil
        expect(mail.to).to eq(["user@example.com"])
        expect(mail.subject).to include("Ruby Engineer")
      end
    end

    context "with no unnotified matches" do
      it "returns zero notified" do
        result = service.send_pending_notifications
        expect(result[:notified]).to eq(0)
      end
    end

    context "when role has no notification_email" do
      before do
        roles_repo.create(id: "r2", attributes: { title: "No Email Role", active: true })
        matches_repo.create(id: "m3", attributes: {
          role_id: "r2", job_id: "j1", score: 80, run_id: "run1", notified: false
        })
      end

      it "skips roles without notification_email" do
        result = service.send_pending_notifications
        expect(result[:notified]).to eq(0)
      end
    end
  end
end
