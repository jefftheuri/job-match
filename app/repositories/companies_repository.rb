class CompaniesRepository < BaseRepository
  COLLECTION = "companies".freeze

  def find_by_name(name)
    where(:name, :==, name).first
  end

  def find_by_connector(connector_type)
    where(:connector_type, :==, connector_type)
  end

  def active
    where(:active, :==, true)
  end
end
