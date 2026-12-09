class NautilusLogbook < Formula
  desc "Specifications, plans, and task lists for repository changes"
  homepage "https://github.com/manuelstolze/nautilus-logbook"
  url "https://github.com/manuelstolze/nautilus-logbook/archive/refs/tags/v0.1.4.tar.gz"
  sha256 "2cc462b1a70b8537809f0e2ff8aa7a8bceab4c4671eba0e3bbfaf7efde0a2bce"
  license "MIT"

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
