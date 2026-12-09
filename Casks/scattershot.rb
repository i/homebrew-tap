cask "scattershot" do
  version "0.2.4"
  sha256 "a37fcf5bcb0ab05331268a2c2ebcb60ca5e374fa5010b6f235369914ed8533f9"

  # The repository is private, so the release asset is fetched through the
  # GitHub API with the installing user's token.
  url "https://api.github.com/repos/i/scattershot/releases/assets/856122891",
      header: [
        "Accept: application/octet-stream",
        "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", "")}",
      ]
  name "Scattershot"
  desc "Screenshot annotator that turns UI touch-ups into instructions for coding agents"
  homepage "https://github.com/i/scattershot"

  depends_on macos: ">= :sonoma"

  app "Scattershot.app"
  binary "#{appdir}/Scattershot.app/Contents/MacOS/scattershot"

  # Opening the app starts the background daemon, which also adds it as a
  # login item and writes the default config file.
  postflight do
    system_command "/usr/bin/open", args: ["#{appdir}/Scattershot.app"]
  end

  # SIGTERM lets the daemon give back any macOS screenshot shortcuts it took over.
  uninstall signal: [["TERM", "sh.scattershot"]]

  zap trash: [
    "~/Library/Application Support/Scattershot",
    "~/Library/Logs/Scattershot.log",
  ]

  caveats <<~EOS
    Scattershot runs in the background and starts at login. Press Cmd+Shift+2 to capture.
    Run "scattershot config" to change the shortcut and other settings.
  EOS
end
