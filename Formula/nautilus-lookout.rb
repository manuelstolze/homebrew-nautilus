class NautilusLookout < Formula
  desc "Check whether repositories are ready for agents"
  homepage "https://github.com/manuelstolze/nautilus-lookout"
  url "ssh://git@github.com/manuelstolze/nautilus-lookout.git",
      tag:      "v0.1.2",
      revision: "9bbd1813c240f6d1c7d98711c827bf3195c352ff"
  version "0.1.2"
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
