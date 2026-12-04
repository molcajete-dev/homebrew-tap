class MolcajeteGateway < Formula
  desc "Background service for molcajete-gateway"
  homepage "https://github.com/molcajete-dev/molcajete"
  version "0.2.0"
  license "Apache-2.0"

  depends_on "molcajete-dev/tap/molcajete"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.0/molcajete-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "204b8086f80ab49e49b9002a04f4d8ad0405d584988002239bf2a1d12b3d1272"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.0/molcajete-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7f081e4252ad1ff85ded47d7ae3af868bda6c9f89a249e510ab098b3b07190fa"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.2.0/molcajete-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b1dd4ee76a40a2cd9be2eaa986605c88f25b064d4a20fe2df79c55ac5b03f7c3"
    end
  end

  def install
    pkgshare.install "gateway.example.toml"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"lib/molcajete").mkpath
    (var/"log").mkpath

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
    run [
      Formula["molcajete-dev/tap/molcajete"].opt_bin/"molcajete-gateway",
      "--config",
      etc/"molcajete/gateway.toml",
    ]
    working_dir var/"lib/molcajete"
    keep_alive true
    log_path var/"log/molcajete-gateway.log"
    error_log_path var/"log/molcajete-gateway.log"
  end

  def caveats
    <<~EOS
      Configuration lives in (preserved across upgrades):
        #{etc}/molcajete/gateway.toml

      Start or restart the gateway service:
        brew services start molcajete-gateway
        brew services restart molcajete-gateway

      Reload hot-reloadable settings without restarting:
        pkill -HUP -x molcajete-gateway
    EOS
  end

  test do
    gateway = Formula["molcajete-dev/tap/molcajete"].opt_bin/"molcajete-gateway"
    assert_match version.to_s, shell_output("#{gateway} --version")
  end
end
