class Agentenv < Formula
  include Language::Node::Shebang

  desc "Pick which Claude Code or Codex account runs, per folder or per shell"
  homepage "https://github.com/UseHandoff/agentenv"
  url "https://registry.npmjs.org/@usehandoff/agentenv/-/agentenv-0.3.1.tgz"
  sha256 "e48d937d7bb4638fbdbd46d966dbef7e7a0d800bf4a4e48b56e681e6b041acf1"
  license "MIT"

  livecheck do
    url :stable
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    # Homebrew's own Node, whatever `node` a version manager puts first on PATH.
    rewrite_shebang detected_node_shebang, libexec/"lib/node_modules/@usehandoff/agentenv/dist/cli.js"
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      To set up the shims and load them from your shell's startup file:
        agentenv init
      Before uninstalling, take that line out again:
        agentenv init --remove
    EOS
  end

  test do
    ENV["AGENTENV_ROOT"] = testpath/"root"
    system bin/"agentenv", "add", "work", "--tools", "claude"
    system bin/"agentenv", "global", "work"
    assert_match "work", shell_output("#{bin}/agentenv current")
    assert_equal (testpath/"root").realpath/"profiles/work/claude",
                 Pathname(shell_output("#{bin}/agentenv prefix work --tool claude").chomp)
    assert_path_exists testpath/"root/shims/claude"
  end
end
