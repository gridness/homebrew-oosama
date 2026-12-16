# frozen_string_literal: true

# SPDX-License-Identifier: MPL-2.0

cask "allpaper" do
  version "1.2.1"
  sha256 "72d903333d65cba1cf2fe6c1eb1c335cc6c2bef09fe93adea982d4f0b344f8d1"

  url "https://github.com/gridness/allpaper/releases/download/v#{version}/Allpaper_#{version}_arm64.dmg"
  name "Allpaper"
  desc "Animated GIF and video wallpaper"
  homepage "https://github.com/gridness/allpaper"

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
