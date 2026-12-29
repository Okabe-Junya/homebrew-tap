cask "sokki" do
  version "0.5.0"
  sha256 "56c738976d09c6945f5ec962195cd70fe7c0bca1bb16faa43e343b97786e5069"

  url "https://github.com/Okabe-Junya/sokki/releases/download/v#{version}/Sokki.dmg",
      verified: "github.com/Okabe-Junya/sokki/"
  name "Sokki"
  desc "Push-to-talk dictation that runs entirely on-device"
  homepage "https://sokki.junya.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Sokki.app"

  uninstall quit: "dev.junya.sokki"

  zap trash: [
    "~/.config/sokki",
    "~/Library/Logs/Sokki",
  ]
end
