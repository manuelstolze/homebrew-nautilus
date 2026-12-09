class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.2.5.tar.gz"
  sha256 "64a1a5840cae99a543ecababff06d8c8b637db05621fae5c3f890626b2c1ef0d"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "38ff6d9da5f2ca59ea11ca8be332545b1682558999a383a4a53cbddc1c4ccacb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "60d683db842b32d9444981b3797e49530eedb6177fa3c9c16152d0065d73f658"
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
