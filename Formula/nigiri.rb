# typed: false
# frozen_string_literal: true

# Renovate updates the version, the release tags, and the checksums.
class Nigiri < Formula
  desc "Manage upstream VCS repositories and build artifacts across versions"
  homepage "https://github.com/oota-sushikuitee/nigiri"
  version "0.4.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/oota-sushikuitee/nigiri/releases/download/v0.4.0/nigiri_#{version}_darwin_amd64.tar.gz"
      sha256 "2ab15016eb7ad836edbe0aae5b49add623d97bd17725ccea05bc25e9f300a02b"

      define_method(:install) do
        bin.install "nigiri"
      end
    end
    if Hardware::CPU.arm?
      url "https://github.com/oota-sushikuitee/nigiri/releases/download/v0.4.0/nigiri_#{version}_darwin_arm64.tar.gz"
      sha256 "0eefb1864afb79b980f525066b75342bd2e7fd5831a2efa80ebbf7712e30b056"

      define_method(:install) do
        bin.install "nigiri"
      end
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/oota-sushikuitee/nigiri/releases/download/v0.4.0/nigiri_#{version}_linux_amd64.tar.gz"
      sha256 "96658507b55384507210fb4507c1382f62892cf64b39dbf9f9b75186acca847c"
      define_method(:install) do
        bin.install "nigiri"
      end
    end
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/oota-sushikuitee/nigiri/releases/download/v0.4.0/nigiri_#{version}_linux_arm64.tar.gz"
      sha256 "49922843a739eaf07cb92dc72616d2fa4610bc68b8e14909b3f4e2cc2e3fecc5"
      define_method(:install) do
        bin.install "nigiri"
      end
    end
  end

  test do
    system "#{bin}/nigiri", "--version"
  end
end
