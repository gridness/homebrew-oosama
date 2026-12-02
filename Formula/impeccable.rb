class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.34"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.34/impeccable-darwin-arm64", using: :nounzip
      sha256 "da9307c7501f3678dbd8f55dcdae031f7742c730e9a3e40695af7019aa4b7284"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.34/impeccable-darwin-x64", using: :nounzip
      sha256 "d055ceb45a201c82f233c8d1ac29c74eee3d8176af2c5d21709db3ae113116e5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.34/impeccable-linux-arm64", using: :nounzip
      sha256 "e3fea33c3726a8cb962edd69dc058bece2c41f35e7036f16bffca91728cc87f9"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.34/impeccable-linux-x64", using: :nounzip
      sha256 "dddba483298f6c8f9c816983576aa0b9c6df2e6d65037871c750e724618da12f"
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
