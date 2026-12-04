class MolcajeteVoxl < Formula
  desc "voxl low-latency desktop streaming plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-voxl"
  version "0.2.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.0/molcajete-voxl-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "ad5d80359bf36d27434fe4cbb046867f8272712cf72d6c298a29f7d3be5aeebe"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.0/molcajete-voxl-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "a1940076d101a3fe2c4b9ce378e72e1cef4ac16d825464a562b5ba1d86bc338e"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.0/molcajete-voxl-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1a665f08730fb1d61d1e924267faf61c8617b39081965199a9e8b79733c3eec9"
    end
  end

  def install
    bin.install "molcajete-voxl"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"log").mkpath
  end

  service do
    run [opt_bin/"molcajete-voxl", "--listen", "127.0.0.1:4832"]
    working_dir etc/"molcajete"
    keep_alive true
    log_path var/"log/molcajete-voxl.log"
    error_log_path var/"log/molcajete-voxl.log"
  end

  def caveats
    <<~EOS
      Run with a shared secret matched by molcajete-gateway ([[plugins]] id = "voxl"):
        molcajete-voxl --listen 127.0.0.1:4832 --shared-secret-file #{etc}/molcajete/voxl.key

      Or start without a shared secret on localhost using Homebrew services:
        brew services start molcajete-voxl
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-voxl --version")
  end
end
