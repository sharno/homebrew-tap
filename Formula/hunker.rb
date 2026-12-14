class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.8.0/hunker-v0.8.0-aarch64-apple-darwin.tar.gz"
      sha256 "219570ff8201cfca758f0161faf7793eafd5e2acb6b0fb57085c9d354a8accb5"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.8.0/hunker-v0.8.0-x86_64-apple-darwin.tar.gz"
      sha256 "70d736ade08264aa7830671d0a776a517746ec7d20767b596339fc85023211eb"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.8.0/hunker-v0.8.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "8ef7f5e4ffd65b21eb1a4d1d4d4c86e5cecb447977b90f6aaccbbf903f7f7483"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.8.0/hunker-v0.8.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "06a5d6e36cd319f8f2969df7b8a8f33d91d58712f8d07d863fd63c3009a0d466"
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
