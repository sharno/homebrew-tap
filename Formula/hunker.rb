class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.10.0/hunker-v0.10.0-aarch64-apple-darwin.tar.gz"
      sha256 "7739233ae808c71ca1f8b280195cfba81f254c46153b7a52058eee419812fce2"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.10.0/hunker-v0.10.0-x86_64-apple-darwin.tar.gz"
      sha256 "6f4f5cc807a94580c87b3139a4da3f7e01c6dbad07cc4f366b96e2f65fbe3c3f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.10.0/hunker-v0.10.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b6ea84a638c2988f4652ea0c9be8b2dd538ed8518d7a36929fb48f3fc14ecad2"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.10.0/hunker-v0.10.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e862e3b8a36d2249bcdfc3c5a78bf0080ce85f3f59858271e2da759f9915c2cf"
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
