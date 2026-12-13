class CodeReviewGraph < Formula
  desc "Build and query a local code graph for code review"
  homepage "https://github.com/woud420/code-review-graph"
  version "2.4.0.4"
  license "MIT"

  if OS.mac?
    url "https://github.com/woud420/code-review-graph/releases/download/native-v2.4.0.4/code-review-graph-macOS-ARM64.tar.gz"
    sha256 "a043749fe72aebc1564a4d4c56f645077892d6024d37a3596af32c80e7b8664a"
  else
    url "https://github.com/woud420/code-review-graph/releases/download/native-v2.4.0.4/code-review-graph-Linux-X64.tar.gz"
    sha256 "a91e7fb17e5834f1e4ed3d5c9825f2bc228d4dc91673aa12f9d1c644bebaca0a"
  end

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on arch: :x86_64
  end

  def install
    bin.install "code-review-graph", "crg-daemon", "crg-render-pr-comment"
    pkgshare.install "assets", "grammar-pack", "vendor"
  end

  test do
    ENV["CRG_HOME"] = testpath/"registry"
    (testpath/"lib.rs").write <<~RUST
      pub fn target() {}
      pub fn caller() { target(); }
      pub fn callback(target: impl Fn()) { target(); }
    RUST
    system bin/"code-review-graph", "build", "--repo", testpath
    response = shell_output("#{bin}/code-review-graph query callers_of target --repo .")
    assert_equal ["caller"], JSON.parse(response).fetch("results").map { |item| item.fetch("name") }
    system bin/"crg-daemon", "--help"
    system bin/"crg-render-pr-comment", "--help"
  end
end
