class Singularmem < Formula
  desc "Local-first persistent memory layer for LLM workflows."
  homepage "https://github.com/bromso/singularmem"
  version "0.16.0"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-aarch64-apple-darwin.tar.xz"
      sha256 "6a7c374cfd629bc06b17d5deb9cdbc9791f79a2252aa1710e2e9c75c477cf01c"
    end
    if Hardware::CPU.intel?
      url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-x86_64-apple-darwin.tar.xz"
      sha256 "9c38bd52b6e1fe548ff03c59bafc654fd5ae8b050fbd89200f1147b3cc3156ba"
    end
  end
  if OS.linux? && Hardware::CPU.intel?
    url "https://github.com/bromso/singularmem/releases/download/v0.16.0/singularmem-x86_64-unknown-linux-gnu.tar.xz"
    sha256 "aeca7bf57d15fef022261e5f811644fbc9a53bd170f28d04914911ac4f7bfb79"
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
