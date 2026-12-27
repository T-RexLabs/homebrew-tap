class Rexy < Formula
  desc "Terminal coding agent with shared workspace sessions"
  homepage "https://github.com/T-RexLabs/rexy"
  url "https://github.com/T-RexLabs/rexy/archive/d116622a8c3daa071147de42a151ff108970f044.tar.gz"
  version "0.2.0-pre1"
  sha256 "f0191b9f0880c2a57e0d7434e6a5d3f28cbd47b6d24b6e05baa36e8ea8107ca6"

  depends_on :macos

  on_arm do
    depends_on "rust" => :build
  end

  # Homebrew no longer bottles Rust on Intel Macs. Use Rexy's pinned toolchain
  # in the temporary build directory so an install never needs to build LLVM.
  on_intel do
    resource "rustc" do
      url "https://static.rust-lang.org/dist/2025-08-07/rustc-1.89.0-x86_64-apple-darwin.tar.gz"
      sha256 "a451769e17912af42cc7f0649955e563cf5e84734da9f54105640df9f3cec722"
    end

    resource "rust-std" do
      url "https://static.rust-lang.org/dist/2025-08-07/rust-std-1.89.0-x86_64-apple-darwin.tar.gz"
      sha256 "3bbe1aaf0bad6008d60c422719fd5086b23a4992dcce0e23d758ffdc79894501"
    end

    resource "cargo" do
      url "https://static.rust-lang.org/dist/2025-08-07/cargo-1.89.0-x86_64-apple-darwin.tar.gz"
      sha256 "f22eaa0423dce9ed3403d0aca8ed3057642030547fe3a7f1ac77e33e68f320d3"
    end
  end

  def install
    if Hardware::CPU.intel?
      toolchain = buildpath/"toolchain"
      %w[rustc rust-std cargo].each do |component|
        resource(component).stage do
          system "./install.sh", "--prefix=#{toolchain}", "--disable-ldconfig"
        end
      end
      ENV.prepend_path "PATH", toolchain/"bin"
    end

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
