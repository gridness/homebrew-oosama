# frozen_string_literal: true

# SPDX-License-Identifier: LicenseRef-KPLNC-1.0

cask "allpaper" do
  version "1.5.0"
  sha256 "cf1cc6a1cb1f272549f985abc7139a279b1183252b24a0b13a56960eb5c1ca5e"

  url "https://github.com/gridness/allpaper/releases/download/v#{version}/Allpaper_#{version}_arm64.dmg"
  name "Allpaper"
  desc "Animated GIF and video wallpaper"
  homepage "https://github.com/gridness/allpaper"

  livecheck do
    url "https://github.com/gridness/allpaper/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Allpaper.app"
  binary "#{appdir}/Allpaper.app/Contents/MacOS/allpaper"
  bash_completion "#{appdir}/Allpaper.app/Contents/Resources/completions/allpaper.bash", target: "allpaper"
  zsh_completion "#{appdir}/Allpaper.app/Contents/Resources/completions/_allpaper"
  fish_completion "#{appdir}/Allpaper.app/Contents/Resources/completions/allpaper.fish"

  uninstall quit: "com.gridness.allpaper"

  zap trash: [
    "~/Library/Application Support/com.gridness.allpaper",
    "~/Library/Preferences/com.gridness.allpaper.plist",
  ]

  caveats <<~EOS
    Allpaper is ad-hoc signed and not notarized. Clear quarantine before first launch:
      xattr -dr com.apple.quarantine /Applications/Allpaper.app

    Open Allpaper from Applications or run:
      allpaper start
  EOS
end
