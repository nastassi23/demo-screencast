---
name: demo-screencast
description: Records an animated HTML product demo (a Stageshow / case-demo tour, any browser animation with step marks) into a smooth 60 fps MP4 for Vimeo, YouTube, Workspace, Sostav or social posts, frame by frame in slowed time so the result never stutters, whatever the machine's speed. Also gives chapter timecodes for the video description and checks the finished file. Use when asked «запиши скринкаст», «сделай видео из демо», «MP4 из анимации», «видео для Vimeo/YouTube из кейса», «гифка плохого качества, сделай видео», «перезапиши видео, дёргается», «таймкоды для видео», or when a case or post needs a video of a live demo, even if the word screencast isn't used.
---

# HTML demo → 60 fps MP4

`<skill-dir>` below is this skill's folder (the base directory shown when the skill loads).

**What you deliver:** one MP4 per demo (one full loop, 2560×1600 by default, H.264), chapter timecodes for its description, and a short check report. The user uploads big files themselves: Claude in Chrome can attach files only up to 10 MB, the videos are 35–70 MB. Publishing them is the `case-syndication` skill.

Worked example with real settings, sizes and the one stutter we fixed: `references/haiku-cases-2026-11.md`.

## How it works

`scripts/record.mjs` opens the demo in headless Chrome (Playwright from the `stageshow` skill), slows every timer and CSS/Web animation by a factor `slow` (`window.__stageshow.slow` + CDP `Animation.setPlaybackRate`), and screenshots frame after frame with stage timestamps until the demo loops back to its first step. `scripts/encode.swift` resamples those frames to a constant fps and writes H.264 with AVFoundation (no ffmpeg needed). Because time is slowed, each screenshot costs only a fraction of a stage frame, so the video is smooth even for heavy pages.

## Requirements

- macOS with `swiftc` (Xcode command line tools), Google Chrome, Node and `playwright-core` in `~/.claude/skills/stageshow/node_modules` (override with `STAGESHOW_DIR`).
- The demo sets a step mark on its stage root (`data-mark`, Stageshow's `s.mark('<step>')`), reads `window.__stageshow.slow` for its timers, and plays in a loop (`play: "loop"`). Stageshow demos built with `case-demo` do all three. Another demo: add a `data-mark` attribute that changes per step and returns to the first value when the loop restarts.

## Steps

1. **Check the demo.** Open it once in the browser pane: the language and data are final, nothing overflows at 1280×800, the loop returns to step one. A video is hard to patch later, so fix the demo first.
2. **Pick `slow`.** Default 10. Heavy effects (backdrop-filter blur, big shadows, many layers) need more: 24–32.
3. **Record in the background**, keep the Mac awake and on mains power (a sleeping or flat laptop kills the run), frames outside any repo:
   ```bash
   caffeinate -i node <skill-dir>/scripts/record.mjs <demo.html> <scratch>/frames-<name> 10 1280x800 2 200
   ```
   It prints `frames N, stage sec S, avg step ms A`. **Smoothness rule:** `A` must be ≤ 16.7 for 60 fps (≤ 33 for 30). If it is higher, re-record with `slow × A / 16`. One loop at slow 10 takes about 10 × its length in real time (a 60 s demo ≈ 10–15 min; slow 32 ≈ 35 min). Use `run_in_background` and wait for the notification; don't poll.
4. **Encode.** Compile once, then run:
   ```bash
   swiftc -O <skill-dir>/scripts/encode.swift -o <scratch>/encode
   <scratch>/encode <scratch>/frames-<name> <out>/<name>.mp4 60 30000000
   ```
   30 Mbit/s at 2560×1600 gives sharp UI text; 60 s ≈ 35–45 MB.
5. **Check the file.** Duration matches the loop, size is sane, and frames at 3–4 chapter times look right (`swift scripts/grab.swift <mp4> <sec> <png>`, then open the PNGs). Look for half-drawn transitions, a cursor over a label, cut-off text. The end must join the start.
6. **Chapters.** `python3 scripts/chapters.py <frames>/index.json [labels.tsv]` gives `m:ss <mark>` lines. Rename marks to plain Russian/English step names in a `labels.tsv`, the same wording as the case's steps. Put them into the video description draft.
7. **Deliver.** Paths, durations, sizes, chapters. Offer `case-syndication` for Vimeo and the platforms. Delete the frame folders after the user accepts the videos (they are gigabytes).

## Pitfalls

- A jerky video always means `avg step ms` was too high: raise `slow`, don't lower the fps.
- Record only the final language and data: a re-record costs another 10–35 minutes.
- Fictional people everywhere: a demo built from a real, logged-in product shows foreign (non-Russian) fictional names for everyone, the logged-in admin and their email included; a Russian-UI demo of a fictional case gets Russian/CIS fictional names. Check before recording (see `case-demo`, Rules).
- GIF is only on explicit request (`case-demo` describes GIF export); otherwise MP4.
