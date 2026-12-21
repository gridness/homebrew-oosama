# frozen_string_literal: true

# SPDX-License-Identifier: LicenseRef-KPLNC-1.0

cask "upsclr" do
  version "1.2.0"
  sha256 "a29736d637bb1b5fde3bd04901285f1b9829729e7123be9bc31ec1d758e5875d"

  url "https://github.com/gridness/upsclr/releases/download/v#{version}/Upsclr_#{version}_arm64.dmg"
  name "Upsclr"
  desc "Offline Apple Silicon Core ML image upscaler"
  homepage "https://github.com/gridness/upsclr"

  livecheck do
    url "https://github.com/gridness/upsclr/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: ">= :sequoia"

  app "Upsclr.app"
  binary "#{appdir}/Upsclr.app/Contents/MacOS/upsclr"
  bash_completion "#{appdir}/Upsclr.app/Contents/Resources/completions/upsclr.bash", target: "upsclr"
  zsh_completion "#{appdir}/Upsclr.app/Contents/Resources/completions/_upsclr"
  fish_completion "#{appdir}/Upsclr.app/Contents/Resources/completions/upsclr.fish"

  uninstall quit: "com.gridness.upsclr"

  zap trash: [
    "~/.config/upsclr",
    "~/Library/Application Support/Upsclr",
    "~/Library/Caches/com.gridness.upsclr",
    "~/Library/Preferences/com.gridness.upsclr.plist",
  ]

  caveats <<~EOS
    Upsclr is ad-hoc signed and not notarized. Clear quarantine before first launch:
      xattr -dr com.apple.quarantine /Applications/Upsclr.app

    Install the agent skill with:
      upsclr skill install
  EOS
end
