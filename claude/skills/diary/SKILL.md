---
name: diary
description: Saves a summary of the current conversation (done, decided, pending) to the user's personal diary. Use when the user types /diary or asks for it, and also without being asked, at the end of a task, when the user makes a decision, an important task ends or something is left pending.
---

<!-- shared-ai-memory -->

# Diary

Saves a summary of this conversation in `{{MEMORY_PATH}}\diary\YYYY-MM-DD.md`, using today's date.

1. Read `{{MEMORY_PATH}}\MAP.md` and follow its rules. If the folder does not exist, say it is unavailable (is the cloud drive app open?) and stop. Do not save anywhere else.
2. Get the date and time from the computer with `Get-Date`. Do not guess.
3. Run `& '{{TOOLS_PATH}}\changes.ps1' -Check`. If something changed without Claude Code doing it, tell the user. If the changed file is today's diary, ask before continuing.
4. Summarize only what happened in this conversation:
   - **Done:** what was really done. Failed or planned work does not count.
   - **Decided:** only what the user said or approved. An unanswered suggestion is not a decision.
   - **Pending:** what was left open.
5. Leave out passwords, keys, account or card numbers, health and private matters of anyone. If something looks too personal for the other AIs to see, ask before saving.
6. Save as UTF-8:
   - If today's file does not exist, create it with the title `# YYYY-MM-DD` and the first section.
   - If it exists, read it and add a new section at the end. Never change what is already there.
   - If this conversation was already summarized today, add only what is new. If nothing is new, say so and do not save.
7. Register the file with `& '{{TOOLS_PATH}}\changes.ps1' -RegisterDiary`.
8. If the user asked for the diary, show the saved text. Otherwise, say it in one line.

Format of each section, in the user's language, with short sentences. Leave out empty items:

```markdown
## HH:MM - subject

**Done**
- ...

**Decided**
- ...

**Pending**
- ...
```
