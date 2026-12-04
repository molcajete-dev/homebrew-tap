class MolcajeteSunshine < Formula
  desc "Sunshine / Moonlight external protocol plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-sunshine"
  version "0.2.1"
  license "GPL-3.0-or-later"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.1/molcajete-sunshine-v0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "2b22f7cdba9ab407b46b68ecbee9314689e59b865f111f34be89e73fb8d90631"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.1/molcajete-sunshine-v0.2.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "30b15d62bb46f5f3cf44035e575c0fb801ce5fa99b6be1d3bac857066d1853b1"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.1/molcajete-sunshine-v0.2.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2fae882ae4a0c78c666ffede4703931f8574dec63e762baee6d5e67d7e8807ab"
    end
  end

  def install
    bin.install "molcajete-sunshine"
    pkgshare.install "sunshine.example.toml"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"log").mkpath

    conf = etc/"molcajete/sunshine.toml"
    unless conf.exist?
      conf.write <<~TOML
        # User-owned configuration for molcajete-sunshine (preserved across upgrades).
        # Full reference: #{pkgshare}/sunshine.example.toml
        listen = "127.0.0.1:4830"
      TOML
    end
  end

  service do
    run [opt_bin/"molcajete-sunshine", "--config", etc/"molcajete/sunshine.toml"]
    working_dir etc/"molcajete"
    keep_alive true
    log_path var/"log/molcajete-sunshine.log"
    error_log_path var/"log/molcajete-sunshine.log"
  end

  def caveats
    <<~EOS
      Configuration lives in (preserved across upgrades):
        #{etc}/molcajete/sunshine.toml

      Reload  without restarting:
        pkill -HUP -x molcajete-sunshine

      Or run with a shared secret:
        molcajete-sunshine --config #{etc}/molcajete/sunshine.toml --shared-secret-file #{etc}/molcajete/sunshine.key
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-sunshine --version")
  end
end
