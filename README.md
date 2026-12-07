# OpenCode Free Quota (Omarchy bar widget)

An Omarchy shell bar widget that shows a **local estimate** of how many free OpenCode model requests you've used in the current quota period.

> **Not official / not accurate as “remaining messages”.** OpenCode does not publish a free-tier remaining-messages counter. The Console Activity page does not show free-model usage, and the inference API only reveals the reset time when you actually hit the limit (`429 FreeUsageLimitError` + `retry-after`). This widget reads your *local* OpenCode database and counts successful assistant steps on the `opencode` provider since the last known reset boundary.

## What it shows

- **Used**: number of successful `assistant` steps recorded locally for `providerID=opencode` in the current period.
- **Resets**: the next reset time (learned from the last recorded free-limit hit; before any hit is recorded it falls back to local midnight as a guess).
- **Remaining**: shown only if you set an assumed cap (`OC_FREE_CAP`).

It **cannot** see usage from other devices/profiles, and it cannot know the real cap. An "assistant step" is one model request (tool-heavy agent loops consume steps quickly).

## Install

```bash
omarchy plugin add https://github.com/ddoma76/omarchy-opencode-quota.git --enable
```

Or manually:

```bash
git clone https://github.com/ddoma76/omarchy-opencode-quota.git ~/.config/omarchy/plugins/ddoma.opencode-quota
omarchy-shell shell rescanPlugins
omarchy plugin enable ddoma.opencode-quota --section right
```

## Usage

- Hover the widget for the tooltip (used / reset / caveats).
- Click to open the full summary in a floating terminal.
- Middle-click to refresh.

Command line (bundled script):

```bash
~/.config/omarchy/plugins/ddoma.opencode-quota/oc-free
~/.config/omarchy/plugins/ddoma.opencode-quota/oc-free --json
OC_FREE_CAP=260 ~/.config/omarchy/plugins/ddoma.opencode-quota/oc-free
```

`OC_FREE_CAP` is only an assumed cap for a rough “~left” display; the real limit is not published.

## How it works

Reads the local OpenCode session DB at `~/.local/share/opencode/opencode.db` (read-only):

- counts `session_message` rows where `type='assistant'`, `model.providerID='opencode'`, and no error, since the current period start;
- learns the period boundary from the last `provider.free-limit` error's `retryAfterMs` (reset = hit time + retryAfter).

No network access. No credentials.

## License

MIT
