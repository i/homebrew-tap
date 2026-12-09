class Scattershot < Formula
  desc "Screenshot annotator that turns UI touch-ups into instructions for coding agents"
  homepage "https://github.com/i/scattershot"
  # The repository is private, so the source is cloned over SSH with the
  # installing user's GitHub key, and there are no tagged releases yet.
  head "ssh://git@github.com/i/scattershot.git", branch: "main", using: :git

  depends_on "rust" => :build
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/app")
  end

  service do
    run [opt_bin/"scattershot", "daemon"]
    keep_alive true
    log_path var/"log/scattershot.log"
    error_log_path var/"log/scattershot.log"
  end

  test do
    assert_match "daemon", shell_output("#{bin}/scattershot --help")
  end
end
