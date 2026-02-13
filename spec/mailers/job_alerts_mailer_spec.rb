require "rails_helper"

RSpec.describe JobAlertsMailer, type: :mailer do
  describe "#new_matches_email" do
    let(:role) { { id: "r1", title: "Ruby Engineer" } }
    let(:matches) do
      [
        { job_title: "Senior Ruby Dev", company_name: "Acme", location: "Remote", url: "https://example.com/job/1", score: 90 },
        { job_title: "Rails Developer", company_name: "Beta Inc", location: "NYC", url: "https://example.com/job/2", score: 75 }
      ]
    end

    let(:mail) do
      described_class.new_matches_email(to: "user@example.com", role: role, matches: matches)
    end

    it "renders the correct subject" do
      expect(mail.subject).to eq('2 new job matches for "Ruby Engineer"')
    end

    it "sends to the correct recipient" do
      expect(mail.to).to eq(["user@example.com"])
    end

    it "renders the sender" do
      expect(mail.from).to eq(["jobmatch@example.com"])
    end

    it "includes job titles in the HTML body" do
      expect(mail.html_part.body.to_s).to include("Senior Ruby Dev")
      expect(mail.html_part.body.to_s).to include("Rails Developer")
    end

    it "includes scores in the HTML body" do
      expect(mail.html_part.body.to_s).to include("90%")
      expect(mail.html_part.body.to_s).to include("75%")
    end

    it "includes job links in the HTML body" do
      expect(mail.html_part.body.to_s).to include("https://example.com/job/1")
    end

    it "includes job titles in the text body" do
      expect(mail.text_part.body.to_s).to include("Senior Ruby Dev")
      expect(mail.text_part.body.to_s).to include("Rails Developer")
    end

    context "with a single match" do
      let(:matches) do
        [{ job_title: "Ruby Dev", company_name: "Acme", location: "Remote", url: nil, score: 85 }]
      end

      it "uses singular subject" do
        expect(mail.subject).to eq('1 new job match for "Ruby Engineer"')
      end

      it "handles nil url gracefully" do
        expect(mail.html_part.body.to_s).to include("N/A")
      end
    end
  end
end
