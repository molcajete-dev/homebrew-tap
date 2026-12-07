class MolcajeteSunshine < Formula
  desc "Sunshine / Moonlight external protocol plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-sunshine"
  version "0.3.0"
  license "GPL-3.0-or-later"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.3.0/molcajete-sunshine-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "8d94a501fdc5317ed431306646a25fa295d5a524fb8905652bac69847f1bbcdd"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.3.0/molcajete-sunshine-v0.3.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "21276b056fd7fb7f1f7a15a4855575f4178efcfba13f049a96b8fbac38139d6e"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.3.0/molcajete-sunshine-v0.3.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "bd5f471aa249468563034d80bbf6aa23414572960e006a73867f7033c922b05f"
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

    # The plugin does not start without a shared secret, and a
    # configuration written before 0.3.0 names none.
    unless conf.read.match?(/^\s*shared_secret(_file)?\s*=/)
      key = etc/"molcajete/sunshine.key"
      unless key.exist?
        require "securerandom"
        key.write "#{SecureRandom.hex(32)}\n"
        key.chmod 0600
      end
      File.open(conf, "a") { |f| f.puts %Q(shared_secret_file = "#{key}") }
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

      The plugin needs a shared secret. Unless the configuration named
      one, it was generated in:
        #{etc}/molcajete/sunshine.key

      Give molcajete-gateway the same secret:
        [[plugins]]
        id = "sunshine"
        url = "http://127.0.0.1:4830"
        shared_secret_file = "#{etc}/molcajete/sunshine.key"
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-sunshine --version")
  end
end
