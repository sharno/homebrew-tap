class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.12.0/hunker-v0.12.0-aarch64-apple-darwin.tar.gz"
      sha256 "3dfbb8128479c312d5c8bcb2aa8a357976bebd6175fe9d3f2d36f576005e261a"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.12.0/hunker-v0.12.0-x86_64-apple-darwin.tar.gz"
      sha256 "adab1dac70daff4170e3306a9da368c87e3506b41193ef63d1ce4d8189e38697"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.12.0/hunker-v0.12.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "540373561b686e76c7a0b2dbce7a284879b74ea02a816ec57f517647ab2c8756"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.12.0/hunker-v0.12.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c82e9eeeeaf6d0efea24ec8f51f56b14007003a1551e54516a45f2724af57e1e"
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
