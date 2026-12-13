class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.48"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.48/impeccable-darwin-arm64", using: :nounzip
      sha256 "77e6269b93c3698205b6ea11c9055bbe675cb3a1a1f124beed3843b54372e334"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.48/impeccable-darwin-x64", using: :nounzip
      sha256 "d25f5f7209c234c158734da4d2164e7e68466e1d5df67dfc01caa086c4f78320"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.48/impeccable-linux-arm64", using: :nounzip
      sha256 "f3bc2a9ab5acfd4bced3d10c1ac7fc647f013a775759ba0e544a4655acbadc21"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.48/impeccable-linux-x64", using: :nounzip
      sha256 "16aca9175a6c0e86f65797ebd5b8796c42c83b951bb42d5a5a70651cba339782"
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
