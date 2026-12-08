class NautilusLookout < Formula
  desc "Check whether repositories are ready for agents"
  homepage "https://github.com/manuelstolze/nautilus-lookout"
  url "ssh://git@github.com/manuelstolze/nautilus-lookout.git",
      tag:      "v2.2.3",
      revision: "7ee89b0239fe1c8505c6e66a1ba8a597e9043de0"
  version "2.2.3"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| path.basename.to_s == ".brew_home" }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"lookout").write_env_script libexec/"bin/lookout.js",
                                     PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  test do
    output = shell_output("#{bin}/lookout --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
