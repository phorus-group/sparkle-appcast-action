# sparkle-appcast-action

[![GitHub license](https://img.shields.io/badge/license-Apache%20License%202.0-blue.svg?style=flat)](https://www.apache.org/licenses/LICENSE-2.0)

GitHub Action that writes the Sparkle appcast of a Mac application, with each update signed by the
EdDSA key of the feed.

---

## Table of contents

- [Usage](#usage)
- [Inputs](#inputs)
- [Building and contributing](#building-and-contributing)

---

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

Run the tests with `tests/run.sh`.

## Authors and acknowledgment

Developed and maintained by the [Phorus Group](https://phorus.group) team.
