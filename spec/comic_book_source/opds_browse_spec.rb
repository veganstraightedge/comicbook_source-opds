RSpec.describe ComicBookSource::OPDS, '#browse' do
  def source(catalog_url) = described_class.new(catalog_url:, user_agent: FixtureCatalog::USER_AGENT)

  def group(id, title) = ComicBookSource::Group.new(id:, title:)

  let(:cops)         { source 'https://cops.example/feed.php' }
  let(:lanraragi)    { source 'https://lanraragi.example/api/opds' }
  let(:test_catalog) { source 'https://test.opds.io/2.0/home.json' }

  it 'browses a navigation feed’s links as groups' do
    listing = cops.browse

    expect(listing.groups).to eq [
      group('https://cops.example/feed.php?page=1', 'Authors'),
      group('https://cops.example/feed.php?page=6', 'Series'),
      group('https://cops.example/feed.php?page=20', 'Publishers'),
      group('https://cops.example/feed.php?page=11', 'Tags'),
      group('https://cops.example/feed.php?page=22', 'Ratings'),
      group('https://cops.example/feed.php?page=17', 'Languages'),
      group('https://cops.example/feed.php?page=4', 'All books'),
      group('https://cops.example/feed.php?page=10', 'Recent additions')
    ]
    expect(listing.items).to be_empty
    expect(listing.next_cursor).to be_nil
  end

  it 'browses an acquisition feed’s publications as items' do
    listing = lanraragi.browse

    expect(listing.groups).to be_empty
    expect(listing.items.first).to eq ComicBookSource::Item.new(
      id:        'https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/download',
      title:     'Fate GO MEMO 3',
      publisher: 'wadamemo',
      cover_url: 'https://lanraragi.example/api/archives/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/thumbnail',
      format:    'cbz'
    )
    expect(listing.items.map(&:format)).to eq %w[cbz cbz cbz cbr pdf]
  end

  it 'lists a publication in its best format' do
    listing = cops.browse group('https://cops.example/feed.php?page=10', 'Recent additions')

    expect(listing.items.first).to eq ComicBookSource::Item.new(
      id:        'https://cops.example/download/19/Alice%27s%20Adventures%20in%20Wonderland%20-%20Lewis%20Carroll.pdf',
      title:     'Alice\'s Adventures in Wonderland',
      year:      1897,
      cover_url: 'https://cops.example/fetch.php?id=17',
      format:    'pdf'
    )
  end

  it 'lists a publication’s series and number' do
    swann = test_catalog.browse.items.find { it.title == 'Du côté de chez Swann' }

    expect(swann).to have_attributes series:    'À la recherche du temps perdu',
                                     number:    '1',
                                     year:      1913,
                                     publisher: 'Feedbooks',
                                     cover_url: 'https://test.opds.io/assets/swann/small.jpg',
                                     format:    'epub'
  end

  it 'lists OPDS 2.0 groups’ contents, and links to groups with a page of their own' do
    listing = test_catalog.browse

    expect(listing.groups.last(3)).to eq [
      group('https://test.opds.io/2.0/publications.json', 'French Classics'),
      group('https://test.opds.io/2.0/home.json', 'French Books'),
      group('https://test.opds.io/2.0/home.json', 'English Books')
    ]
    expect(listing.items.map(&:title)).to eq [
      'Moby-Dick',
      'Le Mystère de la chambre jaune',
      'Voyage au centre de la Terre',
      'Le Rouge et le Noir',
      'Madame Bovary',
      'Du côté de chez Swann',
      'Romeo and Juliet',
      'Jane Eyre'
    ]
  end

  it 'gives the next page’s URL as its cursor' do
    expect(lanraragi.browse.next_cursor).to eq 'https://lanraragi.example/api/opds?start=15'
  end

  it 'browses the next page at the cursor' do
    listing = lanraragi.browse cursor: 'https://lanraragi.example/api/opds?start=15'

    expect(listing.items.size).to eq 5
  end

  it 'refuses a cursor that isn’t a web URL' do
    expect { lanraragi.browse cursor: '15' }
      .to raise_error ComicBookSource::InvalidCursorError, '“15” isn’t a cursor this source gave out.'
  end

  it 'refuses a cursor whose page isn’t found' do
    expect { lanraragi.browse cursor: 'https://lanraragi.example/api/opds?start=999' }
      .to raise_error(ComicBookSource::InvalidCursorError) { expect(it.cursor).to end_with 'start=999' }
  end

  it 'browses into a group, resolving its links' do
    listing = test_catalog.browse group('https://test.opds.io/2.0/navigation.json', 'Explore')

    expect(listing.groups).to eq [
      group('https://test.opds.io/2.0/home.json', 'Best Selling (Absolute URI)'),
      group('https://test.opds.io/2.0/home.json', 'New Releases (Relative URI)'),
      group('https://test.opds.io/2.0/home.json', 'Staff Picks (Also Relative)'),
      group('https://test.opds.io/2.0/404.json', 'Categories (404)'),
      group('https://test.opds.io/2.0/navigation.json', 'Explore (Navigation Feed)')
    ]
  end

  it 'refuses a group the catalog doesn’t have' do
    categories = group 'https://test.opds.io/2.0/404.json', 'Categories (404)'

    expect { test_catalog.browse categories }
      .to raise_error ComicBookSource::GroupNotFoundError,
                      'There’s no group “https://test.opds.io/2.0/404.json” in this source.'
  end

  it 'refuses a group whose ID isn’t a web URL' do
    expect { test_catalog.browse group('Image/Saga', 'Saga') }
      .to raise_error(ComicBookSource::GroupNotFoundError) { expect(it.id).to eq 'Image/Saga' }
  end

  it 'raises the status of a failed request for the catalog' do
    missing = source 'https://cops.example/missing.php'

    expect { missing.browse }.to raise_error(ComicBookSource::OPDS::HTTPStatusError) { |error|
      expect([error.status, error.url]).to eq [404, 'https://cops.example/missing.php']
      expect(error.message).to eq 'The catalog answered https://cops.example/missing.php with HTTP status 404.'
    }
  end
end
