Installs the OpenTofu CLI from the [official GitHub releases](https://github.com/opentofu/opentofu/releases). The installer checks the GPG signature of the release checksum file against the pinned OpenTofu key fingerprint, then checks the archive's SHA-256 digest.

Supports Debian/Ubuntu-based Linux images on AMD64 and ARM64. The executable is installed at `/usr/local/bin/tofu` for all container users.

The `version` option accepts `latest` (the default) or an exact stable version. Pre-releases are not supported. With `latest`, the version is resolved when the image is built, so uncached builds may install different versions.
