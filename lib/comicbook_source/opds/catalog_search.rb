module ComicBookSource
  class OPDS
    # Finds the URL of a catalog's search results from its root feed's search link.
    #
    # An OPDS 2.0 search link is a template with a query variable. An OPDS 1.2 search link leads to an
    # OpenSearch description, whose Atom URL template is filled in, unless the link is such a template
    # itself.
    class CatalogSearch
      def initialize client:
        @client = client
      end

      # The URL of the catalog's results for terms, or nil when its root feed, from feed_url, has no
      # search link
      def url_for terms, feed:, feed_url:
        link = feed.search_link
        return if link.nil?
        return absolute(link.expand(query: terms), base: feed_url) if link.templated?

        if link.href.include? '{searchTerms}'
          template = ::OPDS::OpenSearchURL.new template: link.href, type: link.type.to_s
          return absolute(template.search_href(terms:), base: feed_url)
        end

        description_url = absolute link.href, base: feed_url
        return if description_url.nil?

        url_from_description terms, description_url:
      end

      private

      attr_reader :client

      # The URL of the results for terms from the OpenSearch description at description_url
      def url_from_description terms, description_url:
        xml, url    = client.get description_url
        description = ::OPDS::OpenSearchDescription.from_xml xml
        template    = description.atom_url || description.urls.first
        return if template.nil?

        absolute template.search_href(terms:), base: url
      end

      # The href resolved against base, or nil when it isn't a URL
      def absolute href, base:
        Addressable::URI.join(base, href).to_s
      rescue Addressable::URI::InvalidURIError
        nil
      end
    end
  end
end
