class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.13.0/hunker-v0.13.0-aarch64-apple-darwin.tar.gz"
      sha256 "7362b60e7a0379798ec3f1a4ef0f3854100c2ebdfa3152987f70586a4d1cb873"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.13.0/hunker-v0.13.0-x86_64-apple-darwin.tar.gz"
      sha256 "ada148ccf028da7201e695ff877ab4e7aafc029f3bb1290e7a816bb85ba5eca7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.13.0/hunker-v0.13.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "5afe3858868d8a4b624b0d4f77ec300fa3917d33fe9a51e574f77ff0a0b91bf1"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.13.0/hunker-v0.13.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "83648fd97935b18a7d06bce6535a9e13e6fe523a60a0fad8b3718bf7274f17a5"
    end
  end

  def install
    bin.install "hunker"
    pkgshare.install "extension"
  end

  # Chrome remembers an unpacked extension by its resolved path, so keep a copy
  # outside the versioned Cellar that upgrades refresh in place.
  post_install_steps do
    remove "hunker/extension", base: :var, recursive: true
    copy "extension", "hunker/extension", source_base: :pkgshare, target_base: :var, recursive: true
  end

  def caveats
    <<~EOS
      Run `hunker` or `brew services start hunker`, then open
      http://127.0.0.1:5173. Private repositories use GITHUB_TOKEN or `gh auth`.

      To open GitHub links in Hunker, load its Chrome extension: turn on
      Developer mode in chrome://extensions, choose Load unpacked, and pick
        #{var}/hunker/extension
    EOS
  end

  service do
    run opt_bin/"hunker"
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/hunker.log"
    error_log_path var/"log/hunker.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hunker --version")
    assert_path_exists pkgshare/"extension/manifest.json"

    port = free_port
    pid = spawn({ "HUNKER_PORT" => port.to_s, "HUNKER_CONFIG_FILE" => (testpath/"settings.json").to_s },
                bin/"hunker")
    begin
      sleep 2
      assert_match "<title>Hunker", shell_output("curl -s http://127.0.0.1:#{port}/")
      assert_match '"application":"hunker"', shell_output("curl -s http://127.0.0.1:#{port}/api/about")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
