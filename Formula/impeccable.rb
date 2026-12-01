class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.33"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.33/impeccable-darwin-arm64", using: :nounzip
      sha256 "9cb1ab013ee26d58bdae8fad2a0c5d9b5d26e8a57b2c7ba7434cb6e35c03072e"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.33/impeccable-darwin-x64", using: :nounzip
      sha256 "b4bf2cabcf88b39150348ef767af24a9fffe0cfe745a461087fab16bfd4de868"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.33/impeccable-linux-arm64", using: :nounzip
      sha256 "f95b2f5338c3bfffc98df5096aec60efca36789c611c441a06a9f9560cd21305"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.33/impeccable-linux-x64", using: :nounzip
      sha256 "625a5f37c07c947f36c8283c4fc855719315e46130f369fb681719cb99f0a533"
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
