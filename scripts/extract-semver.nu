#!/usr/bin/env nu

# Extracts a semantic version (https://semver.org) from a branch or tag name
# and writes it to $GITHUB_OUTPUT.
#
# Inputs are read from environment variables (never interpolated into a shell
# command line), set by action.yaml:
#   SEMVER_SOURCE  "branch" or "tag"
#   SEMVER_VALUE   the branch or tag name

# Official semver.org regular expression, anchored, with an optional "v" prefix.
def semver-pattern []: nothing -> string {
    '^v?(?P<major>0|[1-9]\d*)\.(?P<minor>0|[1-9]\d*)\.(?P<patch>0|[1-9]\d*)(?:-(?P<prerelease>(?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*)(?:\.(?:0|[1-9]\d*|\d*[a-zA-Z-][0-9a-zA-Z-]*))*))?(?:\+(?P<build>[0-9a-zA-Z-]+(?:\.[0-9a-zA-Z-]+)*))?$'
}

# Fails unless `source` is exactly "branch" or "tag".
def validate-source [source: string]: nothing -> nothing {
    if $source not-in ["branch" "tag"] {
        error make --unspanned {
            msg: $"Invalid source '($source)': must be 'branch' or 'tag'."
        }
    }
}

# Strips an optional refs/heads/ or refs/tags/ prefix from a full git ref.
def strip-ref-prefix [value: string]: nothing -> string {
    $value | str replace --regex '^refs/(heads|tags)/' ''
}

# Returns the candidate strings that may hold a version.
# - tag:    the whole name (e.g. "v1.2.3")
# - branch: each "/"-separated segment, last first (e.g. "release/v1.2.3")
def candidates [source: string, value: string]: nothing -> list<string> {
    match $source {
        "tag" => [$value]
        "branch" => ($value | split row "/" | reverse)
    }
}

# Parses one candidate string. Returns a record with the version parts,
# or null when the candidate is not a valid semantic version.
def parse-semver [candidate: string]: nothing -> any {
    let matches = $candidate | parse --regex (semver-pattern)
    if ($matches | is-empty) {
        return null
    }
    let m = $matches | first
    {
        version: $candidate
        unprefixed_version: ($candidate | str replace --regex '^v' '')
        major: $m.major
        minor: $m.minor
        patch: $m.patch
        prerelease: $m.prerelease
        build: $m.build
    }
}

# Returns the first valid semver found for the given source and value,
# or fails with a descriptive error.
def extract-semver [source: string, value: string]: nothing -> record {
    let name = strip-ref-prefix $value
    let found = candidates $source $name
        | each { |c| parse-semver $c }
        | compact
    if ($found | is-empty) {
        error make --unspanned {
            msg: $"No semantic version found in ($source) name '($name)'."
        }
    }
    $found | first
}

# Appends the record's fields as `key=value` lines to the file at $GITHUB_OUTPUT,
# or prints them when run outside GitHub Actions.
def write-outputs [result: record]: nothing -> nothing {
    let lines = $result | transpose key value | each { |r| $"($r.key)=($r.value)" }
    match ($env.GITHUB_OUTPUT? | default "") {
        "" => { $lines | str join "\n" | print }
        $file => { ($lines | str join "\n") + "\n" | save --append $file }
    }
}

def main []: nothing -> nothing {
    let source = $env.SEMVER_SOURCE? | default ""
    let value = $env.SEMVER_VALUE? | default ""
    validate-source $source
    if ($value | is-empty) {
        error make --unspanned { msg: $"No ($source) name provided." }
    }
    write-outputs (extract-semver $source $value)
}
