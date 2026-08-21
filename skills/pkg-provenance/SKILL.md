---
name: pkg-provenance
description: Audit where an installed package actually came from and whether that chain is authenticated — resolving the binary, identifying the package manager, tracing every hop from vendor to disk, and reporting it as provenance tables with PASS/GAP/RISK verdicts. Use when the user asks "how was X installed", "where did X come from", "is X safe", "audit package X", "check provenance of X", or names a mirror/supply-chain concern.
---

## Package Provenance

Trace an installed package from the vendor's source to the bytes on disk, and
report which links in that chain are authenticated.

Always report as tables (see **Output format**). Never as prose paragraphs.

## Core principle: host ≠ publisher

The question "is it from the official source?" needs **two** columns, because
the answer is often *both yes and no*. Example: Homebrew's `gh` bottle is served
from `ghcr.io` (GitHub-hosted infrastructure) but published by **Homebrew CI**,
which rebuilt it from GitHub's source tarball. The `cli/cli` maintainers never
touched those bytes.

- **Host** — who serves the bytes
- **Publisher** — who produced and signed them

A single "source" column lets you write "github.com ✅" while concealing that a
third party compiled the binary. Always split them.

## Verdict legend

Use these four verdicts, and keep GAP and RISK strictly distinct. Collapsing
them is what makes security tooling get ignored.

| Verdict  | Meaning |
|----------|---------|
| **PASS** | A guarantee exists and it verified |
| **GAP**  | No guarantee exists at this layer — ecosystem limitation, not a failure |
| **RISK** | A guarantee exists and it **failed**, or the publisher is not who it should be |
| **N/A**  | Layer does not apply |

Ad-hoc code signing on a Homebrew bottle is a GAP. A checksum mismatch is a RISK.

## Guardrail — before reading any local file into context - very important!

Before `cat`, `open`, or otherwise printing the contents of ANY local file
as part of this skill, check its resolved path against these rules:

ALLOW — only these path shapes may be read automatically:
  */Cellar/*/INSTALL_RECEIPT.json
  */Caskroom/*/*.json
  ~/Library/Caches/Homebrew/api/*.jws.json
  (add other package-manager bookkeeping paths here as stages are added)

DENY — never read these, even if reached through a symlink or resolved
path, without explicit user confirmation first:
  .env, .netrc, .npmrc, .pypirc, .git-credentials
  .aws/*, .ssh/*, .gnupg/*
  *.pem, *.key, *credential*, *token*, *secret*, *password*
  any file inside Keychain or a browser's profile/user-data directory

If a resolved path matches DENY, or matches neither list, STOP. State the
path and ask the user for explicit permission before printing its
contents into context. Default to NOT reading when uncertain.

# Code to execute

## Stage 1 — Resolve the binary

```bash
which -a <name>              # ALL hits, not just the first
ls -la "$(which <name>)"     # shows the symlink and its immediate target
readlink -f "$(which <name>)"  # resolves the FULL chain to the real path
<name> --version
```

**Multiple hits in `which -a` is itself a finding** — shadowing means the binary
you audit may not be the one the shell runs. Report it.

Audit the **installed** version, not the latest available. Managers report
`installed → available`; do not confuse the two. If the user names a version,
verify it against disk before accepting it.

## Stage 2 — Identify the manager

Match the resolved real path:

| Path pattern | Manager |
|--------------|---------|
| `/opt/homebrew/Cellar/…`, `/usr/local/Cellar/…` | Homebrew |
| `/opt/homebrew/Caskroom/…` | Homebrew Cask |
| `/nix/store/…` | Nix |
| `/opt/local/…` | MacPorts |
| `~/.cargo/bin/…` | cargo |
| `~/go/bin/…` | go install |
| `~/.local/pipx/…`, site-packages | pipx / pip |
| `/usr/bin/…`, `/System/…` | Apple system (SIP-protected, immutable) |
| `/Applications/*.app` | Cask or manual drag-install |
| none of the above | **Manual install — treat as RISK until proven otherwise** |

## Stage 3 — Trace the chain, per manager

### Homebrew

```bash
# Install receipt — the authoritative local record
case "<cellar>/INSTALL_RECEIPT.json" in
  */Cellar/*/INSTALL_RECEIPT.json) : ;;
  *) echo "BLOCKED by guardrail: path does not match ALLOW list" >&2; exit 1 ;;
esac
cat <cellar>/INSTALL_RECEIPT.json | python3 -m json.tool

# Formula: declared source URL + sha256, tap, bottle info
brew info --json=v2 <name> | python3 -c '
import json,sys
f = json.load(sys.stdin)["formulae"][0]
s = f["urls"]["stable"]
print("tap:      ", f["tap"])
print("url:      ", s["url"])
print("checksum: ", s.get("checksum") or "(none — bottle-only formula)")
b = f.get("bottle", {}).get("stable")
if b:
    print("bottle:   ", b["root_url"])
    for plat, meta in b["files"].items():
        print("   ", plat, meta["sha256"])
'

# Taps — third-party taps are the main risk surface
brew tap

# Mirror-redirection check: BOTH must be unset for a stock chain.
# Checked individually via printenv — never pipe the full environment
# through a filter. A filter is one loosened regex away from dumping
# every secret in the shell (e.g. HOMEBREW_GITHUB_API_TOKEN); printenv
# on a named variable can only ever reveal that one name.
for v in HOMEBREW_API_DOMAIN HOMEBREW_BOTTLE_DOMAIN; do
  if printenv "$v" >/dev/null 2>&1; then
    echo "$v is set (redirect in effect): $(printenv "$v")"
  else
    echo "$v is unset (stock)"
  fi
done
```

Receipt fields that matter:

| Field | Reads as |
|-------|----------|
| `poured_from_bottle` | `true` = prebuilt binary downloaded; `false` = compiled locally |
| `loaded_from_api` | `true` = resolved via signed JSON index |
| `source.tap` | `homebrew/core` = official; anything else = elevated trust |
| `changed_files` | **`[]` = no tampering since install**; non-empty = RISK |
| `runtime_dependencies` | drives the component table |
| `installed_on_request` | direct install vs pulled in as a dependency |

Index signature — decode the JWS protected header:

```bash
python3 -c "
import json, os, base64
p = os.path.expanduser('~/Library/Caches/Homebrew/api/formula.jws.json')
assert p.endswith('/Library/Caches/Homebrew/api/formula.jws.json'), 'BLOCKED by guardrail: unexpected path'
sig = json.load(open(p))['signatures'][0]
h = sig['protected']
print('protected:', base64.urlsafe_b64decode(h + '=' * (-len(h) % 4)).decode())
print('header:   ', sig['header'])
"
```

Expected: `protected: {"alg":"PS512","b64":false,"crit":["b64"]}` and
`header: {'kid': 'homebrew-1'}`.

`PS512` = RSA-PSS SHA-512, verified against a public key bundled in the client.

Note **where `kid` lives**: in the *unprotected* `header`, not the signed
`protected` one. It is an untrusted hint about which key to use, not an
authenticated claim — only `protected` is covered by the signature. Do not
report `kid` as evidence of anything.

Third-party taps are **plain git repos with no JWS signing** — always a GAP on
the index hop, even when the org is legitimate. Check the remote:

```bash
git -C /opt/homebrew/Library/Taps/<org>/homebrew-<tap> remote -v
```

### Other managers

- **Nix** — `nix path-info --sigs <path>`. Strongest story: per-path binary-cache signatures.
- **cargo / go install** — **no signing exists at all.** Report GAP, never PASS.
  Do not describe an unsigned ecosystem as "authenticated."
- **pip / pipx** — check whether the index was PyPI or a private mirror.
- **Cask / manual** — `codesign` + notarization actually matter here, unlike bottles.

## Stage 3.5 — Independent artifact verification

Stage 3 recovers what the manager **claims** the artifact should hash to. That
claim and the artifact come from the same source: a tampered tap would declare
a bad `sha256` and ship a matching bad tarball, and every check so far would
pass. Breaking that circularity requires a hash obtained from a **different
repository than the one that served the formula**.

This is hop 3 of Table 2 — where "not from the vendor" actually surfaces.

Run as one block. The parentheses scope every variable to a subshell, so
nothing persists in the interactive session.

```bash
(
  set -u                       # unset variable = immediate error, not empty string
  NAME=<name>                  # e.g. supabase
  REPO=<owner/repo>            # e.g. supabase/cli
  TAG=<tag>                    # e.g. v2.114.0

  URL=$(brew info --json=v2 "$NAME" | python3 -c \
    'import json,sys; print(json.load(sys.stdin)["formulae"][0]["urls"]["stable"]["url"])')
  ART=$(basename "$URL")
  : "${ART:?could not resolve artifact — is $NAME installed from a tap?}"
  echo "artifact: $ART"

  echo "--- 3. formula claims ---"
  brew info --json=v2 "$NAME" | python3 -c \
    'import json,sys; print(json.load(sys.stdin)["formulae"][0]["urls"]["stable"]["checksum"])'

  echo "--- 4. on disk ---"
  HIT=$(find "$(brew --cache)/downloads" -name "*--${ART}" 2>/dev/null | head -1)
  [ -n "$HIT" ] && shasum -a 256 "$HIT" || echo "not cached (brew cleanup ran)"

  echo "--- 5. upstream ---"
  curl -sLf "https://github.com/$REPO/releases/download/$TAG/checksums.txt" \
    | grep "$ART" || echo "no match — list real asset names first (see below)"
)
```

All three printed hashes must be identical.

If step 5 prints no match, the manifest is named something else. List the real
assets **unauthenticated** — this is public metadata and needs no credentials:

```bash
curl -sL "https://api.github.com/repos/<owner/repo>/releases/tags/<tag>" \
  | python3 -c 'import json,sys; [print(a["name"]) for a in json.load(sys.stdin)["assets"]]'
```

### Verdicts

| Outcome | Verdict |
|---------|---------|
| Upstream manifest exists and matches steps 3 + 4 | **PASS** on hop 3 |
| Vendor publishes no checksum manifest | **GAP** — state that only the manager's own claim was verifiable |
| Any mismatch | **RISK** — stop, do not run the binary |

### Caveats

- **Never guess the manifest filename.** GoReleaser's default is bare
  `checksums.txt`, but `<pkg>_<version>_checksums.txt` and `SHA256SUMS` all
  occur. A wrong guess 404s; with -f curl exits with no output rather than
  printing an error page, so the result is indistinguishable from 'file exists
  but this platform isn't listed.' Confirm with curl -sIL <url> | grep -i '^HTTP'."
- **Empty cache is not a failure.** `brew cleanup` clears
  `~/Library/Caches/Homebrew/downloads/`. Step 4 reports this rather than
  erroring. Re-downloading with `brew fetch --force <name>` restores it — note
  that this is the one command in this stage that **writes to disk** (~tens of
  MB to the cache; it does not install, relink, or touch the Cellar).
- **Send no credentials.** Every command here is anonymous. An integrity audit
  should not require authentication, and using a token to read public metadata
  needlessly widens what a wrong hostname would expose. Prefer the
  unauthenticated `api.github.com` call over `gh`; fall back to
  `gh release view <tag> --repo <owner/repo> --json assets --jq '.assets[].name'`
  only when anonymous rate limits (60 req/hr per IP) bite or the repo is private.
- **A matching manifest is not a vendor signature.** `checksums.txt` is plain
  text over HTTPS; the trust root is the vendor's control of their GitHub org,
  not an offline key. It rules out tap-only tampering — the realistic threat —
  not org compromise. `gh attestation verify --repo <owner/repo> <binary>` is
  the stronger check and **does** require auth; "no attestation found" is a
  GAP, not a RISK.

## Stage 4 — Tamper and integrity checks

```bash
codesign -dv --verbose=4 <binary>   # signature type
spctl -a -vv -t install <binary>    # Gatekeeper
xattr -l <binary>                   # quarantine flag
otool -L <binary>                   # unexpected non-system dylibs
```

### Benign-findings allowlist — do NOT flag these

Every one of these is normal. Flagging them trains the user to ignore the tool.

| Finding | Why it is fine |
|---|---|
| `spctl: rejected` on a Homebrew bottle | Bottles are ad-hoc/linker-signed, never Developer-ID notarized. Homebrew's trust model is JWS + SHA-256, not Apple notarization |
| `Signature=adhoc`, `flags=0x20002(adhoc,linker-signed)` | Same as above |
| No `com.apple.quarantine` xattr | Homebrew downloads via curl, not a browser; Gatekeeper only enforces on quarantined files |
| `com.apple.provenance` xattr present | Applied broadly by macOS 14+ to executed binaries. It is not a download marker and says nothing about origin |
| `built_on` OS newer than the local machine | That is Homebrew's CI builder, not this machine |
| Empty `~/Library/Caches/Homebrew/downloads/` | `brew cleanup` removed it. Say the checksum could not be **re-verified**; do not call it a failure. `brew fetch --force <name>` restores it and Stage 3.5 can still run |

When the bottle cache is gone, the remaining tamper evidence is
`changed_files: []`. Report that honestly rather than implying a fresh
checksum verification happened.

## Stage 5 — Staleness

```bash
brew outdated
```

Unlike every other command in this skill, `brew outdated` **refreshes the
Homebrew API index over the network and writes it to the cache** (`==>
Downloading Homebrew API data`). Harmless, but say so if the user asked for a
read-only audit.

Prioritise above ordinary CLI tools:

1. **TLS roots** — `ca-certificates`, `openssl@3` (underpin trust for everything else)
2. **Credential holders** — `gh`, `git`, `aws`, `kubectl`, `docker`

Do **not** assert specific CVEs unless verified. "Eight months stale and holds
an OAuth token" is a legitimate reason to upgrade; inventing vulnerability IDs
is not.

# Results

## Output format

### Table 1 — Identity

| Field | Value |
|---|---|
| Package | |
| Installed version | |
| Available version | |
| Real path | |
| Invoked path | (note shadowing) |
| Manager | |
| Vendor | |
| Install date | |

### Table 2 — Provenance chain (the core table)

One row per hop, vendor → disk:

| # | Hop | Host / namespace | Publisher | Canonical? | Verified by | Verdict |
|---|---|---|---|---|---|---|
| 1 | Upstream source | | | | | |
| 2 | Index / metadata | | | | | |
| 3 | Binary artifact | | | | | |
| 4 | On-disk tree | | | | | |

Hop 3 is where "not from the vendor" usually surfaces. When a manager rebuilds
upstream source, say so explicitly: no reproducible-build attestation links the
artifact to the source, so the build infrastructure is a **separate trusted
party**.

### Table 3 — Components (when they exist)

Tier to avoid exploding into hundreds of rows:

| Tier | What | Treatment |
|---|---|---|
| 1 | Manager-declared runtime deps | **Own full chain table each** |
| 2 | Build-only deps | One row, noted as not shipped |
| 3 | Vendored / static (Go modules, crates, npm bundles) | **One summary row** — trust delegated to upstream's build, not independently verifiable → GAP |
| 4 | Dynamically linked system libs | One summary row from `otool -L` |

An empty Tier 1 is a result worth stating: the package pulls in no separately
trusted runtime packages.

## Reporting rules

- Correct version mistakes **up front**, before the audit, if the user names a
  version that does not match disk.
- State plainly which layer is unsigned rather than implying coverage. Never
  report "authenticated" for an ecosystem that has no authentication.
- Distinguish "verified" from "could not re-verify."
- End with what is actually worth acting on — not a restatement of the tables.
