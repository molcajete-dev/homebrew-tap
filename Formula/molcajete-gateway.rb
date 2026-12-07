class MolcajeteGateway < Formula
  desc "Background service for molcajete-gateway"
  homepage "https://github.com/molcajete-dev/molcajete"
  version "0.3.0"
  license "Apache-2.0"

  depends_on "molcajete-dev/tap/molcajete"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.0/molcajete-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "06fa24c06cd48c19451258544620e90ba4847aa4562e44379684459604bb4787"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.0/molcajete-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "c203f2a76e67a55ab2c74b79f511902541c60fa232d8f916a88b2222bf21e976"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.3.0/molcajete-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2f9401e431459ba340919910f0e70aa08f1e7016aa73f50bf8d66c1a5b6a2be1"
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
