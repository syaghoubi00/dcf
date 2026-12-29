Installs Codex CLI 0.180.0 from the [official release](https://github.com/openai/codex/releases/tag/rust-v0.180.0), with a pinned SHA-256 checksum for each supported architecture. No Node.js runtime is required.

Supports Debian/Ubuntu-based Linux images on AMD64 and ARM64. The executable is installed at `/usr/local/bin/codex` for all container users.

Run `codex` as your normal development user and sign in after the container starts. Do not bake credentials into the container image. Features do not change container privileges or Codex sandbox settings; sandbox availability depends on the host and container configuration.

The feature version and Codex version are separate. An upstream upgrade requires updating the pinned release and both checksums, then releasing a new Feature version.
