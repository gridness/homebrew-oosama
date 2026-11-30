# SPDX-License-Identifier: MPL-2.0

class Allpaper < Formula
  desc "Animated GIF and video wallpaper for macOS"
  homepage "https://github.com/gridness/allpaper"
  url "https://github.com/gridness/allpaper/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "ad42cf7ff4e2e4c7853881f9cdac62d2843e1ac85e2b17a0b2dd31b71b3f3ad5"
  license "MPL-2.0"

  depends_on arch: :arm64
  depends_on macos: :ventura

  def install
    system "/usr/bin/python3", "scripts/build_app.py", "--output", "dist"
    libexec.install "dist/Allpaper.app"
    bin.install_symlink libexec/"Allpaper.app/Contents/MacOS/allpaper"
    generate_completions_from_executable(bin/"allpaper", "completions")
  end

  def caveats
    "Run allpaper start to open the menu bar app."
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/allpaper --version").strip
    help = shell_output("#{bin}/allpaper --help")
    assert_match "set <file>", help
    assert_match "lock-screen on|off|status", help
    assert_match "completions <bash|zsh|fish>", help
    assert_equal (bash_completion/"allpaper").read, shell_output("#{bin}/allpaper completions bash")
    assert_equal (zsh_completion/"_allpaper").read, shell_output("#{bin}/allpaper completions zsh")
    assert_equal (fish_completion/"allpaper.fish").read, shell_output("#{bin}/allpaper completions fish")
  end
end
