class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.9.1/hunker-v0.9.1-aarch64-apple-darwin.tar.gz"
      sha256 "60ce23646b02c30f69586bf70bf48227424a09015d321c45889c903e4785e344"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.9.1/hunker-v0.9.1-x86_64-apple-darwin.tar.gz"
      sha256 "11a53674a93249c9cd0c39e919fc6198a10626458f8c0ca56f7fc27045058cd6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.9.1/hunker-v0.9.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4868178f3023c850450c59f4198f4920b55ab8fb323a3fd5cf6d7c0a60407130"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.9.1/hunker-v0.9.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b3685a3dfc549e222ad0402ee7128ebd2802b6819bd6ebb886e72f93d5cd3e68"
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
