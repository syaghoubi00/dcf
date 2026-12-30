# Dev Container Features

## Codex CLI

Install the native OpenAI Codex CLI (latest stable release at build time, checksum-verified, no Node.js runtime) on AMD64 or ARM64 Debian/Ubuntu-based images:

```json
{
    "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
    "features": {
        "ghcr.io/syaghoubi00/dcf/codex:1": {}
    }
}
```

The reference becomes available after the Feature is published and the GHCR package is public. Run `codex` in the container to sign in. See [installation notes](src/codex/NOTES.md).

## OpenTofu

Install the [OpenTofu](https://opentofu.org/) CLI (signature and checksum-verified) on AMD64 or ARM64 Debian/Ubuntu-based images:

```json
{
    "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
    "features": {
        "ghcr.io/syaghoubi00/dcf/opentofu:1": {
            "version": "latest"
        }
    }
}
```

The reference becomes available after the Feature is published and the GHCR package is public. See [installation notes](src/opentofu/NOTES.md).

## Publishing

Run the [release workflow](.github/workflows/release.yaml) on `main` to publish the Features and collection metadata to GHCR. Update the version in each changed Feature's `devcontainer-feature.json` before releasing. Set package visibility to public for anonymous pulls.

Enable **Allow GitHub Actions to create and approve pull requests** under **Settings → Actions → General → Workflow permissions**. The workflow generates `src/<feature>/README.md` from each feature's metadata and any `NOTES.md` in the same directory. When the generated documentation changes, the workflow pushes a branch and opens a pull request.
