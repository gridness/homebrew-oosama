class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.53"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.53/impeccable-darwin-arm64", using: :nounzip
      sha256 "a42347ab0979e492b1c825aa8f5f80731858958492f8d898a45e98bd30d874c3"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.53/impeccable-darwin-x64", using: :nounzip
      sha256 "db5936985b965fdf4e9cc5c0a551534dc7ab6ae55cf8d8850452caf58c099b55"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.53/impeccable-linux-arm64", using: :nounzip
      sha256 "6d861d2ed495e32a65c3f27fbf4c1ebf30dee05f09ec2fe752ab687458d36f49"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.53/impeccable-linux-x64", using: :nounzip
      sha256 "16c6e901b2cfe72ba2fdddd422dea8395e523cd3738710e4016752c7152b2240"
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
