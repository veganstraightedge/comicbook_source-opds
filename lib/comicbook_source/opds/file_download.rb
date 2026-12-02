require 'fileutils'

module ComicBookSource
  class OPDS
    # Writes a response's body to a new file a chunk at a time, yielding progress after each one.
    #
    # The file is created only when there's none at its path, in the same step, so a file is never
    # replaced. When writing fails or the block raises, the partial file is removed.
    class FileDownload
      def initialize chunk_size:, destination:, total_bytes:
        @chunk_size  = chunk_size
        @destination = destination
        @total_bytes = total_bytes
      end

      # Writes the response's body to the destination, yielding a DownloadProgress before the first
      # chunk and after each one
      def write(response, &)
        created  = false
        finished = false

        File.open destination, 'wbx' do |writer|
          created = true
          copy(response, writer:, &)
        end

        finished = true
      rescue Errno::EEXIST
        raise DestinationExistsError, destination
      ensure
        FileUtils.rm_f destination if created && !finished
      end

      private

      attr_reader :chunk_size, :destination, :total_bytes

      # Copies the response's body to writer, a chunk_size at a time
      def copy response, writer:
        bytes_written = 0
        buffer        = String.new(encoding: Encoding::BINARY)
        yield DownloadProgress.new(bytes_written:, total_bytes:) if block_given?

        response.read_body do |data|
          buffer << data

          while buffer.bytesize >= chunk_size
            chunk          = buffer.byteslice 0, chunk_size
            buffer         = buffer.byteslice(chunk_size..)
            bytes_written += writer.write chunk
            yield DownloadProgress.new(bytes_written:, total_bytes:) if block_given?
          end
        end

        return if buffer.empty?

        bytes_written += writer.write buffer
        yield DownloadProgress.new(bytes_written:, total_bytes:) if block_given?
      end
    end
  end
end
