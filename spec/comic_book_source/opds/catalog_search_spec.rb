RSpec.describe ComicBookSource::OPDS::CatalogSearch do
  let(:client) do
    ComicBookSource::OPDS::Client.new catalog_url: 'https://cops.example/feed.php',
                                      password:    nil,
                                      user_agent:  FixtureCatalog::USER_AGENT,
                                      username:    nil
  end

  it 'fills in a search link that is an OpenSearch template itself' do
    link = OPDS::Link.new href: 'search?q={searchTerms}', rels: ['search'], type: 'application/atom+xml'
    feed = OPDS::Feed.new title: 'Comics', links: [link]

    url = described_class.new(client:).url_for 'saga', feed:, feed_url: 'https://comics.example/opds/'

    expect(url).to eq 'https://comics.example/opds/search?q=saga'
  end
end
