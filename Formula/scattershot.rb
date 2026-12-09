class Scattershot < Formula
  desc "Screenshot annotator that turns UI touch-ups into instructions for coding agents"
  homepage "https://github.com/i/scattershot"
  # The repository is private, so the release asset is fetched through the
  # GitHub API with the installing user's token.
  url "https://api.github.com/repos/i/scattershot/releases/assets/855964111",
      headers: [
        "Accept: application/octet-stream",
        "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", "")}",
      ]
  version "0.2.0"
  sha256 "829c13ea7ab33234bf7f31ac45bdf6bdac61d14d1c9de4669c69f04b846ba7f0"

  head do
    url "ssh://git@github.com/i/scattershot.git", branch: "main", using: :git
    depends_on "rust" => :build
  end

  depends_on :macos

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args(path: "crates/app")
    else
      bin.install "scattershot"
    end

    (buildpath/"config.toml").write Utils.safe_popen_read(bin/"scattershot", "config", "--template")
    (etc/"scattershot").install "config.toml"
  end

  def caveats
    <<~EOS
      Your settings are in #{etc}/scattershot/config.toml. Run "scattershot config" to edit them.
    EOS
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
