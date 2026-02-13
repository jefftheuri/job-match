module Matching
  class Scorer
    TITLE_MATCH_WEIGHT = 50
    KEYWORD_MATCH_WEIGHT = 50
    MINIMUM_SCORE = 30

    # Scores a job against a role. Returns a hash with :score and :breakdown, or nil if below threshold.
    def score(job:, role:)
      title_score = compute_title_score(job[:title], role[:title])
      keyword_score = compute_keyword_score(job, role[:keywords] || [])

      total = (title_score * TITLE_MATCH_WEIGHT / 100.0 +
               keyword_score * KEYWORD_MATCH_WEIGHT / 100.0).round

      return nil if total < MINIMUM_SCORE

      {
        score: total,
        breakdown: {
          title_score: title_score,
          keyword_score: keyword_score
        }
      }
    end

    # Scores a job against all roles. Returns array of { role:, score:, breakdown: } for matches above threshold.
    def score_against_roles(job:, roles:)
      roles.filter_map do |role|
        result = score(job: job, role: role)
        next unless result

        { role_id: role[:id], **result }
      end
    end

    private

    # Title matching: tokenize both, compute overlap ratio
    def compute_title_score(job_title, role_title)
      return 0 if job_title.blank? || role_title.blank?

      job_tokens = tokenize(job_title)
      role_tokens = tokenize(role_title)

      return 0 if role_tokens.empty?

      matches = (job_tokens & role_tokens).size
      (matches.to_f / role_tokens.size * 100).round
    end

    # Keyword matching: check how many role keywords appear in the job's title + description
    def compute_keyword_score(job, keywords)
      return 0 if keywords.empty?

      searchable = "#{job[:title]} #{job[:description]}".downcase

      matches = keywords.count { |kw| searchable.include?(kw.downcase) }
      (matches.to_f / keywords.size * 100).round
    end

    def tokenize(text)
      text.downcase.gsub(/[^a-z0-9\s]/, "").split.reject { |w| w.length < 2 }
    end
  end
end
