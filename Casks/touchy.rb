cask "touchy" do
  version "0.2.0"
  sha256 "2b7555728832b1b18a0d4dd74ab7304667516a5a90e0ce6044ad8b23ecc4def1"

  url "https://github.com/gridness/touchy/releases/download/v#{version}/Touchy_#{version}_arm64.dmg"
  name "Touchy"
  desc "Menu bar app turning built-in MacBook trackpad edges into continuous sliders"
  homepage "https://github.com/gridness/touchy"

  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "Touchy.app"
  binary "#{appdir}/Touchy.app/Contents/MacOS/touchy-cli", target: "touchy"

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
