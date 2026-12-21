cask "touchy" do
  version "1.1.0"
  sha256 "230c5ec2f75203e22ca4ca9eea203b164436eff4b363b067da4dadb2eeac61b1"

  url "https://github.com/gridness/touchy/releases/download/v#{version}/Touchy_#{version}_arm64.dmg"
  name "Touchy"
  desc "Menu bar app turning built-in MacBook trackpad edges into continuous sliders"
  homepage "https://github.com/gridness/touchy"

  livecheck do
    url "https://github.com/gridness/touchy/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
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
