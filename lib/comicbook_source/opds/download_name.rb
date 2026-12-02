module ComicBookSource
  class OPDS
    # The name a downloaded file is saved under.
    #
    # It's the last part of the file's URL when that ends in a comic book format's extension, such as
    # "Saga 1.cbz". Otherwise it's the item's title, with its format as its extension when that's known.
    # Slashes and colons become hyphens, and leading dots and surrounding spaces are dropped, so the name
    # can't lead out of the folder or hide the file.
    class DownloadName
      def initialize format:, title:, url:
        @format = format
        @title  = title
        @url    = url
      end

      def name
        return safe(last_path_component) if DownloadFormat.for_extension File.extname(last_path_component)

        name = safe title
        format ? "#{name}.#{format}" : name
      end

      private

      attr_reader :format, :title, :url

      # The URL's last path segment, percent-decoded
      def last_path_component
        segment = Addressable::URI.parse(url).path.split('/').last.to_s

        Addressable::URI.unencode_component segment
      end

      # The name as a file name in a folder: "download" when nothing's left of it
      def safe name
        replaced = name.to_s.tr '/:', '--'
        shown    = replaced.strip.sub(/\A\.+/, '').strip

        shown.empty? ? 'download' : shown
      end
    end
  end
end
