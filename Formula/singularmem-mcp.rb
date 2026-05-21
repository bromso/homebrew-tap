class SingularmemMcp < Formula
  desc "Model Context Protocol (MCP) server for Singularmem (stdio transport, read-only foundation)."
  homepage "https://github.com/bromso/singularmem"
  version "0.16.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-mcp-aarch64-apple-darwin.tar.xz"
      sha256 "c1248425abd77711b92b4e4d64eba1de2b388a2aeef9cce34fce4a961dd5724b"
    end
    if Hardware::CPU.intel?
      url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-mcp-x86_64-apple-darwin.tar.xz"
      sha256 "4c22efe57c6effeae273a52b5f9ab372839eccde42a6c5905399049344682d0d"
    end
  end
  if OS.linux? && Hardware::CPU.intel?
    url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-mcp-x86_64-unknown-linux-gnu.tar.xz"
    sha256 "4febcac353c4c60920e80df45288ade9891d58c968e7720cc76167b6a2ed9abd"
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
