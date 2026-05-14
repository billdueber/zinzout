require "zinzout/version"
require 'zlib'

module Zinzout
  DEFAULT_ENCODING = "utf-8"

  # Open a file (or $stdin) for reading, transparently handling gzip.
  # With a block, yields the IO, closes it afterwards, and returns nil.
  # Without a block, returns the raw IO (caller must close).
  def self.zin(filename = nil, encoding: DEFAULT_ENCODING)
    zin = Zin.open(filename, encoding)
    if block_given?
      yield zin.io
      zin.close
      nil
    else
      zin.io
    end
  end

  # Open a file (or $stdout) for writing, transparently handling gzip.
  # With a block, yields the IO, closes it afterwards, and returns nil.
  # Without a block, returns the raw IO (caller must close).
  def self.zout(filename = nil, encoding: DEFAULT_ENCODING)
    zout = Zout.open(filename, encoding)
    if block_given?
      yield zout.io
      zout.close
      nil
    else
      zout.io
    end
  end

  # Shared base for file-backed wrappers.
  class ZioBase
    attr_reader :io

    def initialize(filename, encoding)
      @io = io_from_file(filename, encoding)
    end

    def close
      @io.close
    end
  end

  # Shared base for $stdin/$stdout passthrough wrappers.
  class StdioWrapper
    attr_reader :io

    def initialize(io)
      @io = io
    end

    def close
      # no-op: never close $stdin/$stdout
    end
  end

  class ZinFile < ZioBase
    private

    def io_from_file(filename, encoding)
      Zlib::GzipReader.open(filename, encoding: encoding)
    rescue Zlib::GzipFile::Error
      ::File.open(filename, 'r', encoding: encoding)
    end
  end

  class ZoutFile < ZioBase
    private

    def io_from_file(filename, encoding)
      if filename.end_with?('.gz')
        Zlib::GzipWriter.open(filename, nil, nil, encoding: encoding)
      else
        ::File.open(filename, 'w', encoding: encoding)
      end
    end
  end

  class ZinStdin < StdioWrapper
    def initialize
      super($stdin)
    end
  end

  class ZoutStdout < StdioWrapper
    def initialize
      super($stdout)
    end
  end

  # Factory for input wrappers.
  class Zin
    def self.open(filename, encoding)
      filename.nil? ? ZinStdin.new : ZinFile.new(filename.to_s, encoding)
    end
  end

  # Factory for output wrappers.
  class Zout
    def self.open(filename, encoding)
      filename.nil? ? ZoutStdout.new : ZoutFile.new(filename.to_s, encoding)
    end
  end
end
