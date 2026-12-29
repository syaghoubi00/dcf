
# OpenTofu (opentofu)

Install the OpenTofu CLI (tofu) from the official releases, with signature and checksum verification.

## Example Usage

```json
"features": {
    "ghcr.io/syaghoubi00/dcf/opentofu:1": {}
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | OpenTofu version to install: 'latest' or an exact stable version such as '1.9.0'. | string | latest |

Installs the OpenTofu CLI from the [official GitHub releases](https://github.com/opentofu/opentofu/releases). The installer checks the GPG signature of the release checksum file against the pinned OpenTofu key fingerprint, then checks the archive's SHA-256 digest.

Supports Debian/Ubuntu-based Linux images on AMD64 and ARM64. The executable is installed at `/usr/local/bin/tofu` for all container users.

The `version` option accepts `latest` (the default) or an exact stable version. Pre-releases are not supported. With `latest`, the version is resolved when the image is built, so uncached builds may install different versions.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/syaghoubi00/dcf/blob/main/src/opentofu/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
