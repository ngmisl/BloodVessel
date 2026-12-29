# Homebrew formula for BloodVessel — PREPARED, NOT SUBMITTED to any tap.
# Submit only with explicit maintainer approval, to a tap we control or upstream homebrew-core.
class Bloodvessel < Formula
  desc "Blood-native container engine (experimental)"
  homepage "https://github.com/bloodvessel/bloodvessel"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/bloodvessel/bloodvessel/releases/download/v#{version}/bloodvessel-macos-aarch64"
      sha256 "REPLACE_WITH_RELEASE_SHA256"
    end
    on_intel do
      url "https://github.com/bloodvessel/bloodvessel/releases/download/v#{version}/bloodvessel-macos-x86_64"
      sha256 "REPLACE_WITH_RELEASE_SHA256"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/bloodvessel/bloodvessel/releases/download/v#{version}/bloodvessel-linux-aarch64"
      sha256 "REPLACE_WITH_RELEASE_SHA256"
    end
    on_intel do
      url "https://github.com/bloodvessel/bloodvessel/releases/download/v#{version}/bloodvessel-linux-x86_64"
      sha256 "REPLACE_WITH_RELEASE_SHA256"
    end
  end

  def install
    bin.install "bloodvessel-macos-aarch64" => "bloodvessel" if OS.mac? && Hardware::CPU.arm?
    bin.install "bloodvessel-macos-x86_64" => "bloodvessel" if OS.mac? && Hardware::CPU.intel?
    bin.install "bloodvessel-linux-aarch64" => "bloodvessel" if OS.linux? && Hardware::CPU.arm?
    bin.install "bloodvessel-linux-x86_64" => "bloodvessel" if OS.linux? && Hardware::CPU.intel?
  end

  test do
    assert_match "bloodvessel", shell_output("#{bin}/bloodvessel --version")
    system "#{bin}/bloodvessel", "doctor"
  end
end
