class NautilusLookout < Formula
  desc "Check whether repositories are ready for agents"
  homepage "https://github.com/manuelstolze/nautilus-lookout"
  url "https://github.com/manuelstolze/nautilus-lookout/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "210b61a0e940466cb9dc061264316b081e558b87e23e80d7b817477d24fd55e6"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| [".brew_home", ".git"].include?(path.basename.to_s) }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"lookout").write_env_script libexec/"bin/lookout.js",
                                     PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  def caveats
    "Getting started: https://github.com/manuelstolze/homebrew-nautilus/blob/main/docs/getting-started.md"
  end

  test do
    output = shell_output("#{bin}/lookout --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
