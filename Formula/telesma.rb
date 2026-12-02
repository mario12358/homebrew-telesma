# The Homebrew formula of Telesma, as a template: .github/workflows/homebrew.yml fills in the
# release (1.7.0), the checksum of its source archive (880b9a9d1129b5953110ce38d08c96dba3277bddc274c40bf00dd0e35addca33) and the repository (mario12358/telesma)
# when a vX.Y.Z tag is pushed, and commits the result to the tap (<owner>/homebrew-telesma,
# Formula/telesma.rb). Change the formula here, never in the tap: the next release overwrites it.
#
# The files go to libexec unchanged — Telesma reads its templates, hooks and tools next to
# telesma.sh. The command in bin starts the launcher by its `opt` path, which outlives an
# upgrade (telesma.sh, "Telesma comes as a git clone … or as a package"). .telesma-install tells
# the launcher it is a package: no git update check of its own, `brew upgrade telesma` instead.
class Telesma < Formula
  desc "Autonomous development loop for Claude Code: spec, plan, tasks, tests, commits"
  homepage "https://github.com/mario12358/telesma"
  url "https://github.com/mario12358/telesma/archive/refs/tags/v1.7.0.tar.gz"
  sha256 "880b9a9d1129b5953110ce38d08c96dba3277bddc274c40bf00dd0e35addca33"
  license "MIT"

  def install
    libexec.install Dir["*"] - ["benchmark"]
    (libexec/".telesma-install").write <<~EOS
      method: homebrew
      version: #{version}
      repo: https://github.com/mario12358/telesma.git
    EOS
    (bin/"telesma").write <<~EOS
      #!/bin/bash
      exec "#{opt_libexec}/telesma.sh" "$@"
    EOS
  end

  def caveats
    <<~EOS
      Telesma runs Claude Code, git and python3. To see what this machine still needs:
        telesma --doctor
      Start a project:
        telesma --new ~/projects/my-idea      (an idea, no specification yet)
        telesma ~/projects/my-project         (a specification in telesma/spec/)
    EOS
  end

  test do
    assert_match "Usage:", shell_output("#{bin}/telesma --help")
    assert_equal "method: homebrew", (libexec/".telesma-install").read.lines.first.chomp
  end
end
