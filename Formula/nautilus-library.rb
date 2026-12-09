class NautilusLibrary < Formula
  desc "Short, approved entries about what the owner has learned"
  homepage "https://github.com/manuelstolze/nautilus-library"
  url "ssh://git@github.com/manuelstolze/nautilus-library.git",
      tag:      "v0.1.2",
      revision: "f2e24430918d1b6435e6bcb7ce2c6753ac698e8d"
  version "0.1.2"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| [".brew_home", ".git"].include?(path.basename.to_s) }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"library").write_env_script libexec/"bin/library.js",
                                     PATH: "#{formula_opt_bin("node@26")}:${PATH}"
  end

  def caveats
    "Getting started: https://github.com/manuelstolze/homebrew-nautilus/blob/main/docs/getting-started.md"
  end

  test do
    output = shell_output("#{bin}/library --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
