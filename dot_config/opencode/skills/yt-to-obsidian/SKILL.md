---
name: yt-to-obsidian
description: Fetches YouTube transcripts and generates Obsidian-ready markdown notes with metadata. Use when the user provides a YouTube URL and wants a summary or a detailed note in their Obsidian vault.
---

# YouTube to Obsidian (Syllabus-Aligned Protocol)

## Overview
This skill transforms technical lectures into exhaustive, syllabus-aligned Obsidian notes. It enforces a strict organizational hierarchy and a "Perfect Naming" convention to ensure professional-grade vault structure for GATE preparation.

## The Syllabus-First Workflow

1. **Path Configuration**:
   - **Syllabus Root**: `/home/soul/04_Backups/0_Sync/Obsidian/Obsidian-Vault/Research/GATE/Syllabus/`
   - **Notes Root**: `/home/soul/04_Backups/0_Sync/Obsidian/Obsidian-Vault/Research/GATE/Notes/`

2. **Organization Strategy**:
   - **Step 1: Identify Topic**: Check the `Syllabus/` directory to match the video content to a syllabus file (e.g., `Discrete_Mathematics.md`).
   - **Step 2: Create Module Folder**: Create a sub-folder in `Notes/` named exactly after the syllabus file (e.g., `Notes/Discrete_Mathematics/`).
   - **Step 3: Perfect File Name**: Generate a name using this pattern: `[Subj_Code]_[Part]_[Specific_Topic_Focus].md`.
     - *Example*: `DM_Logic_P1_Propositions_Connectives_Classification.md`

3. **Synthesis Requirements (Recall & Reference)**:
   - **Zero-Loss Reconstruction**: Chronological, no omissions, rigorous LaTeX.
   - **Reference Section**: MUST add a `## 📚 References` section at the end with:
     - The YouTube URL.
     - Timestamps for key moments.
     - Related Syllabus link.

4. **Perfect Naming Criteria**:
   - Use underscores instead of spaces.
   - CamelCase for technical terms.
   - Include the "Part" number if it's a series.
   - Avoid generic names like "Summary.md".

5. **Validation**: Every note must live in its syllabus-specific folder and follow the naming standard perfectly.
