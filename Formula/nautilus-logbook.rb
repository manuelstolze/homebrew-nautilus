class NautilusLogbook < Formula
  desc "Specifications, plans, and task lists for repository changes"
  homepage "https://github.com/manuelstolze/nautilus-logbook"
  url "https://github.com/manuelstolze/nautilus-logbook/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "95f40daa9f86ad2779bfdd6d86da7763cf3ac4610e338f27930649a9dc38635e"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "d3f1ad2c90a5da80db4c2a4818867c9eda0837c5d59f5c480e0fb0fb47d82528"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "f649733c20954650670652b4f6b7934a719fe6826143e8716d5093db72a344c3"
  end

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| [".brew_home", ".git"].include?(path.basename.to_s) }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"logbook").write_env_script libexec/"bin/logbook.js",
                                     PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  def caveats
    "Getting started: https://github.com/manuelstolze/homebrew-nautilus/blob/main/docs/getting-started.md"
  end

  test do
    output = shell_output("#{bin}/logbook --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
