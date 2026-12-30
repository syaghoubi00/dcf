
# OpenAI Codex CLI (codex)

Install the OpenAI Codex CLI using the global npm package by default, or the checksum-verified native Linux release.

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
| installMethod | Installation method: use the global @openai/codex npm package when npm is available, otherwise fall back to the checksum-verified native installer; set 'native' to force the native installer. | string | npm |

Installs a stable Codex CLI (the latest by default) using the global npm package when npm is available. On images without npm, it falls back to the checksum-verified native release installer. Set `installMethod` to `native` to force the native installer.

Supports Debian/Ubuntu-based Linux images on AMD64 and ARM64. The complete native package (including its helper binaries and resources) is installed under `/usr/local/lib/codex`, with `/usr/local/bin/codex` on PATH for all container users.

Run `codex login --device-auth` as your normal development user after the container starts (or sign in interactively with `codex`). Device-code authentication must be enabled for your account. Do not bake credentials into the container image. Features do not change container privileges or Codex sandbox settings; sandbox availability depends on the host and container configuration.

On Codespaces or other container hosts that block unprivileged Linux user namespaces, use the global npm installation path if the image already includes Node.js and npm:

```json
"ghcr.io/syaghoubi00/dcf/codex:1": {
    "installMethod": "npm"
}
```

This installs `@openai/codex` globally and does not add a dependency to the project. Images without npm automatically use the native installer; use `installMethod: "native"` to make that choice explicit.

The Feature version and Codex version are separate. With `version` set to `latest` (the default), uncached container builds resolve the current stable release at build time, so two builds of the same Feature version may install different Codex versions. Existing containers are not automatically upgraded. Set `version` to an exact stable version such as `0.180.0` to pin it. The selected release must publish a native package archive; the Feature does not fall back to the incomplete single-binary archive. If a GitHub request fails, the installer tries OpenAI's release service for both latest and pinned versions. Some older releases are only available from GitHub. An archive retry uses the same version and SHA-256 digest.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/syaghoubi00/dcf/blob/main/src/codex/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
