# webstep

A local GUI agent loop: **plan → act → verify**. One goal, one window, a loop of
VLM decisions. The planner, the actor and the verifier are models on the host's
llama-swap fleet, and screenshots never leave the machine.

```bash
webstep run --goal "open Contacts, select Alex, add album Rumours" \
    --app-id vivaldi-stable --title Roster
```

Several files or a whole folder go in one run:

```bash
webstep run --goal "send these tracks to Saved Messages" \
    --app-id org.telegram.desktop --allow-send \
    --dir "/home/neg/music/Paysage·d'Hiver-⟨1x9⟩-Schattengang"
```

Every picker the loop opens is filled from that queue in order; the actor only
clicks the attach control and, when the queue is empty, sends.

Other subcommands: `webstep batch ...` (the same queue with fixed coordinates),
`webstep shot --app-id ... --title ...` (capture one window for debugging).

## Roles and models

All three are overridable per run (`--plan-model`, `--act-model`,
`--check-model`):

| Role     | Default                   | Sees                        |
| -------- | ------------------------- | --------------------------- |
| planner  | `qwen3.8-27b-abliterated` | text only: goal → ≤5 steps  |
| actor    | `gui-owl-4b`              | the screenshot, picks ONE action |
| verifier | `vision`                  | checks progress every `--verify-every` steps (default 3) |

The actor returns JSON `{thought, action, x, y, text, key, reason}`; `x`/`y` are
normalized to 0–1000 over the screenshot for the Qwen3-VL/Qwen2-VL GUI tier
(`gui-owl`, `holo2`, `ui-tars`). Use `--coord-space absolute` for a model that
answers in screenshot pixels.

## Safety

The loop refuses destructive actions unless `--allow-dangerous` is passed: a
wrong click on "delete" is not recoverable. `--allow-send` is the same gate for
sending messages, and `--deny-region x1,y1,x2,y2` keeps a rectangle of the window
off limits.

## How the window is driven

Capture and input go through **computer-use-linux** (CUL): its screenshot is
downscaled by the actor's `scale`, the metadata carries the physical window size,
and clicks are mapped back to physical pixels (`CLICK_DIVISOR` in the script is
the calibration for the 2x screen). `activate_window` before every step keeps the
target focused when another window — or another agent — steals it.

File pickers are driven through the GTK/Qt chooser: `ctrl+L` opens the location
bar and the path is pasted with `wl-copy`, because the music tree has Unicode
names (`·`, `⟨⟩`, `'`) that `ydotool` cannot map.

## Artifacts

Every run writes to `--log` (default `/tmp/webstep-<stamp>/`): `shot-NN.png`,
`step-NN.json` and `run.json`, so a failed trajectory can be replayed and the
prompt improved. `batch` runs land in `/tmp/webstep-batch-<stamp>/`.

## Host requirements

- `llama-swap` answering at `http://127.0.0.1:9292` (override with `LLMCTL_URL`)
  with the three model aliases above loaded or loadable.
- `computer-use-linux` on `PATH` (override with `CUL_BIN`).
- `hyprctl` for the monitor scale; `wl-copy` for pasted paths. Both are used when
  the session has them.

The CLI is stdlib-only Python; the Nix wrapper puts `python3` and `wl-clipboard`
in `PATH` and leaves the rest to the session.

## Build and test

```bash
nix build .#default
nix flake check -L
```

## Install

The host flake consumes this repository as an input and calls `package.nix`
directly, so there is no overlay or module to import here:

```nix
webstep = final.callPackage (inputs.webstep + "/package.nix") { };
```

## License

MIT — see [LICENSE](LICENSE).
