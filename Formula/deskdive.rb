class Deskdive < Formula
  desc "Native Rust desktop control agent and MCP server for AI agents"
  homepage "https://deskdive.dev/"
  version "0.5.1"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    on_arm do
      url "https://github.com/lymvista/DeskDive/releases/download/v0.5.1/deskdive-aarch64-apple-darwin.tar.gz"
      sha256 "14c097b4ce11b08617ab1430d64b4703d9dadfca1845f432a3014b205be7b0cc"
    end
    on_intel do
      url "https://github.com/lymvista/DeskDive/releases/download/v0.5.1/deskdive-x86_64-apple-darwin.tar.gz"
      sha256 "177f0c1006ea649b2bd00abaa942881dd7fc7d71325aaea3815232be769f1a02"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/lymvista/DeskDive/releases/download/v0.5.1/deskdive-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "f1828d356c3f87d9d89a3c398663799f824beb613125939e119a7468d7693202"
    end
    on_intel do
      url "https://github.com/lymvista/DeskDive/releases/download/v0.5.1/deskdive-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "af0a0d12e06981c0203c8e3239f637087fb2f29eeaa6f9cdd02bd93d513e5a6c"
    end
  end

  def install
    bin.install "deskdive"
    doc.install "THIRD_PARTY_LICENSES" if (buildpath/"THIRD_PARTY_LICENSES").directory?
  end

  def caveats
    <<~EOS
      On macOS, grant Screen Recording and Accessibility permissions in:
        System Settings > Privacy & Security

      If macOS Gatekeeper blocks the unsigned binary, clear quarantine:
        xattr -d com.apple.quarantine "#{opt_bin}/deskdive"

      On KDE Plasma Wayland, authorize ScreenShot2 once:
        deskdive register

      Check readiness and connect to a coding agent:
        deskdive self-check
        deskdive doctor --json
        deskdive connect <claude-code|codex|opencode|cursor|antigravity|github-copilot>
    EOS
  end

  test do
    assert_equal "deskdive #{version}", shell_output("#{bin}/deskdive --version").strip
    assert_match '"deskdive"', shell_output("#{bin}/deskdive mcp --print-config --headless")
  end
end
