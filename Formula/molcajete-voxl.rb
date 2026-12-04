class MolcajeteVoxl < Formula
  desc "voxl low-latency desktop streaming plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-voxl"
  version "0.2.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.1/molcajete-voxl-v0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "080d919df5ba45c6158b26d16eac88887ca0bda6e9e34d86069a8662fb4d9cb5"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.1/molcajete-voxl-v0.2.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "68cb476c29d7009b69ed583106f8f4a918cba1c09c05c5143d4817ce9cbe98d1"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.2.1/molcajete-voxl-v0.2.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a7d6658851ca10b0b2e33759227246042faa129bd31fed034367c2fe499bff91"
    end
  end

  def install
    bin.install "molcajete-voxl"
    pkgshare.install "voxl.example.toml"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"log").mkpath

    conf = etc/"molcajete/voxl.toml"
    unless conf.exist?
      conf.write <<~TOML
        # User-owned configuration for molcajete-voxl (preserved across upgrades).
        # Full reference: #{pkgshare}/voxl.example.toml
        listen = "127.0.0.1:4832"
      TOML
    end
  end

  service do
    run [opt_bin/"molcajete-voxl", "--config", etc/"molcajete/voxl.toml"]
    working_dir etc/"molcajete"
    keep_alive true
    log_path var/"log/molcajete-voxl.log"
    error_log_path var/"log/molcajete-voxl.log"
  end

  def caveats
    <<~EOS
      Configuration lives in (preserved across upgrades):
        #{etc}/molcajete/voxl.toml

      Reload  without restarting:
        pkill -HUP -x molcajete-voxl

      Or run with a shared secret ([[plugins]] id = "voxl"):
        molcajete-voxl --config #{etc}/molcajete/voxl.toml --shared-secret-file #{etc}/molcajete/voxl.key
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-voxl --version")
  end
end
