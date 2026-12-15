# gh-action-semver

Extracts a semantic version from a branch or tag name. Uses Nushell, installed via
[gha-setup-nushell](https://github.com/goodenoughforproduction/gha-setup-nushell) (Ubuntu runners).

```yaml
- uses: goodenoughforproduction/gh-action-semver@main
  id: semver
  with:
    source: tag        # 'branch' or 'tag' (required)
    # value: v1.2.3    # optional, defaults to github.ref_name
- run: echo "${{ steps.semver.outputs.version }}"
```

- `tag`: the whole name must be a semver, with optional `v` prefix (`v1.2.3-rc.1`).
- `branch`: each `/`-separated segment is checked, last first (`release/v1.2.3`).
- Outputs: `version`, `major`, `minor`, `patch`, `prerelease`, `build`.
- Fails if `source` is invalid or no version is found.
