module ComicBookSource
  class OPDS
    # The server a catalog is on: its URL's scheme, host and port, the only one its username and password
    # are sent to
    CatalogServer = Data.define :scheme, :host, :port do
      # The server url is on
      def self.of url
        uri = Addressable::URI.parse url.to_s

        new scheme: uri.scheme&.downcase, host: uri.host&.downcase, port: uri.inferred_port
      end

      # Whether url is on this server
      def serves?(url) = self == CatalogServer.of(url)
    end
  end
end
