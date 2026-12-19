# The Homebrew formula for hobo, generated from packaging/hobo.rb.in in hobo-vm/hobo, where
# scripts/package.sh fills in the url and sha256 and `make release` commits the result to
# hobo-vm/homebrew-tap as Formula/hobo.rb. Edit the template, not the tap's copy.
class Hobo < Formula
  desc "Ephemeral macOS, Linux and Windows VMs on Apple Silicon, built from recipes"
  homepage "https://hobo.gsquared.app/"
  url "https://github.com/hobo-vm/hobo/releases/download/v0.11.0/hobo-0.11.0.tar.gz"
  sha256 "674f7d3cbc7c1895d75b5ddc3ba0410d7f289f39b9417945d743d495a21542f1"
  license "Apache-2.0"

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  def install
    # Installed as they come: bin/hobo and the macOS guests' binaries are signed with hobo's
    # Developer ID and notarized, and bin/hobo carries the virtualization entitlement that creating
    # a VM needs. Signing them again here would replace that signature.
    prefix.install "bin", "share"
  end

  def caveats
    <<~EOS
      Linux guests need qemu-img to convert Ubuntu's cloud images:
        brew install qemu
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/hobo --version").strip
    system "codesign", "--verify", "--strict", bin/"hobo"
    entitlements = shell_output("codesign -d --entitlements - --xml #{bin}/hobo 2>&1")
    assert_match "com.apple.security.virtualization", entitlements
  end
end
