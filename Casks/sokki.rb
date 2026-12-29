cask "sokki" do
  version "0.4.1"
  sha256 "f8e03780c4a84be3ead965a026d361ec4564e3e7033e8b2c0de00222fd07396a"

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
