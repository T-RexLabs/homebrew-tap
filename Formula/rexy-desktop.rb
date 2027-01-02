class RexyDesktop < Formula
  desc "Native macOS workspace for Rexy conversations, projects and knowledge"
  homepage "https://github.com/T-RexLabs/rexy"
  url "https://github.com/T-RexLabs/rexy/archive/b8979bcb60d828f1ed141aa0ed5a974766d87601.tar.gz"
  version "0.1.0-pre3"
  sha256 "b362bebeee93bb8be525d5766100d35e88de61b1489b16d05eb09282ad9def64"

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sonoma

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

    # Keep the application and its four private helpers together across upgrades.
    ENV["REXY_DESKTOP_SIGN_IDENTITY"] = "-"
    # Homebrew already sandboxes the build. SwiftPM cannot start a second sandbox.
    inreplace "desktop/macos/build.sh", "swift_args=(-c release", "swift_args=(--disable-sandbox -c release"
    system "desktop/macos/build.sh", "--optimized", buildpath.to_s
    libexec.install "Rexy.app"
    (bin/"rexy-desktop").write <<~SH
      #!/bin/sh
      app="#{opt_libexec}/Rexy.app"
      case "$1" in
        "") exec /usr/bin/open "$app" ;;
        --version)
          plist="$app/Contents/Info.plist"
          version=$(/usr/bin/plutil -extract CFBundleShortVersionString raw "$plist") || exit 1
          build=$(/usr/bin/plutil -extract CFBundleVersion raw "$plist") || exit 1
          echo "Rexy Desktop $version (build $build)" ;;
        *) echo "Usage: rexy-desktop [--version]" >&2; exit 2 ;;
      esac
    SH
  end

  test do
    app = libexec/"Rexy.app"
    assert_equal "Rexy Desktop 0.1.0 (build 3)", shell_output("#{bin}/rexy-desktop --version").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
    assert_predicate app/"Contents/MacOS/RexyDesktop", :executable?
    %w[rexy-server rexy-task-checker rexy-lua-runner rexy-highlight].each do |helper|
      assert_predicate app/"Contents/Helpers"/helper, :executable?
    end
    refute_path_exists bin/"rexy"
    refute_path_exists bin/"rexy-server"
  end
end
