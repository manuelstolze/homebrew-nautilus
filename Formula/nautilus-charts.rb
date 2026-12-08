class NautilusCharts < Formula
  desc "Catalog of repositories, systems, and their dependencies"
  homepage "https://github.com/manuelstolze/nautilus-charts"
  url "ssh://git@github.com/manuelstolze/nautilus-charts.git",
      tag:      "v4.3.1",
      revision: "6ca6105dd80d2c345f5dbe071c518093273e694f"
  version "4.3.1"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| path.basename.to_s == ".brew_home" }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"charts").write_env_script libexec/"bin/charts.js",
                                    PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  test do
    output = shell_output("#{bin}/charts --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
