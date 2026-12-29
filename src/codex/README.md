
# OpenAI Codex CLI (codex)

Install the OpenAI Codex CLI using a stable native Linux release.

## Example Usage

```json
"features": {
    "ghcr.io/syaghoubi00/dcf/codex:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Codex CLI version to install: 'latest' or an exact stable version such as '0.180.0'. | string | latest |

Installs a stable Codex CLI (the latest by default) from the [official GitHub releases](https://github.com/openai/codex/releases). The installer verifies the archive against the SHA-256 digest published in the selected release metadata and fails if the digest is missing or does not match. No Node.js runtime is required.

Supports Debian/Ubuntu-based Linux images on AMD64 and ARM64. The complete native package (including its helper binaries and resources) is installed under `/usr/local/lib/codex`, with `/usr/local/bin/codex` on PATH for all container users.

Run `codex login --device-auth` as your normal development user after the container starts (or sign in interactively with `codex`). Device-code authentication must be enabled for your account. Do not bake credentials into the container image. Features do not change container privileges or Codex sandbox settings; sandbox availability depends on the host and container configuration.

The Feature version and Codex version are separate. With `version` set to `latest` (the default), uncached container builds resolve the current stable release at build time, so two builds of the same Feature version may install different Codex versions. Existing containers are not automatically upgraded. Set `version` to an exact stable version such as `0.180.0` to pin it. The selected release must publish a native package archive; the Feature does not fall back to the incomplete single-binary archive. If a GitHub request fails, the installer tries OpenAI's release service for both latest and pinned versions. Some older releases are only available from GitHub. An archive retry uses the same version and SHA-256 digest.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/syaghoubi00/dcf/blob/main/src/codex/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
