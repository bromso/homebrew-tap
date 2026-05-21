class Singularmem < Formula
  desc "Local-first persistent memory layer for LLM workflows."
  homepage "https://github.com/bromso/singularmem"
  version "0.15.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-aarch64-apple-darwin.tar.xz"
      sha256 "95ec7776d4fd0a4b862aa7a725f2858990fefb63e3d5f20daba5764988476498"
    end
    if Hardware::CPU.intel?
      url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-x86_64-apple-darwin.tar.xz"
      sha256 "799798751020a95278132c590fd0317ee11be2e5844af8f9ab7e3c9b0f04d4c2"
    end
  end
  if OS.linux? && Hardware::CPU.intel?
    url "https://github.com/bromso/singularmem/releases/download/v0.15.0/singularmem-x86_64-unknown-linux-gnu.tar.xz"
    sha256 "072cd3e7c8332f7fb0fdbb891959b371716b03747438dee8aed345636b5b5745"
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
    bin.install "singularmem" if OS.mac? && Hardware::CPU.arm?
    bin.install "singularmem" if OS.mac? && Hardware::CPU.intel?
    bin.install "singularmem" if OS.linux? && Hardware::CPU.intel?

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
