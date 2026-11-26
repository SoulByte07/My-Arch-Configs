---
name: linkedin-post
description: Generate LinkedIn post content
---


# Skill: Generate LinkedIn Project-Sharing Posts

## When to use
User asks to create a LinkedIn post about a project they built, a technical achievement, or a learning experience.

## Tone & Style
- Human, authentic, not corporate or marketing-speak
- Conversational but not slangy
- First-person narrative
- Concise: readable on mobile, get to the point fast
- No emojis

## Narrative Structure (mandatory)
Follow this 5-section arc in every post. Each section is a **bold header** followed by bullet points.

1. **The ambitious start** — "I set out to build X." State the project in one sentence.
   - Why you built it
   - What problem it solves
2. **The failures** — What broke immediately.
   - Specific technical problems (compile errors, design flaws, serialization bugs)
   - Emotional honesty: "I wondered if I'd jumped into something I couldn't finish"
   - Build fails, confusion, frustration
3. **The learning** — How you fixed it.
   - Small wins: .gitignore, passing test, green build
   - Reading error messages instead of fighting them
   - Following a plan one file at a time
4. **The success** — What works now.
   - Brief technical summary (1–2 sentences)
   - Concrete result: "It reads JSON config, diffs against state, plans and applies"
   - Humility: "Nothing revolutionary — but I learned more than any tutorial taught me"
5. **Call to action**
   - Exactly: `Check the project → github.com/SoulByte07/<repo-name>`

## Constraints
- Prefer **bullet points** over flowing paragraphs — they scan better on mobile
- Dont use any headers
- Total length: ~100-150 words
- Be specific about technologies (Java, Python, Gradle, etc.) and real problems (typos, serialization bugs, build errors)
- End with hashtags: `#<relevant language>`, `#<project-type>`, #<project name> ,#<realted tags> — 5–7 tags max
- Include at least one specific technical detail (class name, error type, tool) to sound credible
- Never say "I'm excited to share" or "I'm proud to announce" — let the story speak
- Never oversell: "This isn't groundbreaking" or "Nothing revolutionary" keeps it grounded

## Formatting
- Sections separated by blank lines
- Bullet points (dash `•`) under each section
- `Check the project → https://...` on its own line before hashtags
- Hashtags on the final line, space-separated, no commas
