require 'addressable/uri'

# Answers requests with the real feeds and files saved in spec/fixtures, as the catalogs they came from
# would, so no spec touches the network. Hand each WebMock request to #answer.
#
# A request without the test User-Agent is refused as forbidden, so a passing spec shows it's sent.
class FixtureCatalog
  USER_AGENT = 'ComicBookSourceOPDSSpecs/1.0'.freeze
  USERNAME   = 'reader'.freeze
  PASSWORD   = 'secret'.freeze

  NAVIGATION_FEED   = 'application/atom+xml;profile=opds-catalog;kind=navigation'.freeze
  ACQUISITION_FEED  = 'application/atom+xml;profile=opds-catalog;kind=acquisition'.freeze
  OPDS_JSON         = 'application/opds+json'.freeze
  OPEN_SEARCH       = 'application/opensearchdescription+xml'.freeze
  LANRARAGI_ARCHIVE = 'fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a'.freeze

  # How each URL is answered:
  #
  # - file: the saved file answered with, by its path in spec/fixtures
  # - type: the Content-Type answered with
  # - redirect: where to redirect to instead, with a 302
  # - needs_authorization: whether a request without the test username and password is refused with a 401
  # - refuses_authorization: whether a request with any Authorization header is refused with a 400, to
  #   show credentials aren't sent to another server
  ROUTES = {
    # COPS, an OPDS 1.2 catalog of ebooks, searched with OpenSearch
    'https://cops.example/feed.php'                                                                       => {
      file: 'opds1/cops-navigation.xml', type: NAVIGATION_FEED
    },
    'https://cops.example/feed.php?page=10'                                                               => {
      file: 'opds1/cops-recent-additions.xml', type: ACQUISITION_FEED
    },
    'https://cops.example/feed.php?page=8'                                                                => {
      file: 'opensearch/cops.xml', type: OPEN_SEARCH
    },
    'https://cops.example/feed.php?query=alice'                                                           => {
      file: 'opds1/cops-recent-additions.xml', type: ACQUISITION_FEED
    },
    'https://cops.example/download/19/Alice%27s%20Adventures%20in%20Wonderland%20-%20Lewis%20Carroll.pdf' => {
      file: 'files/single_page.pdf', type: 'application/pdf'
    },

    # LANraragi, an OPDS 1.2 catalog of comic book archives, a page at a time
    'https://lanraragi.example/api/opds'                                                                  => {
      file: 'opds1/lanraragi-page-2.xml', type: ACQUISITION_FEED
    },
    'https://lanraragi.example/api/opds?start=15'                                                         => {
      file: 'opds1/lanraragi-page-2.xml', type: ACQUISITION_FEED
    },
    "https://lanraragi.example/api/archives/#{LANRARAGI_ARCHIVE}/download"                                => {
      file: 'files/simple.cbz', type: 'application/x-cbz'
    },

    # The same LANraragi feed behind a username and password, and another server to be sent to
    'https://private.example/api/opds'                                                                    => {
      file: 'opds1/lanraragi-page-2.xml', type: ACQUISITION_FEED, needs_authorization: true
    },
    "https://private.example/api/archives/#{LANRARAGI_ARCHIVE}/download"                                  => {
      file: 'files/simple.cbz', type: 'application/x-cbz', needs_authorization: true
    },
    'https://private.example/elsewhere'                                                                   => {
      redirect: 'https://elsewhere.example/api/opds', needs_authorization: true
    },
    'https://elsewhere.example/api/opds'                                                                  => {
      file: 'opds1/lanraragi-page-2.xml', type: ACQUISITION_FEED, refuses_authorization: true
    },

    # The OPDS 2.0 test catalog
    'https://test.opds.io/2.0/home.json'                                                                  => {
      file: 'opds2/test-catalog-home.json', type: OPDS_JSON
    },
    'https://test.opds.io/2.0/navigation.json'                                                            => {
      file: 'opds2/test-catalog-navigation.json', type: OPDS_JSON
    },
    'https://test.opds.io/2.0/publications.json'                                                          => {
      file: 'opds2/test-catalog-publications.json', type: OPDS_JSON
    },

    # Feedbooks, an OPDS 2.0 catalog searched with a templated link
    'https://catalog.feedbooks.com/catalog.json'                                                          => {
      file: 'opds2/feedbooks-catalog.json', type: OPDS_JSON
    },
    'https://catalog.feedbooks.com/search.json?query=verne'                                               => {
      file: 'opds2/feedbooks-search-verne.json', type: OPDS_JSON
    }
  }.freeze

  def initialize fixtures_directory:
    @fixtures_directory = fixtures_directory
    @routes             = ROUTES.transform_keys { normalized it }
  end

  # The answer to a WebMock request, as a hash for #to_return
  def answer request
    return refuse status: 403 unless request.headers['User-Agent'] == USER_AGENT

    route = @routes[normalized(request.uri)]
    return refuse status: 404 unless route

    authorization = request.headers['Authorization']
    return refuse status: 401 if route[:needs_authorization] && authorization != expected_authorization
    return refuse status: 400 if route[:refuses_authorization] && authorization
    return { status: 302, headers: { 'Location' => route[:redirect] } } if route[:redirect]

    body = File.binread File.join(@fixtures_directory, route[:file])
    { status: 200, headers: { 'Content-Type' => route[:type], 'Content-Length' => body.bytesize.to_s }, body: }
  end

  private

  def refuse(status:) = { status:, headers: { 'Content-Length' => '0' }, body: '' }

  def expected_authorization = "Basic #{["#{USERNAME}:#{PASSWORD}"].pack('m0')}"

  def normalized(uri) = Addressable::URI.parse(uri.to_s).normalize.to_s
end
