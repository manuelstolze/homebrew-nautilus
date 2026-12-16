class NautilusBridge < Formula
  desc "Order Nautilus changes and delegate them to agents"
  homepage "https://github.com/manuelstolze/nautilus-bridge"
  url "https://github.com/manuelstolze/nautilus-bridge/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "82b21d2a6a1b8fcaf80176b058f3123bc2d897aabdca8e5c96bf2eb29905bd48"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/manuelstolze/nautilus"
    manifest_sha256 "fe75fdd01f598c8dc7046f7475f0b4a1740af7d2dd17fb041c378216a5537b08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "b6ad7a1b5d38381c083ffbc90dd9dfc989c61f2e298bfbe27251820e8b30215c"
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
