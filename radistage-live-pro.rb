cask "radistage-live-pro" do
  version "1.1.0"
  sha256 "1c8e12af2837141e49f01c1690a509fe70218bb2e9e6a0bd8db51640fa256b1d"

  url "https://radistage.live/download/macos?lang=en&ref=homebrew"
  name "RadiStage Live Pro"
  desc "4-camera visual radio, podcast and dual YouTube + Facebook simulcast studio"
  homepage "https://radistage.live/en/"

  depends_on arch: :arm64

  livecheck do
    url "https://radistage.live/update.json"
    regex(/"desktop_version"\s*:\s*"(\d+(?:\.\d+)+)"/i)
  end

  app "RadiStage Live.app"

  zap trash: [
    "~/Library/Application Support/RadiStageLive",
    "~/Library/Preferences/live.radistage.studio.plist",
    "~/Library/Caches/live.radistage.studio",
  ]
end
