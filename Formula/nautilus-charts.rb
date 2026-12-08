class NautilusCharts < Formula
  desc "Catalog of repositories, systems, and their dependencies"
  homepage "https://github.com/manuelstolze/nautilus-charts"
  url "ssh://git@github.com/manuelstolze/nautilus-charts.git",
      tag:      "v0.1.0",
      revision: "9382b8ef68c9d4f791bcfdd6a5dbaf48bd0b7bfb"
  version "0.1.0"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| [".brew_home", ".git"].include?(path.basename.to_s) }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"charts").write_env_script libexec/"bin/charts.js",
                                    PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  def caveats
    "Getting started: https://github.com/manuelstolze/homebrew-nautilus/blob/main/docs/getting-started.md"
  end

  test do
    output = shell_output("#{bin}/charts --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
