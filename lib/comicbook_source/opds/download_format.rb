module ComicBookSource
  class OPDS
    # The comic book format an acquisition link gives, from its media type or its file's extension
    module DownloadFormat
      # The formats a catalog's files are downloaded in, as lowercase extensions, best first
      PREFERRED = %w[cbz cbr cb7 cbt pdf epub].freeze

      # The format each media type is, by its lowercase type and subtype.
      #
      # A plain ZIP, RAR, 7z or TAR archive in a comic book catalog is taken to be a comic book one.
      MEDIA_TYPES = {
        'application/epub+zip'          => 'epub',
        'application/pdf'               => 'pdf',
        'application/vnd.comicbook+zip' => 'cbz',
        'application/vnd.comicbook-rar' => 'cbr',
        'application/vnd.rar'           => 'cbr',
        'application/x-7z-compressed'   => 'cb7',
        'application/x-cb7'             => 'cb7',
        'application/x-cbr'             => 'cbr',
        'application/x-cbt'             => 'cbt',
        'application/x-cbz'             => 'cbz',
        'application/x-rar-compressed'  => 'cbr',
        'application/x-tar'             => 'cbt',
        'application/zip'               => 'cbz'
      }.freeze

      # The format a file of media_type is, ignoring case and parameters, or nil when it isn't a comic
      # book format
      def self.for_media_type media_type
        return if media_type.nil?

        essence = media_type.split(';', 2).first.to_s.strip.downcase
        MEDIA_TYPES[essence]
      end

      # The format a file with the extension is, with or without its dot, ignoring case, or nil when it
      # isn't a comic book format
      def self.for_extension extension
        format = extension.delete_prefix('.').downcase

        format if PREFERRED.include? format
      end
    end

    # The formats a catalog's files are listed and downloaded in, as lowercase extensions, best first
    FORMATS = DownloadFormat::PREFERRED
  end
end
