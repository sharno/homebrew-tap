class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.14.0/hunker-v0.14.0-aarch64-apple-darwin.tar.gz"
      sha256 "ef0a1388885efa1903f8d184a752b38ff3c1fddfaf1529b9ef4f4a114eadb284"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.14.0/hunker-v0.14.0-x86_64-apple-darwin.tar.gz"
      sha256 "ffb700522760e31c10efe21f40f22ed9c95255f702a50e3ef6dc01322886fded"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.14.0/hunker-v0.14.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "df8598f5ef5c6750e4185e87e9fc2fc1e108c1c799e17505afb4c9d809a682be"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.14.0/hunker-v0.14.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "67ad211e393573c5d2aa4e66350ef0d46fe3288273e4c708a32feefbc0839f6d"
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
