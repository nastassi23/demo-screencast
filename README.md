# Demo Screencast

Records an animated HTML demo into a smooth 60 fps MP4 frame by frame, gives chapter timecodes and checks the file, for Vimeo, YouTube, Workspace, Sostav or social posts.

Private repository for the team. Skill instructions are in English; Russian is kept where it shapes Russian output (sample copy, trigger phrases, exact Notion and UI names).

## Install

### Claude Code: clone and link (recommended)

```bash
git clone https://github.com/nastassi23/demo-screencast.git ~/.claude/skill-repos/demo-screencast
ln -s ~/.claude/skill-repos/demo-screencast/skills/demo-screencast ~/.claude/skills/demo-screencast
```

Update: `git -C ~/.claude/skill-repos/demo-screencast pull`. The skill is called `demo-screencast`.

### Claude Code: plugin

```text
/plugin marketplace add nastassi23/demo-screencast
/plugin install demo-screencast@demo-screencast
```

Needs GitHub access to this private repo (`gh auth login`). The skill then shows up as `demo-screencast:demo-screencast`.

### Claude.ai and Claude Desktop

Zip the folder `skills/demo-screencast` and upload it in Settings → Capabilities → Skills.

## Use

Ask in your own words; the skill triggers on requests like:

- «запиши скринкаст»
- «сделай видео из демо»
- «таймкоды для видео»

Or call it directly: `/demo-screencast`.

## Requirements

- Node.js with Playwright or Chrome
- ffmpeg

## Works with

- `case-demo`
- `case-syndication`
- `stageshow`

## Files

```
skills/demo-screencast/
  references/
    haiku-cases-2026-11.md
  scripts/
    chapters.py
    encode.swift
    grab.swift
    record.mjs
  SKILL.md
```

`SKILL.md` is the entry point: Claude reads it when the skill triggers and opens the other files only when a step needs them.

## Changes

See `CHANGELOG.md`. Change the skill through a pull request; keep rules in the file and section they belong to, not in a log.

## License

Proprietary. Internal use by the team only; do not redistribute.
