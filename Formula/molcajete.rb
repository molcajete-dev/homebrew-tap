class Molcajete < Formula
  desc "Clientless remote desktop gateway (RDP, VNC, SSH) in Rust"
  homepage "https://github.com/molcajete-dev/molcajete"
  version "0.2.4"
  license "Apache-2.0"

  depends_on "ffmpeg"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.4/molcajete-v0.2.4-aarch64-apple-darwin.tar.gz"
      sha256 "ef52466ad8d2e9cc0797fb743b5d8b628311c18b953ae8268992bbefa61d9523"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.4/molcajete-v0.2.4-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "dcf2c0309bf0d8a93752c14fa89e217290bce06d5b9b6f80fd6a58c5b779181e"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.4/molcajete-v0.2.4-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "60ea3e7f6759fc61dacf27d463bdc7cddaa101c86d145ee69d9be86faedc923a"
    end
  end

  def install
    bin.install "molcajete-gateway"
    bin.install "molcajeted"
    pkgshare.install "gateway.example.toml"
    pkgshare.install "molcajeted.example.toml"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"lib/molcajete").mkpath
    (var/"log").mkpath

    molcajeted_conf = etc/"molcajete/molcajeted.toml"
    unless molcajeted_conf.exist?
      video_order = OS.mac? ? '["h265", "h264", "av1"]' : '["av1", "h265", "h264"]'
      molcajeted_conf.write <<~TOML
        # User-owned configuration for molcajeted (preserved across upgrades).
        # Full reference: #{pkgshare}/molcajeted.example.toml
        bind_host = "127.0.0.1"
        bind_port = 4822
        video = #{video_order}
      TOML
    end

    gateway_conf = etc/"molcajete/gateway.toml"
    unless gateway_conf.exist?
      gateway_conf.write <<~TOML
        # User-owned configuration for molcajete-gateway (preserved across upgrades).
        # Full reference: #{pkgshare}/gateway.example.toml
        [server]
        listen = "127.0.0.1:8080"
        data_dir = "#{var}/lib/molcajete"

        [guacd]
        host = "127.0.0.1"
        port = 4822
      TOML
    end
  end

  service do
    run [opt_bin/"molcajeted", "--config", etc/"molcajete/molcajeted.toml"]
    environment_variables PATH: "#{Formula["ffmpeg"].opt_bin}:#{std_service_path_env}"
    keep_alive true
    log_path var/"log/molcajeted.log"
    error_log_path var/"log/molcajeted.log"
  end

  def caveats
    <<~EOS
      Configuration lives in (preserved across upgrades):
        #{etc}/molcajete/molcajeted.toml
        #{etc}/molcajete/gateway.toml

      To start molcajeted as a background service (enabling VideoToolbox on macOS):
        brew services start molcajete

      To run molcajete-gateway as a background service:
        brew install molcajete-dev/tap/molcajete-gateway
        brew services start molcajete-gateway

      Or run the gateway in the foreground (serves http://127.0.0.1:8080):
        molcajete-gateway --config #{etc}/molcajete/gateway.toml
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-gateway --version")
    assert_match version.to_s, shell_output("#{bin}/molcajeted --version")
  end
end
