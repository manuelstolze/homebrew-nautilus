class NautilusLibrary < Formula
  desc "Short, approved entries about what the owner has learned"
  homepage "https://github.com/manuelstolze/nautilus-library"
  url "https://github.com/manuelstolze/nautilus-library/archive/refs/tags/v0.1.5.tar.gz"
  sha256 "e22ece207b441335179d5fb832f63d71ad91247fd09eb1988b1f5659bcbee53c"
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
