class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.11.1/hunker-v0.11.1-aarch64-apple-darwin.tar.gz"
      sha256 "dd68ca0dbc5dfa42b30542b4138bd7fadc67ceeca97c642ea5020acdc8994ab1"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.11.1/hunker-v0.11.1-x86_64-apple-darwin.tar.gz"
      sha256 "869574e0d6e0b113c289366565fafa0d23abcbc257e77957ae46afb7bf50bc2f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.11.1/hunker-v0.11.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "28dccf95746ffb4ad63074d0e4ad1b80af4545726589b89cf5eac81735617885"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.11.1/hunker-v0.11.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "58d559a14e945769c8c0bc2b67959eb733fcf907ab53e7ce23817756ebd1e7b3"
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
