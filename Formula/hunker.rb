class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.12.1/hunker-v0.12.1-aarch64-apple-darwin.tar.gz"
      sha256 "4a70d52a0622f05935209c3cd3c1887f68cd4cb9b5a8ace12f0ca736d9f2df10"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.12.1/hunker-v0.12.1-x86_64-apple-darwin.tar.gz"
      sha256 "3ec19cdaedd4eea853855c002614d4958311de369118ba553bb0ec638140fcf7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.12.1/hunker-v0.12.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "df6ffdb7d2a9f0dbb4b16e0125e95d40bc9f7bb9c4915b1d4eba90d7aed70b4e"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.12.1/hunker-v0.12.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "810114ba4e662cb374f49639cfe74561047cd01ffed147873bbd61acd83779b4"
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
