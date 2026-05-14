require_relative('spec_helper')

RSpec.describe Zinzout do

  it "has a version number" do
    expect(Zinzout::VERSION).not_to be nil
  end

  # ── zin ──────────────────────────────────────────────────────────────────

  describe ".zin" do
    it "reads a plain file" do
      expect(Zinzout.zin(plain).first.chomp).to eq("one")
    end

    it "reads a gzipped file" do
      expect(Zinzout.zin(gzipped).first.chomp).to eq("one")
    end

    it "block form yields the IO and returns nil" do
      result = Zinzout.zin(plain) do |f|
        expect(f.readline.chomp).to eq("one")
      end
      expect(result).to be_nil
    end

    it "block form closes the file after the block" do
      io_ref = nil
      Zinzout.zin(plain) { |f| io_ref = f }
      expect(io_ref).to be_closed
    end

    it "block form works on a gzipped file" do
      result = Zinzout.zin(gzipped) do |f|
        expect(f.readline.chomp).to eq("one")
      end
      expect(result).to be_nil
    end

    it "accepts a Pathname" do
      expect(Zinzout.zin(Pathname.new(plain)).first.chomp).to eq("one")
    end

    it "returns $stdin when called with no filename" do
      expect(Zinzout.zin).to eq($stdin)
    end
  end

  # ── zout ─────────────────────────────────────────────────────────────────

  describe ".zout" do
    it "writes and reads back a gzipped file" do
      _, gz = tempfile_pair
      Zinzout.zout(gz) { |out| out.puts "one" }

      expect(Zlib::GzipReader.open(gz).first.chomp).to eq("one")
      expect(Zinzout.zin(gz).first.chomp).to eq("one")
    end

    it "block form returns nil" do
      _, gz = tempfile_pair
      result = Zinzout.zout(gz) { |out| out.puts "hello" }
      expect(result).to be_nil
    end

    it "writes and reads back a plain (non-gz) file" do
      path, _ = tempfile_pair
      Zinzout.zout(path) { |out| out.puts "hello" }
      Zinzout.zin(path) { |f| expect(f.readline.chomp).to eq("hello") }
    end

    it "accepts a Pathname" do
      _, gz = tempfile_pair
      gz_path = Pathname.new(gz)
      Zinzout.zout(gz_path) { |out| out.puts "one" }

      expect(Zlib::GzipReader.open(gz_path.to_s).first.chomp).to eq("one")
      expect(Zinzout.zin(gz_path).first.chomp).to eq("one")
    end

    it "returns $stdout when called with no filename" do
      expect(Zinzout.zout).to eq($stdout)
    end
  end

end
