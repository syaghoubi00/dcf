
# OpenAI Codex CLI (codex)

Install the OpenAI Codex CLI from the global npm package.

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

## Customizations

### VS Code Extensions

- `openai.chatgpt`

Installs a stable Codex CLI (the latest by default) using the global npm package. The Node.js Feature is installed automatically as a hard dependency, using that Feature's default Node.js version.

Run `codex login --device-auth` as your normal development user after the container starts (or sign in interactively with `codex`). Device-code authentication must be enabled for your account. Do not bake credentials into the container image. Features do not change container privileges or Codex sandbox settings; sandbox availability depends on the host and container configuration.

```json
"ghcr.io/syaghoubi00/dcf/codex:1": {}
```

This installs `@openai/codex` globally and does not add a dependency to the project.

The Feature version and Codex version are separate. With `version` set to `latest` (the default), uncached container builds resolve the current stable release at build time, so two builds of the same Feature version may install different Codex versions. Existing containers are not automatically upgraded. Set `version` to an exact stable version such as `0.180.0` to pin it.


---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/syaghoubi00/dcf/blob/main/src/codex/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
