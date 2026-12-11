class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.2.3/hunker-v0.2.3-aarch64-apple-darwin.tar.gz"
      sha256 "1b308f5d2cd679b033d05637fcb432ecc56abab45459dbbe27276dcb0b485421"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.2.3/hunker-v0.2.3-x86_64-apple-darwin.tar.gz"
      sha256 "e74e2c25cb36d990089ce052a09ce527470b4c4f4d910cb52e475cdea9df590b"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.2.3/hunker-v0.2.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "0e2c58e5cd4416df653e52d9b99054940d0c028906ee08d28352a6f03ecc8b9d"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.2.3/hunker-v0.2.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "5fc10138ac73438054718887975e4af7ce76bb4cadd5f0c14256c87ea91d32d4"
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
