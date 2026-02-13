class BaseRepository
  attr_reader :collection_name

  def initialize(firestore: FIRESTORE)
    @firestore = firestore
    @collection_name = self.class::COLLECTION
  end

  def all
    return [] unless @firestore
    @firestore.col(collection_name).get.map { |doc| doc_to_hash(doc) }
  end

  def find(id)
    return nil unless @firestore
    doc = @firestore.col(collection_name).doc(id).get
    return nil unless doc.exists?
    doc_to_hash(doc)
  end

  def create(id: nil, attributes:)
    raise "Firestore is not configured" unless @firestore
    ref = if id
      @firestore.col(collection_name).doc(id)
    else
      @firestore.col(collection_name).doc
    end

    ref.set(attributes.merge(created_at: Time.current.iso8601, updated_at: Time.current.iso8601))
    find(ref.document_id)
  end

  def update(id, attributes:)
    raise "Firestore is not configured" unless @firestore
    doc_ref = @firestore.col(collection_name).doc(id)
    doc = doc_ref.get
    return nil unless doc.exists?

    doc_ref.update(attributes.merge(updated_at: Time.current.iso8601))
    find(id)
  end

  def delete(id)
    raise "Firestore is not configured" unless @firestore
    doc_ref = @firestore.col(collection_name).doc(id)
    doc = doc_ref.get
    return false unless doc.exists?

    doc_ref.delete
    true
  end

  def where(field, operator, value)
    return [] unless @firestore
    @firestore.col(collection_name).where(field, operator, value).get.map { |doc| doc_to_hash(doc) }
  end

  private

  def doc_to_hash(doc)
    { id: doc.document_id }.merge(doc.data)
  end
end
