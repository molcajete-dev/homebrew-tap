class MolcajeteSunshine < Formula
  desc "Sunshine / Moonlight external protocol plugin for molcajete"
  homepage "https://github.com/molcajete-dev/molcajete-sunshine"
  version "0.2.0"
  license "GPL-3.0-or-later"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.0/molcajete-sunshine-v0.2.0-aarch64-apple-darwin.tar.gz"
      sha256 "5f6aedc6b7dd734c18490c1ad12230958be8e928e0af046158671cd3fb1889a3"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.0/molcajete-sunshine-v0.2.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "19af20a567c6978507cfea764d9da2e82e97f4a0ca22d29f9153405c2e9cd4b9"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete-sunshine/releases/download/v0.2.0/molcajete-sunshine-v0.2.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "fe6909e92b615937f4f9114feeb27d426b825b94d57ab234cb8e62c93ed88979"
    end
  end

  def install
    bin.install "molcajete-sunshine"
  end

  def post_install
    (etc/"molcajete").mkpath
    (var/"log").mkpath
  end

  service do
    run [opt_bin/"molcajete-sunshine", "--listen", "127.0.0.1:4830"]
    working_dir etc/"molcajete"
    keep_alive true
    log_path var/"log/molcajete-sunshine.log"
    error_log_path var/"log/molcajete-sunshine.log"
  end

  def caveats
    <<~EOS
      Run with a shared secret matched by molcajete-gateway:
        molcajete-sunshine --listen 127.0.0.1:4830 --shared-secret-file #{etc}/molcajete/sunshine.key

      Or start without a shared secret on localhost using Homebrew services:
        brew services start molcajete-sunshine
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-sunshine --version")
  end
end
