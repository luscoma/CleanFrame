# CleanFrame

## About this fork (read first)

This is Alex Lusco's fork of [nthnclrk/CleanFrame](https://github.com/nthnclrk/CleanFrame), customised for one Samsung S95D (an OLED, not a Frame). Where this section and the upstream text below disagree, this section wins.

**Branches**

- `main` is an untouched copy of upstream releases. Never commit to it.
- `s95d-home` holds all our changes. Work here, or on a branch that merges back into it.
- We don't send changes upstream. Don't open pull requests or issues there.

**What we changed.** Keep these when merging:

- Identity `LuscoHome1.Home`, package `LuscoHome1`, in `app/config.xml` and as `SELF` in `app/device.js`. The installed app's saved settings and the TV's Home button depend on it, so it never changes.
- Our app list and order: `PRIMARY_APPS` in `app/main.js`, `IDS` in `app/device.js`.
- Live TV (`source.tv`), launched through `FrameDevice.watch`. HDMI uses upstream's inputs (`hdmi-N`).
- `migrateInput` in `app/main.js`, which converts `source.hdmiN` items saved by our 0.7.0 build.
- A Dashboard control (`util.dash`) that opens the owner's dashboard app. There is no Art Mode control. `FrameDevice.art` stays in `app/device.js`, unused, to keep merges small.
- YouTube TV and Live TV icons, with their entries in `app/assets/icons/metrics.js`.
- `scripts/build-buildbox.sh`, `scripts/use-chromium.mjs` and this section.
- Tests adapted to our identity and app list, plus the `Fork:` section in `scripts/check-browser.mjs`.

Keep edits to upstream files small. Prefer a new file or a self-contained block over reworking upstream code.

**Taking an upstream release.** Here `origin` is upstream and `fork` is `luscoma/CleanFrame`; check with `git remote -v`.

1. `git fetch origin --tags`, then read `RELEASE_NOTES.md` at the new tag.
2. Fast-forward `main` to the release tag and push it to `fork`. If it doesn't fast-forward, stop and ask.
3. Merge `main` into `s95d-home`. Don't rebase or force-push.
4. If upstream now does something we built ourselves, prefer upstream's version and migrate saved settings.
5. Run every check below, look at a screenshot of each layout, then commit and push.

A failing upstream test often just has upstream's app names or identity written into it. Run the same test on `main` before deciding.

**Checks.** `pnpm` comes from Corepack (`corepack pnpm ...` if it isn't on the PATH). Without Google Chrome installed, preload `scripts/use-chromium.mjs` to use Playwright's Chromium:

```sh
pnpm check
python3 -B scripts/test-tools.py
node --import ./scripts/use-chromium.mjs scripts/check-browser.mjs
node --import ./scripts/use-chromium.mjs scripts/check-performance.mjs
python3 scripts/check-public.py
```

**Building and the TV**

- `scripts/build-buildbox.sh` packages and signs `dist/Home.wgt`. It only works on the owner's build machine, which holds the certificate. An update must use the same author certificate, or the saved settings are lost.
- Ask the owner before installing, launching or restarting anything on the TV, and don't turn the TV on unasked. Afterwards, have them check the Home button, Live TV, an HDMI input, Dashboard and the saved layout.
- Changing what the TV's Home button opens is a separate task with its own approval. Our S95D version of that helper isn't in this repo.
- This repo is public. Keep addresses, device identifiers, tokens and home details out of code, tests, docs and commit messages.

## Upstream instructions

`app/` is the current packaged UI. Read `docs/development.md` and `docs/interaction-behaviour.md` before app changes. For a new contributor or a separate TV installation, also read `docs/for-agents.md`.

Use simple HTML, CSS and ES5-compatible JavaScript for the TV. Node tooling can use modern JavaScript. Preserve remote focus/navigation, preference migrations and cached rendering. Read `docs/assets.md` before changing images, glass geometry or icon sizing; keep live blur and pixel analysis off the TV animation path.

Run `pnpm check` for app changes and `pnpm check:tools` for signing or validation-tool changes. For interaction changes, run the browser preview and `CLEANFRAME_PUBLIC_FONTS=1 pnpm check:browser`; public contributors must not need proprietary fonts. Run `pnpm check:public` and `pnpm export:public` before preparing a public download. Follow `CONTRIBUTING.md` and retain third-party notices.

Browser/repository tasks do not authorise device access. Read `docs/tv-status.md` before compatibility claims and `docs/agent-tv-setup-guide.md` before a new TV setup. An explicit device task is required even for queries that stage a helper. Announce any installation, app launch or restart; confirm visible results with the owner. Treat native Home/startup writes as a separate task with explicit authority and an exact-value recovery baseline.

On the maintainer's TV, preserve the stable package/application identity, author certificate and existing native Home assignment. For an independent user's signed build, create their own SDK-generated identity and certificates, then select them in ignored `.local/signing.json` using `signing.example.json`; read the signing section in `docs/development.md`. The generated manifest and install/launch tools use that identity; the runtime reads its own ID. Keep the source identity guards intact. Native Home targets and firmware guards need separate review and authority. The TV tools and native helper retain reference-machine assumptions; they are not an unattended installer.

Keep proprietary fonts, signing keys, passwords, device identifiers, addresses, SDKs, recovery values and generated packages in ignored `.local/` or `dist/`. Never commit paid font binaries or publish a private-font widget. Public-code licensing does not replace the terms in `THIRD_PARTY_NOTICES.md`.

On Nathan's Mac, use `~/.local/bin/gh-for-repo` for GitHub CLI work. On another machine, use the contributor's own authenticated GitHub account. Preserve shared or uncommitted work. Use reversible deletion; never reset, force-push or rewrite history without explicit authority. Publication/visibility changes require a separate instruction.
