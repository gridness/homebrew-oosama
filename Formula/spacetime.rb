class Spacetime < Formula
  desc "Command-line interface for SpacetimeDB"
  homepage "https://spacetimedb.com"
  version "2.17.0"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.17.0/spacetime-aarch64-apple-darwin.tar.gz"
    sha256 "1431441cc6a9cb34ab528ccbcb889260a0bab00759e57e5927a3235303eccd00"
  else
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.17.0/spacetime-x86_64-apple-darwin.tar.gz"
    sha256 "ed8e081730567b88f1a48c9ec6ce266f96dd2500e17a0b6883e9848990383627"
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
