class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.52"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.52/impeccable-darwin-arm64", using: :nounzip
      sha256 "de29b547bf3a26c642af5e11315be9dd4f2f5ed17cd24e960bf3216d3b817c72"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.52/impeccable-darwin-x64", using: :nounzip
      sha256 "486ac75a9d8e0a1543751bdab92cd8e8cfac004c468f79e1ed15938155623941"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.52/impeccable-linux-arm64", using: :nounzip
      sha256 "aadaa915366c28ba859b4b8ff6ec4682674187920ced8213447aedf6d5f877d7"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.52/impeccable-linux-x64", using: :nounzip
      sha256 "cd11e5003ae2a1e67ede27d76742218b441d7b9ec112e8b9723d75c954e3195a"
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
