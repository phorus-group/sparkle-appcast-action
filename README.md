# sparkle-appcast-action

[![GitHub license](https://img.shields.io/badge/license-Apache%20License%202.0-blue.svg?style=flat)](https://www.apache.org/licenses/LICENSE-2.0)

GitHub Action that writes the Sparkle appcast of a Mac application, with each update signed by the
EdDSA key of the feed.

---

## Table of contents

- [What this action does](#what-this-action-does)
- [Usage](#usage)
- [Inputs](#inputs)
- [Building and contributing](#building-and-contributing)

---

## What this action does

- Downloads the Sparkle release of `sparkle-version` and stops when its SHA-256 differs from
  `sparkle-sha256`.
- Runs `generate_appcast` on `archives-directory` with the private key on standard input. The key
  is never written to a file.
- Writes the number of entries and of signed enclosures to the step summary.

`generate_appcast` signs an update only when the `SUPublicEDKey` in the application's `Info.plist`
belongs to the private key. An application built without it gets an appcast entry with no
signature, and Sparkle refuses that update.

## Usage

```yaml
- uses: phorus-group/sparkle-appcast-action@main
  with:
    archives-directory: dist
    download-url-prefix: https://github.com/${{ github.repository }}/releases/download/${{ github.event.release.tag_name }}/
    private-key: ${{ secrets.SPARKLE_PRIVATE_KEY }}
```

## Inputs

| Input | Default | What it sets |
|---|---|---|
| `archives-directory` | | Directory with the update archives, where `appcast.xml` is written |
| `download-url-prefix` | | URL the archives are downloaded from |
| `private-key` | | EdDSA private key of the feed |
| `sparkle-version` | The release in `action.yml` | Sparkle release |
| `sparkle-sha256` | The SHA-256 of that release's archive | Expected SHA-256 of the release archive |

## Building and contributing

`tests/run.sh` makes a fixture application and a new key, writes its appcast and checks the
signature.

## Authors and acknowledgment

Developed and maintained by the [Phorus Group](https://phorus.group) team.
