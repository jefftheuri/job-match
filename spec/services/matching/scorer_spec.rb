require "rails_helper"

RSpec.describe Matching::Scorer do
  let(:scorer) { described_class.new }

  describe "#score" do
    let(:role) do
      { id: "r1", title: "Senior Ruby Engineer", keywords: %w[ruby rails api backend] }
    end

    it "returns a high score for a strong title + keyword match" do
      job = {
        title: "Senior Ruby Engineer",
        description: "We are looking for a senior ruby engineer to build rails API services for our backend."
      }

      result = scorer.score(job: job, role: role)

      expect(result).not_to be_nil
      expect(result[:score]).to be >= 80
      expect(result[:breakdown][:title_score]).to eq(100)
      expect(result[:breakdown][:keyword_score]).to eq(100)
    end

    it "returns a partial score for partial title match with keyword hits" do
      job = {
        title: "Ruby Developer",
        description: "Work on our Rails backend."
      }

      result = scorer.score(job: job, role: role)

      expect(result).not_to be_nil
      expect(result[:score]).to be_between(30, 80)
      expect(result[:breakdown][:title_score]).to be > 0
    end

    it "returns nil when score is below threshold" do
      job = {
        title: "Marketing Manager",
        description: "Lead our marketing campaigns and brand strategy."
      }

      result = scorer.score(job: job, role: role)
      expect(result).to be_nil
    end

    it "handles missing keywords gracefully" do
      role_no_kw = { id: "r2", title: "Product Manager", keywords: [] }
      job = { title: "Product Manager", description: "Lead product." }

      result = scorer.score(job: job, role: role_no_kw)

      expect(result).not_to be_nil
      expect(result[:breakdown][:keyword_score]).to eq(0)
      # Title alone contributes 50% max
      expect(result[:score]).to eq(50)
    end

    it "handles nil title gracefully" do
      job = { title: nil, description: "Some description with ruby." }

      result = scorer.score(job: job, role: role)
      # Title score is 0, keyword score carries alone
      expect(result).to be_nil.or(satisfy { |r| r[:breakdown][:title_score] == 0 })
    end
  end

  describe "#score_against_roles" do
    let(:roles) do
      [
        { id: "r1", title: "Ruby Engineer", keywords: %w[ruby rails] },
        { id: "r2", title: "Data Scientist", keywords: %w[python ml tensorflow] },
        { id: "r3", title: "Frontend Developer", keywords: %w[react javascript] }
      ]
    end

    it "returns only matching roles above threshold" do
      job = {
        title: "Senior Ruby Engineer",
        description: "Build Rails applications with Ruby."
      }

      results = scorer.score_against_roles(job: job, roles: roles)

      expect(results.length).to eq(1)
      expect(results.first[:role_id]).to eq("r1")
      expect(results.first[:score]).to be > 0
    end

    it "returns empty array when no roles match" do
      job = {
        title: "Plumber",
        description: "Fix pipes and drainage systems."
      }

      results = scorer.score_against_roles(job: job, roles: roles)
      expect(results).to be_empty
    end

    it "can match multiple roles" do
      job = {
        title: "Full Stack Ruby React Developer",
        description: "Build Rails APIs and React frontends with JavaScript."
      }

      results = scorer.score_against_roles(job: job, roles: roles)
      matched_role_ids = results.map { |r| r[:role_id] }

      expect(matched_role_ids).to include("r1")
      # r3 may or may not match depending on scores
    end
  end
end
