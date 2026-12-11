class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.43"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.43/impeccable-darwin-arm64", using: :nounzip
      sha256 "220aac5ae67e7db1772fa6e34fd3b2620dfc39305a94b38d33663b833d355578"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.43/impeccable-darwin-x64", using: :nounzip
      sha256 "3922dd02f94bc770f43c1585499cbd58ed9538d22bd7e8a311e4665ef107f902"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.43/impeccable-linux-arm64", using: :nounzip
      sha256 "1622560148383473bfd1967d37f9fe5d8430542b5ce92cb9ba763c54172a4300"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.43/impeccable-linux-x64", using: :nounzip
      sha256 "4457e77e748f9a660f84f7c4b30916559974fbc3d8cb5c644b73b32ac2f3a06d"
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
