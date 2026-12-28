class Hunker < Formula
  desc "Local GitHub pull-request and Git diff reviewer"
  homepage "https://github.com/sharno/hunker"

  on_macos do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.16.3/hunker-v0.16.3-aarch64-apple-darwin.tar.gz"
      sha256 "dd19b1fd412894b0dc4a793ec843af97a0bf72cf44c8f78440617324ff547347"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.16.3/hunker-v0.16.3-x86_64-apple-darwin.tar.gz"
      sha256 "109c32a94e9b458ccf1b2751027307d1ba0302e70633f761830d18402bbc3de7"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/hunker/releases/download/v0.16.3/hunker-v0.16.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "90bf48a08d735be706275888ecd87657e5f2fb2235adc221ce9817bd681ef456"
    end
    on_intel do
      url "https://github.com/sharno/hunker/releases/download/v0.16.3/hunker-v0.16.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ccbc34718e86559bbefbb192d6a88004d73053560276f3db8c22b03293e5c24e"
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
