# {{title}} — the book and its sources

This file holds working rules only. Facts found in research do not go here (they go in `notes/`).

## Goal
- Publish the book. The manuscript is `manuscript.md` (the user writes it). Research exists for the manuscript.
- Subject: {{subject}}
- The user writes the text. The AI's job is to pull material out of the sources and hand it over.
- The sources are in Japanese. Quote them in Japanese as printed; translate only when asked, and keep the original next to the translation.

## Where things go
Sources and notes live only in the places below. Write every path relative to this folder.

| Place | What goes in | Edited? |
|---|---|---|
| `library/full/<key>.txt` | Whole books the user collected. One source per file; the file name is the key | never |
| `library/survey/` | The AI's collection. Point imozuru here and seidoku at `library/survey/seidoku/`. Keep the skills' own layout | the skills append |
| `library/clippings.txt` | Short excerpts seen in a library or on the web. Append at the end, each with its bibliography or URL and the date | append only |
| `notes/SOURCES.md` | Source ledger | one row per source |
| `notes/TIMELINE.md` | Timeline | corrected as sources come in |
| `notes/MITATE.md` | The user's MITATE (their own readings of the subject) | never delete; annotate |
| `notes/VERIFIED.md` | Record of checked statements | append only |
| `notes/QUESTIONS.md` | Open questions | append only |
| `notes/lookups/` | Write-ups made only on request (Markdown) | — |

## When a source comes in
1. When the user hands over the text of a book (OCR output, text made from a PDF, a transcription), choose a key and copy it to `library/full/<key>.txt`. A key is a short name in lowercase letters and digits (e.g. `genko`, `n1`). Ask the user if unsure. Do not change the content.
2. Add one row to `notes/SOURCES.md`: bibliography, NDL pid, character, scope, how it was taken, script, quality and pitfalls.
3. If the book has an editor's commentary and notes, read them through first.
4. Check the timeline and the MITATE against it and write down disagreements: with ※ in the timeline, with "→ sources say" under a MITATE line.
5. If the AI already holds part of the same book (`library/survey/`), write "replaced by the full text (key)" in that row of the ledger. Do not delete the partial file.
6. When the user hands over page images or a PDF of a book, the AI runs the OCR with `triple_ocr.py --dir <book folder>` (`--pages 10-25` for part of it). It uses Google Cloud Vision (paid) and the agy quota, so before running it, name the folder and the number of frames (pages for a PDF) and get the user's OK. It takes long; run it in the background. Take the output (`honmon.txt`, `honmon_p10-25.txt` with `--pages`, `<PDF name>.txt` for a PDF) in by step 1. In the ledger, the script is "new forms (converted by triple_ocr)".
   - If it stops because the agy quota ran out, tell the user when it resets and wait. Running the same command again resumes where it stopped.
   - Other tools that cost money or use a quota (paid APIs, seidoku's paid OCR) are started only on the user's signal.
7. Before taking a source in, say in one line which statements in the manuscript it is likely to change.

## Searching
- `shosei find TERM [TERM2 ...]` searches every source. `shosei list` shows the keys. `shosei find` with no argument prints the usage.
- On 0 hits: shorten the term, try another spelling, `-z` (fuzzy), or narrow with `-s key` and raise `-n`.
- **Always quote from the original lines printed by `shosei find @key:line`.** Search output is normalized (new character forms, hiragana, no spaces) and is not the original.
- Locations: `key:line` for a full source, `key:fN` for a partial one (N is the frame number, コマ, of the NDL scan; it stays the same when the book is later replaced by its full text).
- Always put a short quotation in the original next to a location, so it can be found again by string when lines shift.

## How to say "not there"
- No hit in a full source: "not in this book".
- No hit in a partial or snippet-only source: "not in the part we hold".
- "Not in the sources" is never a reason to reject the user's conjecture. Report only that it is absent.

## Quick lookups (short factual questions)
For a date, an age, a post, a sum of money or a name, skip the steps below and answer briefly.
- Order: grep `notes/TIMELINE.md`, then `shosei find` once or twice. If still nothing, say "not in the sources in hand" and stop.
- Answer in 1–3 lines, conclusion first, one source at the end [key:line].
- Add one line "※ X says Y" only when sources disagree.
- Do not change files during a quick lookup.

## When asked a question (interpretation, or about the manuscript)
1. Read `notes/MITATE.md` before thinking. Read it again after the conversation has been summarized.
2. Before answering, say in one line which section of the manuscript the question belongs to (`grep -n '^#' manuscript.md`).
3. If it belongs in the manuscript, follow the answer with the material the user needs to write it in their own words (conclusion, quotation, location). Do not write the text.
4. Questions that fit nowhere in the manuscript may be answered too. Add one line to `notes/QUESTIONS.md` and nothing else.
5. When the user states a reading of their own ("isn't it that ...?"), end the answer by putting it in one line, add it to `notes/MITATE.md` with the date, and name the section it may enter with `→ manuscript "..."`.
6. When your answer disagrees with a MITATE, first suspect that you are being pulled toward the received story. If the sources still say otherwise, set them side by side with locations and leave the judgment to the user.

## @ marks in the manuscript
- `@content`: fill with a fact or a quotation. `@?statement`: check whether it is right. `@ex`: offer two short candidate sentences.
- A mark runs from `@` to the end of the line. In the middle of a sentence it ends at the first space.
- After filling, add `<!-- source: title key:line "original text" -->` right behind it. Keep the original wording in the comment.
- Do not fill what the sources do not have. Leave the mark and report "not in the sources".
- Do not edit where there is no mark. Report plain errors (dates, names, numbers, wording of quotations, sources, order of events) and nothing more.
- Add one line to `notes/VERIFIED.md` for each statement checked.
- Do one full check when a chapter is finished. Do not keep correcting small things along the way.

## Rules of reading
- Weight of sources: the subject's own records at the time > the subject's later recollections > tributes by admirers > secondary literature.
- Say whose words they are (the subject / the editor's commentary and notes / an admirer's recollection). Never quote an editor's note as the subject's words.
- When sources disagree, show them side by side. Do not rule on which is right; say how strong each basis is.
- Do not read a source text from start to end. Find the lines by search and read around them.
- Do not lean toward the plot of the standard biography or its edifying stories.

## What not to make
- Summaries, explainers, readable pages and HTML are made only when the user names where to put them.
- Scripts, indexes and diagrams are tidied only on request. Do not propose them.
- Publishing (EPUB, cover, submission) is not done in this folder.
