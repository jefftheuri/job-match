class RolesRepository < BaseRepository
  COLLECTION = "roles".freeze

  def active
    where(:active, :==, true)
  end
end
