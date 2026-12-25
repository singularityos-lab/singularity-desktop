# Contributing to Singularity Desktop

Thanks for your interest in contributing! This guide gets you from zero to running
a development build as fast as possible.

---

## Quick Start

```bash
git clone https://github.com/singularityos-lab/singularity-desktop
cd singularity-desktop
make APPS=system
sudo make install
```

See [README.md](README.md) for the other build options. Each component lives in
its own repository, included as a submodule: send changes there.

---

## Branching

| Branch | Purpose |
|--------|---------|
| `main` | Stable, always builds |
| `feat/<name>` | New features |
| `fix/<name>` | Bug fixes |
| `refactor/<name>` | Refactors (no behaviour change) |

Open a PR against `main`. Keep PRs focused - one feature or fix per PR.

---

## Code Style

Language: **Foundation**.

- Format with `foundationc format --write .`
- Handle the early case first and return, instead of `else if` chains
- Widgets used by more than one program go in `libsinty`, app-specific ones stay in the app
- Settings pages are **inline**, never modal dialogs
- Timers keep their ID and are removed when their owner goes away
- Colors, spacing and icons come from the theme, never from constants in an app

System backends without an interface (D-Bus, sysfs, hardware) stay in their own
package, separate from the widgets that show them.

---

## Testing

1. **Check** the package you changed with `foundationc check .`
2. **Run its tests** with `foundation test`
3. **Build and run** it with `make COMPONENTS="<name>"`, then cover the common path and the obvious edge cases

---

## Commit messages

Commits follow Conventional Commits:

```
<type>: <subject>
```

`<type>` is one of `feat`, `fix`, `chore`, `docs`, `build`, `ci`, `refactor`, `perf`, `style`, `test`, `revert`. Keep `<subject>` short, lowercase and in English. An optional scope is allowed: `<type>(<scope>): <subject>`.

When a commit closes an issue, use `<type>[closes #ID]: <issue title>`, for example:

```
fix[closes #2]: Discord doesn't open on Singularity desktop
```

Do not list AI tools as co-authors with `Co-Authored-By`. For AI-assisted
commits, use the `Assisted-by` and `AI-Scope` trailers documented in the
[README](README.md#use-of-generative-ai), including the tool and model version.


## Reporting Bugs

Open a GitHub Issue with:
- OS and compositor version
- Steps to reproduce
- Expected vs actual behaviour
- `journalctl --user -u singularity-desktop -n 100` output

---

## Getting Help

- Open a Discussion on GitHub for questions
- Tag `@singularityos-lab/core` for review requests

## Device- and environment-specific code

Code that exists only because of a specific device, architecture, firmware or environment must be marked on the line above it:

```
DEVICE-FIX(<scope>): <what breaks without this>
```

- `<scope>` is one of: `arm64`, `x86_64`, `uno-q`, `jetson`, `msm`, `nvidia`, `intel`, `amd`, `no-tpm`, `vm`, `u-boot`, `uefi`. A new scope is added to this list in the same pull request that first uses it.
- The text states what fails on that device without the code, not what the code does.
- Use the comment syntax of the file's language.
- This covers driver names, hardware probes, architecture constants, firmware quirks, boot-chain differences and anything gated on a specific environment.
- A pull request that adds or changes such code without the marker is not merged.
- `git grep -n "DEVICE-FIX("` lists every marker in the repository.
