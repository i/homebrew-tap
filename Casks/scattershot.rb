cask "scattershot" do
  version "0.2.23"
  sha256 "6df88d2337d4a2860bccb9164dd074ae12b77ccc8732f69a4e1a21b3a61f82d8"

  url "https://github.com/i/scattershot/releases/download/v#{version}/Scattershot-#{version}.zip"
  name "Scattershot"
  desc "Screenshot editor for moving, retyping and marking up what is in the picture"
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
