class MatchesRepository < BaseRepository
  COLLECTION = "matches".freeze

  def find_by_role(role_id)
    where(:role_id, :==, role_id)
  end

  def find_by_job(job_id)
    where(:job_id, :==, job_id)
  end

  def find_by_run(run_id)
    where(:run_id, :==, run_id)
  end

  def unnotified
    where(:notified, :==, false)
  end
end
