class NautilusLogbook < Formula
  desc "Specifications, plans, and task lists for repository changes"
  homepage "https://github.com/manuelstolze/nautilus-logbook"
  url "ssh://git@github.com/manuelstolze/nautilus-logbook.git",
      tag:      "v0.1.2",
      revision: "177db1c7b541e10022d4e31f4e3d9cd914ed74d1"
  version "0.1.2"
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
