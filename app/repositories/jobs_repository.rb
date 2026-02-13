class JobsRepository < BaseRepository
  COLLECTION = "jobs".freeze

  def find_by_company(company_id)
    where(:company_id, :==, company_id)
  end

  def find_by_external_id(external_id)
    where(:external_id, :==, external_id).first
  end

  def recent(limit: 50)
    return [] unless @firestore
    @firestore.col(collection_name)
      .order(:created_at, :desc)
      .limit(limit)
      .get
      .map { |doc| doc_to_hash(doc) }
  end
end
