cask "touchy" do
  version "1.0.1"
  sha256 "fe3292a8f314c4545b2de52554c4acf0c8c789ab5e6be03a3f27ebdbfcab97a9"

  url "https://github.com/gridness/touchy/releases/download/v#{version}/Touchy_#{version}_arm64.dmg"
  name "Touchy"
  desc "Menu bar app turning built-in MacBook trackpad edges into continuous sliders"
  homepage "https://github.com/gridness/touchy"

  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "Touchy.app"
  binary "#{appdir}/Touchy.app/Contents/MacOS/touchy-cli", target: "touchy"
  bash_completion "#{appdir}/Touchy.app/Contents/Resources/completions/touchy.bash", target: "touchy"
  zsh_completion "#{appdir}/Touchy.app/Contents/Resources/completions/_touchy"
  fish_completion "#{appdir}/Touchy.app/Contents/Resources/completions/touchy.fish"

  uninstall quit: "dev.gridness.touchy"

  zap trash: [
    "~/.config/touchy",
    "~/Library/Caches/dev.gridness.touchy",
  ]

  caveats <<~EOS
    Touchy is ad-hoc signed and not notarized. Clear quarantine before first launch:
      xattr -dr com.apple.quarantine /Applications/Touchy.app

    Grant Accessibility permission in System Settings > Privacy & Security > Accessibility
    so Touchy can freeze the cursor during edge slides.
  EOS
end
