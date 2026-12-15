class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.11.0/hunker-v0.11.0-aarch64-apple-darwin.tar.gz"
      sha256 "fa18fc2dc79d6e168fad801a92ad3ad395ebf7976bd7eeef38a17c01f1d1442e"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.11.0/hunker-v0.11.0-x86_64-apple-darwin.tar.gz"
      sha256 "d4aee71e2cf2b8ed33b6d4ea1f64ef1190d6d342bb87ff7da8bbfb1aa552f5f0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.11.0/hunker-v0.11.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "457d438979aeb58e03e3f1f06eb8dec85e649569451900be047563b61d02c50d"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.11.0/hunker-v0.11.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d372962c646a1f58423a1ec1da3810517965cd945a0ecbd47522f5c541d1f3f6"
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
