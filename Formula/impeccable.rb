class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.36"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.36/impeccable-darwin-arm64", using: :nounzip
      sha256 "c7450a969723fa96c037b749f05ca88b3cd4023078d34dfe3d06d648c1362c87"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.36/impeccable-darwin-x64", using: :nounzip
      sha256 "ca78f97f14c63cb422851ed07e5e236f3c943f2074dd25eb1eabed78c7a8bb85"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.36/impeccable-linux-arm64", using: :nounzip
      sha256 "00c93e0390e861a992df19ea46ee08d14f0ef7488b8cb6aa52f439adb437061f"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.36/impeccable-linux-x64", using: :nounzip
      sha256 "ddf12b4e6fedd14689ae53de1d3ec1f2eb8026cad4a5cf4b72b04046c983d860"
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
