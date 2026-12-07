class MolcajeteVoxl < Formula
  desc "voxl low-latency desktop streaming plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-voxl"
  version "0.3.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.1/molcajete-voxl-v0.3.1-aarch64-apple-darwin.tar.gz"
      sha256 "f3952c7339b15cc626e23189739271d65ecb7c6f878a5f5d8db3937be431cc22"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.1/molcajete-voxl-v0.3.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2be07de4166fe9c2a017937e2f59a09a41195e21683ea0a1a20dd1a5e9432994"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.1/molcajete-voxl-v0.3.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2af7b92dfe1cfca04b47a8a60ce3f6cf29440c1641822b914078cd5ab451e09e"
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

    # The plugin does not start without a shared secret, and a
    # configuration written before 0.3.0 names none.
    unless conf.read.match?(/^\s*shared_secret(_file)?\s*=/)
      key = etc/"molcajete/voxl.key"
      unless key.exist?
        require "securerandom"
        key.write "#{SecureRandom.hex(32)}\n"
        key.chmod 0600
      end
      File.open(conf, "a") { |f| f.puts %Q(shared_secret_file = "#{key}") }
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

      The plugin needs a shared secret. Unless the configuration named
      one, it was generated in:
        #{etc}/molcajete/voxl.key

      Give molcajete-gateway the same secret:
        [[plugins]]
        id = "voxl"
        url = "http://127.0.0.1:4832"
        shared_secret_file = "#{etc}/molcajete/voxl.key"
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-voxl --version")
  end
end
