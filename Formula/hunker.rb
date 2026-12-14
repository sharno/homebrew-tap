class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.7.0/hunker-v0.7.0-aarch64-apple-darwin.tar.gz"
      sha256 "d69bc556e6e49d9f9edf52e47e6c026589a3fa21547f91bb3b724182e05f06da"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.7.0/hunker-v0.7.0-x86_64-apple-darwin.tar.gz"
      sha256 "e4915a771fee4d7f201c3ca510f8b2ff09273ce4f4019fdde80db0559866ed9a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.7.0/hunker-v0.7.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "29b8b8312def21b3df2c0546ec5984793d66c4d7803980a113f9e75504ec701f"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.7.0/hunker-v0.7.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ce31928900cb6811cf267259f93f6e5ca1d49064a209db8b86ca5b5950062ab5"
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
