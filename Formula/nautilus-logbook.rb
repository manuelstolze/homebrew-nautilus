class NautilusLogbook < Formula
  desc "Specifications, plans, and task lists for repository changes"
  homepage "https://github.com/manuelstolze/nautilus-logbook"
  url "https://github.com/manuelstolze/nautilus-logbook/archive/refs/tags/v0.1.6.tar.gz"
  sha256 "6549719398709be65581c50c2d5a7f34cff770647e7ef3b6c904ee025ba008ad"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "f43f118642b2875191ee0f1d1d5ae1a60474b66e6f72f7e7e44adc6af3cfd0b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "e6545ae740d277dd4aa73930e76f003381260da8b9d91de30a84194d466a4ed1"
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
