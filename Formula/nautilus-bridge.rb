class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.2.7.tar.gz"
  sha256 "8167047d4ce56e1809f3a52a4c8113baba7536e203db5e4cdad3bc5919efde3d"
  license "MIT"

  depends_on "node@26"

  def install
    # Node does not strip types under node_modules, so the sources stay in libexec.
    libexec.install buildpath.children.reject { |path| [".brew_home", ".git"].include?(path.basename.to_s) }
    cd libexec do
      system "npm", "ci", "--omit=dev"
    end
    (bin/"bridge").write_env_script libexec/"bin/bridge.js",
                                    PATH:                 "#{formula_opt_bin("node@26")}:${PATH}",
                                    NAUTILUS_BRIDGE_ROOT: opt_libexec
  end

  def caveats
    "Getting started: https://github.com/manuelstolze/homebrew-nautilus/blob/main/docs/getting-started.md"
  end

  test do
    output = shell_output("#{bin}/bridge --version --json")
    assert_equal version.to_s, JSON.parse(output)["version"]
  end
end
