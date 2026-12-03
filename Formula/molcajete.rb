class Molcajete < Formula
  desc "Clientless remote desktop gateway (RDP, VNC, SSH) in Rust"
  homepage "https://github.com/molcajete-dev/molcajete"
  version "0.1.0"
  license "Apache-2.0"

  depends_on "ffmpeg"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.1.0/molcajete-v0.1.0-aarch64-apple-darwin.tar.gz"
      sha256 "da2226741e169d0bcd22dc90cbd227ae73fa1fa4119d9c2c6642ead3912d6c65"
    end
  end

  on_linux do
    if Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.1.0/molcajete-v0.1.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "aa93b87179b3c487a89930456f878bfa8394718cea147dd65f0efd6945ed6e47"
    elsif Hardware::CPU.intel?
      url "https://github.com/molcajete-dev/molcajete/releases/download/v0.1.0/molcajete-v0.1.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "7b98b7e276da2da9cf382155b3dec63e5a9389a0d511f84a77cc34b8b68a585b"
    end
  end

  def install
    bin.install "molcajete-gateway"
    bin.install "molcajeted"
    pkgshare.install "gateway.example.toml"
  end

  service do
    run [opt_bin/"molcajeted"]
    environment_variables(
      MOLCAJETED_BIND_HOST: "127.0.0.1",
      MOLCAJETED_BIND_PORT: "4822",
      MOLCAJETED_VIDEO: "h265,h264,av1",
      MOLCAJETED_FFMPEG: Formula["ffmpeg"].opt_bin/"ffmpeg",
    )
    keep_alive true
    log_path var/"log/molcajeted.log"
    error_log_path var/"log/molcajeted.log"
  end

  def caveats
    <<~EOS
      To start molcajeted as a background service (enabling VideoToolbox on macOS):
        brew services start molcajete

      To run the gateway locally (serves the embedded web UI on http://127.0.0.1:8080):
        molcajete-gateway
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/molcajete-gateway --version")
    assert_match version.to_s, shell_output("#{bin}/molcajeted --version")
  end
end
