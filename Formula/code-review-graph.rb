class CodeReviewGraph < Formula
  desc "Build and query a local code graph for code review"
  homepage "https://github.com/woud420/code-review-graph"
  version "2.4.0.5"
  license "MIT"

  if OS.mac?
    url "https://github.com/woud420/code-review-graph/releases/download/native-v2.4.0.5/code-review-graph-macOS-ARM64.tar.gz"
    sha256 "3c09d539bd94afab64863b57f64a2b71666ff0c8ab32d27f23ccd1a818fda210"
  else
    url "https://github.com/woud420/code-review-graph/releases/download/native-v2.4.0.5/code-review-graph-Linux-X64.tar.gz"
    sha256 "67f32e78c9edbf1bc507e62b6bbd631488c72f6ed0dddda38d60010bcd29a251"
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
