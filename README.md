# gha-semver

Extracts a semantic version from a branch or tag name. Uses Nushell, installed via
[gha-setup-nushell](https://github.com/goodenoughforproduction/gha-setup-nushell) (Ubuntu runners).

```yaml
- uses: goodenoughforproduction/gha-semver@main
  id: semver
  with:
    source: tag        # 'branch' or 'tag' (required)
    # value: v1.2.3    # optional, defaults to github.ref_name
- run: echo "${{ steps.semver.outputs.version }}"
```

- `tag`: the whole name must be a semver, with optional `v` prefix (`v1.2.3-rc.1`).
- `branch`: each `/`-separated segment is checked, last first (`release/v1.2.3`).
- Outputs: `version` (keeps the `v` prefix if present), `unprefixed_version` (never has the `v`), `major`, `minor`, `patch`, `prerelease`, `build`.
- Fails if `source` is invalid or no version is found.

## Outputs

| Output               | Description                                        |
| -------------------- | -------------------------------------------------- |
| `version`            | Full version, keeps the `v` prefix if present      |
| `unprefixed_version` | Full version, never has the `v` prefix             |
| `major`              | Major number                                       |
| `minor`              | Minor number                                       |
| `patch`              | Patch number                                       |
| `prerelease`         | Pre-release identifier, empty if none              |
| `build`              | Build metadata, empty if none                      |

## Examples

| Source   | Value                         | `version`               | `unprefixed_version`   | `major` | `minor` | `patch` | `prerelease` | `build`   |
| -------- | ----------------------------- | ----------------------- | ---------------------- | ------- | ------- | ------- | ------------ | --------- |
| `tag`    | `v1.2.3`                      | `v1.2.3`                | `1.2.3`                | `1`     | `2`     | `3`     |              |           |
| `tag`    | `1.2.3`                       | `1.2.3`                 | `1.2.3`                | `1`     | `2`     | `3`     |              |           |
| `tag`    | `v1.2.3-rc.1`                 | `v1.2.3-rc.1`           | `1.2.3-rc.1`           | `1`     | `2`     | `3`     | `rc.1`       |           |
| `tag`    | `v1.2.3+build.5`              | `v1.2.3+build.5`        | `1.2.3+build.5`        | `1`     | `2`     | `3`     |              | `build.5` |
| `tag`    | `v1.2.3-rc.1+build.5`         | `v1.2.3-rc.1+build.5`   | `1.2.3-rc.1+build.5`   | `1`     | `2`     | `3`     | `rc.1`       | `build.5` |
| `tag`    | `refs/tags/v2.0.0`            | `v2.0.0`                | `2.0.0`                | `2`     | `0`     | `0`     |              |           |
| `branch` | `release/v1.2.3`              | `v1.2.3`                | `1.2.3`                | `1`     | `2`     | `3`     |              |           |
| `branch` | `release/1.4.0-beta.2`        | `1.4.0-beta.2`          | `1.4.0-beta.2`         | `1`     | `4`     | `0`     | `beta.2`     |           |
| `branch` | `refs/heads/hotfix/v0.9.1`    | `v0.9.1`                | `0.9.1`                | `0`     | `9`     | `1`     |              |           |

Using the outputs in a workflow:

```yaml
- uses: goodenoughforproduction/gha-semver@main
  id: semver
  with:
    source: tag
- run: |
    echo "Tag:        ${{ steps.semver.outputs.version }}"
    echo "Package:    ${{ steps.semver.outputs.unprefixed_version }}"
    echo "Major line: ${{ steps.semver.outputs.major }}.x"
```
