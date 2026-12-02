module ComicBookSource
  class OPDS
    # A feed as a page of a listing, each link resolved against the URL the feed came from.
    #
    # Its groups are its navigation links, then, for each OPDS 2.0 group, a link to the group's own page
    # when it has one, and the group's navigation links. Its items are its publications, then each
    # group's, each listed once, and only those with a link to download in a comic book format. Its next
    # cursor is the URL of its next page.
    class FeedListing
      # A series position as an issue number: 3 as "3", and 0.5 as "0.5"
      def self.number position
        value = Float(position)

        value == value.round ? value.to_i.to_s : value.to_s
      end

      # The year a publication date starts with, such as 1913 for "1913-01-01", or nil when it doesn't
      # start with one
      def self.year published
        published.to_s[/\A\d{4}(?!\d)/]&.to_i
      end

      def initialize feed:, url:
        @feed = feed
        @url  = url
      end

      def listing = Listing.new(groups:, items:, next_cursor:)

      private

      attr_reader :feed, :url

      def groups
        links = feed.navigation.filter_map { group it }

        feed.groups.each do |opds_group|
          self_id = opds_group.self_link && absolute(opds_group.self_link.href)
          links << Group.new(id: self_id, title: opds_group.title) if self_id
          links.concat(opds_group.navigation.filter_map { group it })
        end

        links
      end

      def items
        publications = feed.publications + feed.groups.flat_map(&:publications)

        publications.filter_map { item it }.uniq(&:id)
      end

      def next_cursor = feed.next_link && absolute(feed.next_link.href)

      # The link as a group whose ID is its absolute URL, titled with its title, or else its URL, or nil
      # when its href isn't a URL
      def group link
        id = absolute link.href
        return if id.nil?

        Group.new(id:, title: link.title || id)
      end

      # The publication as an item whose ID is the absolute URL of its best acquisition link, or nil when
      # it has none in a comic book format
      def item publication
        acquisition = Acquisition.for(publication:, feed_url: url)
        return if acquisition.nil?

        series = publication.series.first
        cover  = publication.cover_link || publication.thumbnail_link

        Item.new id:        acquisition.url,
                 title:     publication.title,
                 cover_url: cover && absolute(cover.href),
                 format:    acquisition.format,
                 number:    series&.position && self.class.number(series.position),
                 publisher: publication.publisher,
                 series:    series&.name,
                 year:      publication.published && self.class.year(publication.published)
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
