class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.2.2/hunker-v0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "212a6f8373f2ad466589030a327f9aaf97c906691e2388a7587a03e80bee1d24"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.2.2/hunker-v0.2.2-x86_64-apple-darwin.tar.gz"
      sha256 "50491d2f99214e3b60190b5ada9a71776b13428fcc228f630ea2e82a6540b022"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.2.2/hunker-v0.2.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "6ae5400af9c078f14ae2a0bbdbd0507085c53869e0537d9302d1095f32f2ef99"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.2.2/hunker-v0.2.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "418f8e1ffb8836114637829f9d0cf23774611fa14abe6e2e55d650fb4ee8f8cf"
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
