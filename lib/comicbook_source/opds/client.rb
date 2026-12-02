require 'net/http'

module ComicBookSource
  class OPDS
    # Requests a catalog's feeds and files, naming the app, and following redirects
    class Client
      # How many redirects a request follows before it gives up
      MAX_REDIRECTS = 10

      def initialize catalog_url:, user_agent:
        @catalog_url = catalog_url
        @user_agent  = user_agent
      end

      # The feed at url, OPDS 1.2 or 2.0, and the URL it came from, to resolve its links against
      def feed url
        body, feed_url = get url

        [::OPDS::Feed.parse(body), feed_url]
      end

      # What's at url, and the URL it came from, after any redirects
      def get url
        fetch(url) { |response, final_url| [response.body, final_url] }
      end

      # Requests url, following up to MAX_REDIRECTS redirects, and yields the successful response, before
      # its body is read, and the URL it came from. Returns what the block returns.
      def fetch(url, redirects: 0, &)
        uri = URI url

        Net::HTTP.start uri.host, uri.port, use_ssl: uri.scheme == 'https' do |http|
          http.request request_for(uri) do |response|
            location = response['Location'] if response.is_a?(Net::HTTPRedirection) && redirects < MAX_REDIRECTS
            return follow(location, from: url, redirects:, &) if location

            check response, url: url
            return yield response, url
          end
        end
      end

      private

      attr_reader :catalog_url, :user_agent

      # A GET request for uri, naming the app
      def request_for uri
        request = Net::HTTP::Get.new uri
        request['User-Agent'] = user_agent
        request
      end

      # Fetches the redirect's location, resolved against the URL redirected from
      def follow(location, from:, redirects:, &)
        fetch Addressable::URI.join(from, location).to_s, redirects: redirects + 1, &
      end

      # Raises HTTPStatusError unless response is a success
      def check response, url:
        return if response.is_a? Net::HTTPSuccess

        raise HTTPStatusError.new(status: response.code.to_i, url:)
      end
    end
  end
end
