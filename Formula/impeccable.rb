class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.37"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.37/impeccable-darwin-arm64", using: :nounzip
      sha256 "b3a688bfe38f25701a1b5c1a6f725945f58d06c2faa9e1ce7478ebde6ca203ab"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.37/impeccable-darwin-x64", using: :nounzip
      sha256 "a8b7e228350d54f24fad8c8c84ed6d1e6e2eec680043c2b817361d01a02c42f4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.37/impeccable-linux-arm64", using: :nounzip
      sha256 "d65c95cd432e10643c262ea14117a95fc20f63c92a2247b30829b9c4f1e6ef99"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.37/impeccable-linux-x64", using: :nounzip
      sha256 "1be3fcfbf9205c8e6aae76c8e4a0bc8ab2cd6c13dc84bc09fda50c8312ab6e63"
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
