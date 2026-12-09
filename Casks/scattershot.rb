cask "scattershot" do
  version "0.2.10"
  sha256 "f3070eed00a02241a6293335a37ebe03ffa531cea0693c0c184c0e722a86feda"

  # The repository is private, so the release asset is fetched through the
  # GitHub API with the installing user's token.
  url "https://api.github.com/repos/i/scattershot/releases/assets/856912395",
      header: [
        "Accept: application/octet-stream",
        "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", "")}",
      ]
  name "Scattershot"
  desc "Screenshot annotator that turns UI touch-ups into instructions for coding agents"
  homepage "https://github.com/i/scattershot"

  depends_on macos: :sonoma

  app "Scattershot.app"
  binary "#{appdir}/Scattershot.app/Contents/MacOS/scattershot"

  # Homebrew quarantines what it downloads, and Gatekeeper moves a quarantined
  # app that has no Apple Developer ID signature to the Trash.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Scattershot.app"]
  end

  # Quitting lets the daemon give back any macOS screenshot shortcuts it took
  # over; on upgrade, Homebrew opens the new version again afterwards.
  uninstall quit: "sh.scattershot"

  zap trash: [
    "~/Library/Application Support/Scattershot",
    "~/Library/Logs/Scattershot.log",
  ]

  caveats <<~EOS
    Run "open -a Scattershot" once to start it. It runs in the background and
    starts at every login. Press Cmd+Shift+2 to capture, and run
    "scattershot config" to change the shortcut and other settings.
  EOS
end
