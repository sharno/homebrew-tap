class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.16.1/hunker-v0.16.1-aarch64-apple-darwin.tar.gz"
      sha256 "bc9bb53df90610714adf260e6be2288bf2383eb2f7c1557eda69eead5444f3a9"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.16.1/hunker-v0.16.1-x86_64-apple-darwin.tar.gz"
      sha256 "e74a5f2b2b8cfdac9a043320a72bccf110bbdd50bba1933a2f6161e29d06d59a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.16.1/hunker-v0.16.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0bf73e6c8891b0c87030f623d11f018022e6c78c6225b50b51199b66d6a250ea"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.16.1/hunker-v0.16.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "40d8099b11bddef4991571a0c9bf132a47cad96baa162b326ca0ffb5eb20505f"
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
