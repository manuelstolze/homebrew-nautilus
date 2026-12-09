class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.2.6.tar.gz"
  sha256 "1988d55db995fdff36f5c5fafffad60b3a1306185b3b879c32952d01f65bb0aa"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "2ffcc22d5ffadf09f8f9aeb9a2586c36b209aa86bb270fb4ee91b5817fc33305"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "5e31baed2db350307498b6a09f9d800a8041201a558464d83167e242343119a3"
  end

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
