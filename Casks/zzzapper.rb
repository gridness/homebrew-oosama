cask "zzzapper" do
  version "0.1.0"
  sha256 "c9205fe2f585c1d97357f7320a622147c78b328d928e21dcbe2e412e7203948b"

  url "https://github.com/gridness/zzzapper/releases/download/v#{version}/ZZZapper-#{version}-macos-arm64.zip"
  name "ZZZapper"
  desc "Passive macOS PlayCover watcher (menu-bar app and CLI) for ZZZapper"
  homepage "https://github.com/gridness/zzzapper"

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "ZZZapper.app"
  binary "#{appdir}/ZZZapper.app/Contents/MacOS/zzzapper-watch"

  zap trash: [
    "~/Library/Preferences/com.gridness.zzzapper.menubar.plist",
  ]

  caveats <<~EOS
    ZZZapper is ad-hoc signed and not notarized. macOS may require approval in
    System Settings > Privacy & Security before the first launch, and Screen
    Recording permission under Privacy & Security > Screen & System Audio
    Recording for ZZZapper.app (or your terminal when using zzzapper-watch).

    Launch the menu-bar app from Applications ("ZZZapper.app") or run:
      zzzapper-watch watch --endpoint https://zzzapper.<your-tailnet>.ts.net
  EOS
end
