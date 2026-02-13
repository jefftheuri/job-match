require_relative "firestore_mock"

RSpec.configure do |config|
  config.before(:each, type: :request) do
    @firestore_mock = FirestoreMock.new

    allow(CompaniesRepository).to receive(:new).and_return(CompaniesRepository.new(firestore: @firestore_mock))
    allow(JobsRepository).to receive(:new).and_return(JobsRepository.new(firestore: @firestore_mock))
    allow(RolesRepository).to receive(:new).and_return(RolesRepository.new(firestore: @firestore_mock))
    allow(MatchesRepository).to receive(:new).and_return(MatchesRepository.new(firestore: @firestore_mock))
    allow(RunsRepository).to receive(:new).and_return(RunsRepository.new(firestore: @firestore_mock))
  end
end
