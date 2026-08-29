class Acryl < Formula
  desc "Agent-agnostic Agentic Development Environment and continuity layer"
  homepage "https://acryl.dev"
  url "https://registry.npmjs.org/acryldev/-/acryldev-0.1.0.tgz"
  sha256 "4bd08fbf4ceac9a214bb8474acffd3dbca98c746bcf21db8a5aeae1177c5b985"
  license "MIT"

  depends_on "node"

  def install
    # Install the bundled CLI plus its runtime dependencies under libexec.
    libexec.install "bin.js", "package.json"
    cd libexec do
      # --legacy-peer-deps: dshmarket@1.17.1 declares an optional peer on an
      # older dsh-settings range that npm 11 otherwise rejects as a hard error.
      system "npm", "install", "--production", "--no-audit", "--no-fund", "--legacy-peer-deps"
    end

    # A Homebrew bin entry is a symlink, which defeats the CLI's
    # `process.argv[1] === import.meta.url` entrypoint detection. Exec node on
    # the real script path so the CLI actually runs when invoked as `acryl`.
    node = Formula["node"].opt_bin/"node"
    (bin/"acryl").write <<~SH
      #!/bin/sh
      exec "#{node}" "#{libexec}/bin.js" "$@"
    SH
    chmod 0755, bin/"acryl"
  end

  test do
    assert_match "0.1.0", shell_output("#{bin}/acryl --version")
  end
end
