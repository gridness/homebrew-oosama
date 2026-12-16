class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.54"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.54/impeccable-darwin-arm64", using: :nounzip
      sha256 "546776a42de5243fd94a297ef75d2f59ac2baf9bdebaa08bac3d622019a1f42c"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.54/impeccable-darwin-x64", using: :nounzip
      sha256 "2525d814a87aee7676e543efc6356366105156bcf1fe0e43faa1399e31724d95"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.54/impeccable-linux-arm64", using: :nounzip
      sha256 "faabf4ab75c75d687978cbc268679150239dde41ed834ab29da9e8ba2e97de20"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.54/impeccable-linux-x64", using: :nounzip
      sha256 "9ebaae12da200abab58063eef604c79fbf89ad1dfd31eb06c81f48bf33106bcd"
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
