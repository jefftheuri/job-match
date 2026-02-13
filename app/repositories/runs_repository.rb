class RunsRepository < BaseRepository
  COLLECTION = "runs".freeze

  def mark_completed(id, stats: {})
    update(id, attributes: { status: "completed", completed_at: Time.current.iso8601, stats: stats })
  end

  def mark_failed(id, error:)
    update(id, attributes: { status: "failed", failed_at: Time.current.iso8601, error: error })
  end

  def latest
    return nil unless @firestore
    @firestore.col(collection_name)
      .order(:created_at, :desc)
      .limit(1)
      .get
      .map { |doc| doc_to_hash(doc) }
      .first
  end
end
