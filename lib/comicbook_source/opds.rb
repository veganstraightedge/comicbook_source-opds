require 'addressable/uri'
require 'comicbook_source'
require 'opds/feed'
require 'uri'
require_relative 'opds/download_format'
require_relative 'opds/acquisition'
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

    private

    attr_reader :password
  end
end
