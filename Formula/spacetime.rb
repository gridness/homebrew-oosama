class Spacetime < Formula
  desc "Command-line interface for SpacetimeDB"
  homepage "https://spacetimedb.com"
  version "2.19.0"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.19.0/spacetime-aarch64-apple-darwin.tar.gz"
    sha256 "a63ec3e14e7671bf5b76450c0c714b85dd53e8389cb18846cbd85096508c411f"
  else
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.19.0/spacetime-x86_64-apple-darwin.tar.gz"
    sha256 "00814985ac09171b7a976138a684e4b00e4f8988d8ecb792fe4c0b10fec0616c"
  end

  def caveats
    <<~EOS
      This formula uses Homebrew for SpacetimeDB version management.
      Upgrade with:

        brew upgrade spacetime

      SpacetimeDB stores user configuration and local database data
      outside the Homebrew prefix. These are intentionally preserved
      when the formula is uninstalled.

      Default locations:

        ~/.config/spacetime
        ~/.local/share/spacetime/data

      If you previously used the official SpacetimeDB installer, it may
      also have installed version-managed binaries under:

        ~/.local/share/spacetime/bin
        ~/.local/bin/spacetime
    EOS
  end

  def install
    bin.install "spacetimedb-cli" => "spacetime"
    bin.install "spacetimedb-standalone"
  end

  test do
    system bin/"spacetime", "--version"
  end
end
