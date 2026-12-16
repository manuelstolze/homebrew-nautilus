class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "82b21d2a6a1b8fcaf80176b058f3123bc2d897aabdca8e5c96bf2eb29905bd48"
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
