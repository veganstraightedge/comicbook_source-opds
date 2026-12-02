require 'addressable/uri'
require 'comicbook_source'
require 'opds/feed'
require 'uri'
require_relative 'opds/download_format'
require_relative 'opds/download_name'
require_relative 'opds/file_download'
require_relative 'opds/acquisition'
require_relative 'opds/catalog_search'
require_relative 'opds/catalog_server'
require_relative 'opds/client'
require_relative 'opds/errors'
require_relative 'opds/feed_listing'
require_relative 'opds/version'

module ComicBookSource
  # Any OPDS catalog as a source of comic book files, such as Komga, Kavita, LANraragi or COPS
  #
  #   source = ComicBookSource::OPDS.new catalog_url: 'https://comics.example/opds',
  #                                      user_agent:  'MyApp/1.0',
  #                                      username:    'reader',
  #                                      password:    'secret'
  #   top = source.browse
  #
  # Inside this class, opds-feed's OPDS module is ::OPDS, since OPDS alone is this class.
  class OPDS
    attr_reader :catalog_url, :chunk_size, :name, :user_agent, :username

    # - catalog_url: the catalog's root feed, OPDS 1.2 or 2.0
    # - user_agent: names the app, such as "MyApp/1.0"
    # - chunk_size: how many bytes a download writes between progress reports
    # - name: the source's name, the catalog's host unless given
    # - password: the password that goes with username
    # - username: the username, for a catalog that needs one. Leave it out for a public catalog
    def initialize catalog_url:, user_agent:, chunk_size: 1_048_576, name: nil, password: nil, username: nil
      raise ArgumentError, 'A chunk needs room for at least one byte.' unless chunk_size.positive?

      @catalog_url = catalog_url.to_s
      @chunk_size  = chunk_size
      @name        = name || URI(@catalog_url).host || @catalog_url
      @password    = password
      @user_agent  = user_agent
      @username    = username
    end

    # The catalog's root feed
    def home_url = catalog_url

    # A username and a password, which a public catalog doesn't need, so both may be left blank
    def credentials = Credentials.new(kind: :username_and_password)

    # One page of the feed the group links to, or of the catalog's root feed when group is nil, as a
    # Listing.
    #
    # A feed's navigation links are its groups, with their absolute URLs as their IDs. A cursor is the
    # URL of a feed's next page, which is fetched instead.
    #
    # Raises GroupNotFoundError for a group whose ID isn't a web URL, or whose feed isn't found,
    # InvalidCursorError for such a cursor, and HTTPStatusError when the catalog answers with another
    # failure.
    def browse group = nil, cursor: nil
      return page_at cursor if cursor

      url = feed_url_for group

      listing_at url
    rescue HTTPStatusError => e
      raise GroupNotFoundError, group.id if group && e.status == 404

      raise
    end

    # One page of the catalog's results for query, as a Listing.
    #
    # They're found with the root feed's search link: an OPDS 2.0 template, or an OPDS 1.2 OpenSearch
    # description. A cursor is the URL of the results' next page, which is fetched instead. A blank
    # query, or a catalog without a search link, finds nothing. Raises InvalidCursorError for a cursor
    # that isn't a web URL, or whose page isn't found.
    def search query, cursor: nil
      return page_at cursor if cursor

      terms = query.strip
      return Listing.new if terms.empty?

      feed, feed_url = client.feed catalog_url
      url = CatalogSearch.new(client:).url_for(terms, feed:, feed_url:)
      return Listing.new if url.nil?

      listing_at url
    end

    # Downloads the item's file from its ID's URL into the folder to, making it when it isn't there, a
    # chunk at a time, and returns the downloaded file's path.
    #
    # The file is named for the last part of its URL when that ends in a comic book format's extension,
    # such as "Saga 1.cbz", or else for the item's title and format, the format read from the response's
    # media type when the item has none. Yields a DownloadProgress before the first chunk and after each
    # one. When the block raises, the download stops, its partial file is removed, and the error is
    # raised.
    #
    # Raises ItemNotFoundError for an item whose ID isn't a web URL, or whose file isn't found, and
    # DestinationExistsError rather than replace a file.
    def download(item, to:, &)
      raise ItemNotFoundError, item.id unless web_url? item.id

      client.fetch item.id do |response, url|
        format      = item.format || DownloadFormat.for_media_type(response['Content-Type'])
        name        = DownloadName.new(format:, title: item.title, url:).name
        destination = File.join to, name
        total_bytes = response['Content-Length']&.to_i

        FileUtils.mkdir_p to
        FileDownload.new(chunk_size:, destination:, total_bytes:).write(response, &)
        destination
      end
    rescue HTTPStatusError => e
      raise ItemNotFoundError, item.id if e.status == 404

      raise
    end

    private

    attr_reader :password

    def client = Client.new(catalog_url:, password:, user_agent:, username:)

    # The feed at url as a Listing
    def listing_at url
      feed, feed_url = client.feed url

      FeedListing.new(feed:, url: feed_url).listing
    end

    # The page at cursor: the URL of a feed's next page, as a listing gave it out
    def page_at cursor
      raise InvalidCursorError, cursor unless web_url? cursor

      listing_at cursor
    rescue HTTPStatusError => e
      raise InvalidCursorError, cursor if e.status == 404

      raise
    end

    # The feed the group links to, or the catalog's root feed when group is nil
    def feed_url_for group
      return catalog_url if group.nil?
      raise GroupNotFoundError, group.id unless web_url? group.id

      group.id
    end

    # Whether id is an absolute http or https URL
    def web_url? id
      uri = Addressable::URI.parse id.to_s

      %w[http https].include?(uri.scheme&.downcase) && !uri.host.to_s.empty?
    rescue Addressable::URI::InvalidURIError
      false
    end
  end
end
