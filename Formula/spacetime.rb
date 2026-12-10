class Spacetime < Formula
  desc "Command-line interface for SpacetimeDB"
  homepage "https://spacetimedb.com"
  version "2.18.0"

  depends_on :macos

  if Hardware::CPU.arm?
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.18.0/spacetime-aarch64-apple-darwin.tar.gz"
    sha256 "16c112050129c2d71d48529d9a27403a1461f6a797708033936a6acd4b596610"
  else
    url "https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.18.0/spacetime-x86_64-apple-darwin.tar.gz"
    sha256 "3dc9a19759935a68b6f9eb1e4cc022d0be80b709fd28ca484e3757cbac7753df"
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
