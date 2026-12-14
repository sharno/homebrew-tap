class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.4.0/hunker-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "e7cc429d4252e74d1ffccf1d999d1d1329ba76526fd98d1cd36b8e21e12d8ce6"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.4.0/hunker-v0.4.0-x86_64-apple-darwin.tar.gz"
      sha256 "55afd0de89ea55bfd4fff70fdc8d8cb1e6a74d364e17942ae7b46971caee7820"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.4.0/hunker-v0.4.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "40c13a88154b4dad7f7901854ec057f42c339a4089c5ac1cfb180edeb7bd9c85"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.4.0/hunker-v0.4.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "289866ccfdf17cf56bf9a6c8a638bf8d28a8c072b49fd72f71dd85f5a9932e1f"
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
