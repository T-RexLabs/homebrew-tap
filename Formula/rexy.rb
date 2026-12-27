class Rexy < Formula
  desc "Terminal coding agent with shared workspace sessions"
  homepage "https://github.com/T-RexLabs/rexy"
  url "https://github.com/T-RexLabs/rexy/archive/d116622a8c3daa071147de42a151ff108970f044.tar.gz"
  version "0.2.0-pre1"
  sha256 "f0191b9f0880c2a57e0d7434e6a5d3f28cbd47b6d24b6e05baa36e8ea8107ca6"

  depends_on "rust" => :build
  depends_on :macos

  def install
    # The client, server and Lua runtime resolve helpers beside their own executables.
    system "make", "install", "BINDIR=#{libexec}", "MACOS_SANDBOX=none"
    bin.install_symlink libexec/"rexy", libexec/"rexy-server"
    pkgshare.install "THIRD_PARTY_NOTICES.md", "contracts/workspace-task/BEND-LICENSE.txt"
  end

  test do
    assert_equal "rexy 0.2.0", shell_output("#{bin}/rexy --version").strip
    report = JSON.parse(shell_output("#{bin}/rexy --offline doctor --json"))
    server = report.fetch("checks").find { |check| check["id"] == "server" }
    assert_equal "present", server.fetch("status")
    assert_equal (libexec/"rexy-server").realpath, Pathname(server.fetch("path")).realpath
    %w[rexy-server rexy-task-checker rexy-lua-runner].each do |helper|
      assert_predicate libexec/helper, :executable?
    end
  end
end
