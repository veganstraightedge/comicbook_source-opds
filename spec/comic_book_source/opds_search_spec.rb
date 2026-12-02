RSpec.describe ComicBookSource::OPDS, '#search' do
  def source(catalog_url) = described_class.new(catalog_url:, user_agent: FixtureCatalog::USER_AGENT)

  let(:cops) { source 'https://cops.example/feed.php' }

  it 'searches with the catalog’s OpenSearch description' do
    listing = cops.search 'alice'

    expect(listing.items.first.title).to eq 'Alice\'s Adventures in Wonderland'
    expect(listing.items.size).to eq 14
  end

  it 'searches with the catalog’s templated search link' do
    listing = source('https://catalog.feedbooks.com/catalog.json').search 'verne'

    expect(listing.next_cursor).to eq 'https://catalog.feedbooks.com/search.json?page=2&query=verne'
  end

  it 'searches the next page at the cursor' do
    listing = cops.search 'alice', cursor: 'https://cops.example/feed.php?query=alice'

    expect(listing.items.first.title).to eq 'Alice\'s Adventures in Wonderland'
  end

  it 'finds nothing for a blank query' do
    expect(cops.search('  ')).to eq ComicBookSource::Listing.new
  end

  it 'finds nothing in a catalog that can’t be searched' do
    expect(source('https://lanraragi.example/api/opds').search('fate')).to eq ComicBookSource::Listing.new
  end

  it 'refuses a cursor that isn’t a web URL' do
    expect { cops.search 'alice', cursor: '2' }.to raise_error ComicBookSource::InvalidCursorError
  end
end
