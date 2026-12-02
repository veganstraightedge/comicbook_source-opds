module ComicBookSource
  class OPDS
    # The catalog answered the request for url with an HTTP status other than a success, such as 500
    class HTTPStatusError < ComicBookSource::Error
      attr_reader :status, :url

      def initialize status:, url:
        @status = status
        @url    = url
        super("The catalog answered #{url} with HTTP status #{status}.")
      end
    end
  end
end
