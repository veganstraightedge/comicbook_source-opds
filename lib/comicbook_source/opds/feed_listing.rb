module ComicBookSource
  class OPDS
    # A feed as a page of a listing, each link resolved against the URL the feed came from.
    #
    # Its groups are its navigation links, as groups whose IDs are their absolute URLs. Its next cursor
    # is the URL of its next page.
    class FeedListing
      def initialize feed:, url:
        @feed = feed
        @url  = url
      end

      def listing = Listing.new(groups:, next_cursor:)

      private

      attr_reader :feed, :url

      def groups = feed.navigation.filter_map { group it }

      def next_cursor = feed.next_link && absolute(feed.next_link.href)

      # The link as a group, titled with its title, or else its URL, or nil when its href isn't a URL
      def group link
        id = absolute link.href
        return if id.nil?

        Group.new(id:, title: link.title || id)
      end

      # The href resolved against the feed's URL, or nil when it isn't a URL
      def absolute href
        Addressable::URI.join(url, href).to_s
      rescue Addressable::URI::InvalidURIError
        nil
      end
    end
  end
end
