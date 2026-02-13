class FirestoreMock
  def initialize
    @collections = {}
  end

  def col(name)
    @collections[name] ||= CollectionMock.new(name)
  end

  class DocumentSnapshotMock
    attr_reader :document_id, :data

    def initialize(id, data)
      @document_id = id
      @data = data
    end

    def exists?
      !@data.nil?
    end
  end

  class DocumentReferenceMock
    attr_reader :document_id

    def initialize(id, collection)
      @document_id = id
      @collection = collection
    end

    def set(data)
      @collection.store[document_id] = data
    end

    def update(data)
      existing = @collection.store[document_id]
      return unless existing
      @collection.store[document_id] = existing.merge(data)
    end

    def delete
      @collection.store.delete(document_id)
    end

    def get
      data = @collection.store[document_id]
      DocumentSnapshotMock.new(document_id, data)
    end
  end

  class CollectionMock
    attr_reader :name, :store

    def initialize(name)
      @name = name
      @store = {}
      @counter = 0
    end

    def doc(id = nil)
      id ||= generate_id
      DocumentReferenceMock.new(id, self)
    end

    def get
      @store.map { |id, data| DocumentSnapshotMock.new(id, data) }
    end

    def where(field, operator, value)
      QueryMock.new(self, [{ field: field, operator: operator, value: value }])
    end

    def order(field, direction = :asc)
      QueryMock.new(self, [], order_by: { field: field, direction: direction })
    end

    def limit(n)
      QueryMock.new(self, [], limit_val: n)
    end

    private

    def generate_id
      @counter += 1
      "auto_id_#{@counter}"
    end
  end

  class QueryMock
    def initialize(collection, filters = [], order_by: nil, limit_val: nil)
      @collection = collection
      @filters = filters
      @order_by = order_by
      @limit_val = limit_val
    end

    def where(field, operator, value)
      QueryMock.new(@collection, @filters + [{ field: field, operator: operator, value: value }],
        order_by: @order_by, limit_val: @limit_val)
    end

    def order(field, direction = :asc)
      QueryMock.new(@collection, @filters, order_by: { field: field, direction: direction }, limit_val: @limit_val)
    end

    def limit(n)
      QueryMock.new(@collection, @filters, order_by: @order_by, limit_val: n)
    end

    def get
      results = @collection.store.select { |_id, data| matches_filters?(data) }

      docs = results.map { |id, data| DocumentSnapshotMock.new(id, data) }

      if @order_by
        docs = docs.sort_by { |doc| doc.data[@order_by[:field]] || "" }
        docs = docs.reverse if @order_by[:direction] == :desc
      end

      docs = docs.first(@limit_val) if @limit_val

      docs
    end

    private

    def matches_filters?(data)
      @filters.all? do |filter|
        actual = data[filter[:field]]
        case filter[:operator]
        when :== then actual == filter[:value]
        when :> then actual > filter[:value]
        when :< then actual < filter[:value]
        when :>= then actual >= filter[:value]
        when :<= then actual <= filter[:value]
        else false
        end
      end
    end
  end

  private_constant :DocumentSnapshotMock, :DocumentReferenceMock, :CollectionMock, :QueryMock
end
