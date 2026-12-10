cask "scattershot" do
  version "0.2.19"
  sha256 "34e97b46b201e296c3dc815ce5b5c646f48908bc840cd0dcc34d7a55ce1b236f"

  url "https://github.com/i/scattershot/releases/download/v#{version}/Scattershot-#{version}.zip"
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
