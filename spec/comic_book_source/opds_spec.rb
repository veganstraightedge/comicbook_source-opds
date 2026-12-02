RSpec.describe ComicBookSource::OPDS do
  let(:catalog_url) { 'https://cops.example/feed.php' }
  let(:user_agent)  { 'ComicBookSourceOPDSSpecs/1.0' }

  it 'has a version number' do
    expect(ComicBookSource::OPDS::VERSION).to eq '0.1.0'
  end

  it 'is named for its catalog’s host' do
    source = described_class.new(catalog_url:, user_agent:)

    expect(source.name).to eq 'cops.example'
  end

  it 'can be named' do
    source = described_class.new(catalog_url:, user_agent:, name: 'COPS demo')

    expect(source.name).to eq 'COPS demo'
  end

  it 'has its catalog as its home' do
    source = described_class.new(catalog_url:, user_agent:)

    expect(source.home_url).to eq catalog_url
  end

  it 'takes a username and password' do
    source = described_class.new(catalog_url:, user_agent:)

    expect(source.credentials).to eq ComicBookSource::Credentials.new(kind: :username_and_password)
  end

  it 'refuses a chunk size that can’t hold a byte' do
    expect { described_class.new(catalog_url:, user_agent:, chunk_size: 0) }
      .to raise_error ArgumentError, 'A chunk needs room for at least one byte.'
  end
end
