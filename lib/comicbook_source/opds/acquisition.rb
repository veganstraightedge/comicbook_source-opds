module ComicBookSource
  class OPDS
    # The acquisition relations downloaded from, in OPDS 1.2's and OPDS 2.0's names: generic and open
    # access
    ACQUISITION_RELATIONS = [
      ::OPDS::Relation::ACQUISITION,
      ::OPDS::Relation::OPEN_ACCESS,
      ::OPDS::Relation.short_name(::OPDS::Relation::ACQUISITION),
      ::OPDS::Relation.short_name(::OPDS::Relation::OPEN_ACCESS)
    ].freeze

    # The best of a publication's links to download it from: the one in the best of FORMATS, or the
    # first of those.
    #
    # Only links that give the file itself are taken: OPDS's generic and open access acquisition links.
    # Links to buy, borrow, sample or subscribe to it are left out.
    #
    # - url: the file's absolute URL, as a string
    # - format: the file's format, such as "cbz"
    Acquisition = Data.define :url, :format do
      # The best link to download publication from, resolved against the URL of the feed it's in, or
      # nil when it has none in a comic book format
      def self.for publication:, feed_url:
        candidates = publication.links.filter_map { candidate it, feed_url: }

        candidates.each_with_index.min_by { |acquisition, index| [DownloadFormat::PREFERRED.index(acquisition.format), index] }
                  &.first
      end

      # The link as an acquisition, when it gives the file itself in a comic book format
      def self.candidate link, feed_url:
        return unless link.rels.intersect? ACQUISITION_RELATIONS

        url    = Addressable::URI.join(feed_url, link.href)
        format = if link.type.nil?
                   DownloadFormat.for_extension File.extname(url.path)
                 else
                   DownloadFormat.for_media_type link.type
                 end
        return if format.nil?

        new(url: url.to_s, format:)
      rescue Addressable::URI::InvalidURIError
        nil
      end
    end
  end
end
