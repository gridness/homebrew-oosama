class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.38"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.38/impeccable-darwin-arm64", using: :nounzip
      sha256 "89300938f66660d4ecf59eef02463b1ab3d359da1b51258df20d532d0e777a2c"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.38/impeccable-darwin-x64", using: :nounzip
      sha256 "91aaa3f2f79c0fc1010aeb0815c1fa982fbc7e733d18de073fb10d781e45b239"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.38/impeccable-linux-arm64", using: :nounzip
      sha256 "a998d2df463f5e7d115079d428397778fd46d4ec6c5611aafa6edfc9ca54ea8c"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.38/impeccable-linux-x64", using: :nounzip
      sha256 "bda1a88d9164b87f98b45c7aff8281ce0ba9f486d89e95c5c7ab88f4d619d3ac"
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
