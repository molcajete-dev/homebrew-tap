class Molcajete < Formula
  desc "Clientless remote desktop gateway (RDP, VNC, SSH) in Rust"
  homepage "https://github.com/molcajete-dev/molcajete"
  version "0.3.2"
  license "Apache-2.0"

  depends_on "ffmpeg"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.2/molcajete-v0.3.2-aarch64-apple-darwin.tar.gz"
      sha256 "48ef5c6e3b31ad5ec84164899b292ac22d0de45804c770900be9ecbc4e54fccf"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.2/molcajete-v0.3.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2a4d2625f824904ff106cdb353d812a1ebda1310f230727bc6a99b8d0f91dae9"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.2/molcajete-v0.3.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "203ba5c6b499b79804643d309b0775cca9d9db31fd70d1b96c5f365f1fe862f8"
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
