class MolcajeteRustdesk < Formula
  desc "RustDesk external protocol plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-rustdesk"
  version "0.3.0"
  license "AGPL-3.0-or-later"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-rustdesk/releases/download/v0.3.0/molcajete-rustdesk-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "9d1d528b495c31a30d2ff355c23cfe40335dde8067d027ddf5b1e58d67131c93"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-rustdesk/releases/download/v0.3.0/molcajete-rustdesk-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "b78e43053079501a49977324c4b38fed800de4bf1d4f9bfdd73f23e931c2fab6"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-rustdesk/releases/download/v0.3.0/molcajete-rustdesk-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "b1ee8959b55750ff75a2f0755ca3e4bcb62f9af26ef4d8d6898cedd0bbff7d6a"
    end
  end

  def install
    bin.install "molcajete-rustdesk"
    pkgshare.install "rustdesk.example.toml"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"log").mkpath

    conf = etc/"molcajete/rustdesk.toml"
    unless conf.exist?
      conf.write <<~TOML
        # User-owned configuration for molcajete-rustdesk (preserved across upgrades).
        # Full reference: #{pkgshare}/rustdesk.example.toml
        listen = "127.0.0.1:4834"
      TOML
    end

    unless conf.read.match?(/^\s*shared_secret(_file)?\s*=/)
      key = etc/"molcajete/rustdesk.key"
      unless key.exist?
        require "securerandom"
        key.write "#{SecureRandom.hex(32)}\n"
        key.chmod 0600
      end
      File.open(conf, "a") { |f| f.puts %Q(shared_secret_file = "#{key}") }
    end
  end

  service do
    run [opt_bin/"molcajete-rustdesk", "--config", etc/"molcajete/rustdesk.toml"]
    working_dir etc/"molcajete"
    keep_alive true
    log_path var/"log/molcajete-rustdesk.log"
    error_log_path var/"log/molcajete-rustdesk.log"
  end

  def caveats
    <<~EOS
      Configuration lives in (preserved across upgrades):
        #{etc}/molcajete/rustdesk.toml

      Reload  without restarting:
        pkill -HUP -x molcajete-rustdesk

      The plugin needs a shared secret. Unless the configuration named
      one, it was generated in:
        #{etc}/molcajete/rustdesk.key

      Give molcajete-gateway the same secret:
        [[plugins]]
        id = "rustdesk"
        url = "http://127.0.0.1:4834"
        shared_secret_file = "#{etc}/molcajete/rustdesk.key"
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-rustdesk --version")
  end
end
