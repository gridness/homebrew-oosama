class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.50"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.50/impeccable-darwin-arm64", using: :nounzip
      sha256 "ff2f19ef479ea326f5f1069c36b43ec78fed6ac4bdebfc864c177526ebb5fe65"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.50/impeccable-darwin-x64", using: :nounzip
      sha256 "9e8f3a8dc9608a98442f76e0681563785d9d78e08e3bc8daffe0fc754d705ad1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.50/impeccable-linux-arm64", using: :nounzip
      sha256 "f61baa3b376131e74e54087b76de8e301eccafc251709530a8e944da6d2d756e"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.50/impeccable-linux-x64", using: :nounzip
      sha256 "1c77be447aaf648e6faf693fe2a58fb75c0d504015fa51059fa67180815bfa35"
    end
  end

  def install
    executable = File.basename(stable.url)
    chmod 0755, executable
    bin.install executable => "impeccable"
  end

  test do
    assert_equal "impeccable-engine #{version}\n", shell_output("#{bin}/impeccable engine-probe")
  end
end
