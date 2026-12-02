require 'net/http'

RSpec.describe FixtureCatalog do
  it 'serves a saved feed' do
    response = Net::HTTP.get_response URI('https://cops.example/feed.php'), 'User-Agent' => described_class::USER_AGENT

    expect(response.code).to eq '200'
    expect(response.body).to include '<title>COPS demo</title>'
  end

  it 'refuses a request without the test User-Agent' do
    response = Net::HTTP.get_response URI('https://cops.example/feed.php')

    expect(response.code).to eq '403'
  end
end
