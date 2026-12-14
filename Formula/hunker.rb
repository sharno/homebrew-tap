class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.9.0/hunker-v0.9.0-aarch64-apple-darwin.tar.gz"
      sha256 "ab596d3721aab0a9c89f42e96d146b8fc20fcfb97807532067d41693e6084c24"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.9.0/hunker-v0.9.0-x86_64-apple-darwin.tar.gz"
      sha256 "d47b67af3ac55009dea3f6917469aa3b9b50e2ecfe50123dcc3d22bd687e7615"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.9.0/hunker-v0.9.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0d2090c21c7d878a43fb0dee6f852536716c8683895a87ae91e359b385006c07"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.9.0/hunker-v0.9.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "6df21eef5242804fafc386d3a5c7f7cfa5a754a5f0e2addb753253f051487009"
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
