class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.46"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.46/impeccable-darwin-arm64", using: :nounzip
      sha256 "9200e60780d2681038ce6471c4cf3b1d9dfb5ffc692eec029a766136c4613608"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.46/impeccable-darwin-x64", using: :nounzip
      sha256 "26270e85bf908712f1509031bd320871d18bb10c5341ef842239ccd78cf54a14"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.46/impeccable-linux-arm64", using: :nounzip
      sha256 "523790946086663ba5e7b58f1a19040b50981c1228cb3484bc05e140457b4a4e"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.46/impeccable-linux-x64", using: :nounzip
      sha256 "a00d3aeb0bee19a4264246756f0bb9d7f2cc0ee60c9f9e9b78b3eb7c47be50e4"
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
