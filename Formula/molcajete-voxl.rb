class MolcajeteVoxl < Formula
  desc "voxl low-latency desktop streaming plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-voxl"
  version "0.3.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.0/molcajete-voxl-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "e90dafb474fa151fb0194e58c2a5e8e7031c1174ea2fe7a93f1122b3af4c18cf"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.0/molcajete-voxl-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b776d4b40d15c61e3478ed47354debc7add2b39f553969aa2ec650e3b031f42d"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-voxl/releases/download/v0.3.0/molcajete-voxl-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1a4602818b8f6dd2e865a6c012fac81e351d37f71c62bf3760bae14fb016c54a"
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
