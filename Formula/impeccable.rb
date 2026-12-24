class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.56"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.56/impeccable-darwin-arm64", using: :nounzip
      sha256 "585e7a28d3d093aa4ae1c65018a828028821f06c608ca5f3bcaf63968d5adc97"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.56/impeccable-darwin-x64", using: :nounzip
      sha256 "81b58b22b9f2e056e2661af521f66fd6fdcfd424c6becee425508545e5c5f5e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.56/impeccable-linux-arm64", using: :nounzip
      sha256 "27acbcafb472b954e551dcfb718fa64f253c1d3c8c462c93f797eec962ac4671"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.56/impeccable-linux-x64", using: :nounzip
      sha256 "b0e021ff30bc3d5d7547c1306a09a7ca20dd8fe4bab3c73b38943167cf98f839"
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
