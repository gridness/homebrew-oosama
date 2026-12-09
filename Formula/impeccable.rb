class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.40"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.40/impeccable-darwin-arm64", using: :nounzip
      sha256 "2bb2a957e75bcd359f9ae949e5a47a25144beb05c811c98a409a35a41680088d"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.40/impeccable-darwin-x64", using: :nounzip
      sha256 "12ac9caa05ea8ccf85e45a2440e602e1aac81690cbecb8834976895d9909ca0c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.40/impeccable-linux-arm64", using: :nounzip
      sha256 "668cfb24b4aab6d91f072b27a6f62e287550200df7b67189eb426abbe02f9aa4"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.40/impeccable-linux-x64", using: :nounzip
      sha256 "1c8c12821389e769069c29c6348018e0dd41c759e666b281bf1c74a66c587f68"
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
