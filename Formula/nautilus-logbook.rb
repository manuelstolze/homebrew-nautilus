class NautilusLogbook < Formula
  desc "Specifications, plans, and task lists for repository changes"
  homepage "https://github.com/manuelstolze/nautilus-logbook"
  url "https://github.com/manuelstolze/nautilus-logbook/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "b302c5162344b9699eec3f250ad982b9cd24095a0f9338ed6b231b0e5d439745"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "78bd6abae136f76a30fb80745c1a5b9fbf5dfdaef1cf4ac0ad4958c31c07c04c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "535d24862f9e1616b2e5c9e25f0dedda91a5d6c4ac88d1c44f77c866fbfa8a16"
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
