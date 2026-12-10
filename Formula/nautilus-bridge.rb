class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.2.7.tar.gz"
  sha256 "8167047d4ce56e1809f3a52a4c8113baba7536e203db5e4cdad3bc5919efde3d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "a5acb6bd24008cace125ea8c2ec86d67152602268eb4e5ce167f6f8dbba72015"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "efd6d711717aa220457f7bc5cbf635ce5ec61f0bc0fcb4909613c83f4badbaf1"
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
