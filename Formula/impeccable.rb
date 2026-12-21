class Impeccable < Formula
  desc "Command-line engine for the Impeccable design skill"
  homepage "https://impeccable.style/"
  version "0.1.55"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.55/impeccable-darwin-arm64", using: :nounzip
      sha256 "2c3042a8ec4323a961a10d389292af8ef33b1daf6fea481385dc557965944d1e"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.55/impeccable-darwin-x64", using: :nounzip
      sha256 "ab1ac8b8ab936e70e437d9a2481fdce9aac84859c6172e141fa64fd9072a61af"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.55/impeccable-linux-arm64", using: :nounzip
      sha256 "0f10c0d601c03a673aef0659578a238e6464abbcb89ae6893d8212e4b5e961b7"
    end
    on_intel do
      url "https://github.com/pbakaus/impeccable/releases/download/engine-v0.1.55/impeccable-linux-x64", using: :nounzip
      sha256 "54f0abcb38e1c05e61af8374ecec9bb9e44138f7f7defa1b63d9ebec0669c295"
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
