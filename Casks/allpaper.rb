# frozen_string_literal: true

# SPDX-License-Identifier: MPL-2.0

cask "allpaper" do
  version "1.4.0"
  sha256 "8dc17fad2c3017d137dfbbc32d36ed211a86ebd962f5a53aba3c0a3e5b34addd"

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
