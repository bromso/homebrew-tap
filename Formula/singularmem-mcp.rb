class SingularmemMcp < Formula
  desc "Model Context Protocol (MCP) server for Singularmem (stdio transport, read-only foundation)."
  homepage "https://github.com/bromso/singularmem"
  version "0.15.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "606c2196a91d27f29cd3124f35dd0a77396d6d8ed972dd9759222b039fc0f9a9"
    end
    if Hardware::CPU.intel?
      url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "fe4ac2f0d8c001e5f797b572c90035d06a274d8807474dbc40348851922ffde3"
    end
  end
  if OS.linux? && Hardware::CPU.intel?
    url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-mcp-x86_64-unknown-linux-gnu.tar.xz"
    sha256 "ea7b5d030f19342b3ebfbe56f001b299cc03618c05dc652ca0da1f8a6a955f74"
  end
  license "Apache-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":     {},
    "x86_64-apple-darwin":      {},
    "x86_64-unknown-linux-gnu": {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    bin.install "singularmem-mcp" if OS.mac? && Hardware::CPU.arm?
    bin.install "singularmem-mcp" if OS.mac? && Hardware::CPU.intel?
    bin.install "singularmem-mcp" if OS.linux? && Hardware::CPU.intel?

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
