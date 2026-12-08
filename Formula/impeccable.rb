class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.39"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.39/impeccable-darwin-arm64", using: :nounzip
      sha256 "9fa1b1e1374573d32b016e94869fd55e66a72db45910fbe8e087905b99ad4177"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.39/impeccable-darwin-x64", using: :nounzip
      sha256 "916267db6943c56b612519a8967c154740c2151f85c4587d3f4631317c6387b7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.39/impeccable-linux-arm64", using: :nounzip
      sha256 "ec9d8b5703f0c6718144123f4591b4bf4d495cb20e920e277fa6f3e2d1bf4ff1"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.39/impeccable-linux-x64", using: :nounzip
      sha256 "b13070ec5baa9fa61dffea35ba18ce99b877b0f72b3dbca62e7ece68d8ec8ce4"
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
