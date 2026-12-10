class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.42"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.42/impeccable-darwin-arm64", using: :nounzip
      sha256 "c040e2a2f1d766e37c0e94c46d64a6ef779bc083c2eb200cdefea4d567d0e4da"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.42/impeccable-darwin-x64", using: :nounzip
      sha256 "a53e9e0c31a679e1a87b4232d7ca81441bfcbea7657a766a68204d25f0fc0220"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.42/impeccable-linux-arm64", using: :nounzip
      sha256 "4c87027de8f631e97ff9ce35abf6c5a4589fb533fe13c5d0110e11a526b5b3f8"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.42/impeccable-linux-x64", using: :nounzip
      sha256 "13b32165c37a693bfc3f2a066f4f0ffe7941fa78740199ac3152f0ea8129a274"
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
