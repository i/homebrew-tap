class Scattershot < Formula
  desc "Screenshot annotator that turns UI touch-ups into instructions for coding agents"
  homepage "https://github.com/i/scattershot"
  # The repository is private, so the release asset is fetched through the
  # GitHub API with the installing user's token.
  url "https://api.github.com/repos/i/scattershot/releases/assets/856063695",
      headers: [
        "Accept: application/octet-stream",
        "Authorization: Bearer #{ENV.fetch("HOMEBREW_GITHUB_API_TOKEN", "")}",
      ]
  version "0.2.3"
  sha256 "f1e75c6d2eb8f8b8218ccc298f414aa38fc9d698372d5340f92da1beac85c0d3"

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
