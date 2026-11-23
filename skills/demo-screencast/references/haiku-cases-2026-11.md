# Worked example: three Haiku case videos (12–13.11.2026)

Why: the Workspace case covers were low-quality GIFs, so the demos were recorded as real video.

| Video | Demo (the case page's own demo) | slow | Length | Size | Note |
|---|---|---|---|---|---|
| haiku-kopilot.mp4 | `page/demo.html` of the sales-copilot case folder | 10 | 62 s | 36 MB | light theme, 7 steps |
| haiku-telegram.mp4 | `page/demo.html` of the telegram-digests case folder | 10 | 76 s | 68 MB | dark, 9 steps |
| haiku-parser.mp4 | `page/demo.html` of the pr-parser case folder | 32 | 59 s | 43 MB | first take at slow 10 stuttered: glass blur background, ~15 fps effective; re-recorded at 32, ~35 min |

All: viewport 1280×800, DPR 2 → 2560×1600, 60 fps, 30 Mbit/s. Output: one `haiku-screencasts/` folder for the three MP4s, with the texts and chapter timecodes in `vimeo-texts.md` next to them.

What happened around it:
- The laptop battery ran down during the Parser re-record; the run was restarted under `caffeinate` on power (now SKILL.md step 3).
- Upload: Claude in Chrome's file upload caps at 10 MB, so the user dragged the 3 files into Vimeo; titles, descriptions, rating, category, permissions and the showcase were filled by Claude (see `case-syndication`).
- Published: vimeo.com/1246565156 (Копилот), /1246565158 (Telegram), /1246565155 (Парсер), showcase vimeo.com/showcase/12496477; then used as the header video of the Workspace cases and the Sostav post.
