cask "box" do
  arch arm: "aarch64", intel: "x86_64"

  version "0.4.1"
  sha256 arm:          "7744ea80b5b996247a6b45242760ffc281cc1398d62a8095fb8baa9ba6a87183",
         arm64_linux:  "cdf3c1dc3a7fad2cf8d160900344d55a7b35414a1e6eceec61d47dccfa9caaa6",
         x86_64_linux: "f484ec25f7c3f88b214a5321b00416912d4a5fac05cd09599fca30cb7003d92a"

  # Keep the published URL and checksum for the last archive-only release.
  archive_only = version == "0.4.1"
  on_macos do
    if archive_only
      url "https://github.com/strands-agents/box/releases/download/v#{version}/box-cli-v#{version}-aarch64-apple-darwin.tar.gz"
    else
      url "https://github.com/strands-agents/box/releases/download/v#{version}/box-cli-v#{version}-aarch64-apple-darwin.dmg"

      # Gatekeeper rejects even stapled images from a sandboxed preflight_steps command on macOS 15.
      # Use the third-party tap hook to check the original download before linking box.
      preflight do # rubocop:disable Cask/InstallSteps
        system_command "/usr/sbin/spctl",
                       args: ["--assess", "--type", "open", "--context", "context:primary-signature",
                              cask.download.to_s]
      end
    end

    depends_on arch: :arm64
    depends_on macos: :sequoia
  end
  on_linux do
    url "https://github.com/strands-agents/box/releases/download/v#{version}/box-cli-v#{version}-#{arch}-unknown-linux-gnu.tar.gz"
  end

  name "Strands Box"
  desc "Sandbox for running AI coding agents under a policy"
  homepage "https://github.com/strands-agents/box"

  livecheck do
    url :url
    strategy :github_latest
  end

  # box finds its helpers and resources next to its real path in the Caskroom.
  binary "box"

  # ~/.strands/box holds the user's profiles and run history.
  zap :not_required

  caveats <<~EOS
    box sends usage telemetry to telemetry.strandsagents.com unless you opt out. To opt out, run:
      box telemetry off
    To learn more:
      https://github.com/strands-agents/box/blob/main/CLI_TELEMETRY.md
  EOS
end
