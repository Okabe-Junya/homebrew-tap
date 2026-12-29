cask "sokki" do
  version "0.4.3"
  sha256 "2f7afcc93e42d3a23c4e94a6fad91b37727be6eec4674cf2ec8f3eb0e9e267a6"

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
