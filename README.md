# shosei

[日本語](README.ja.md)

A workbench for writing a book from Japanese sources together with an AI agent.

`shosei init` makes a book folder with fixed places for sources and notes, and a `CLAUDE.md` that tells the agent how to work in it. You and the agent put sources in those places; `shosei find` searches all of them at once. The user writes the book. The agent finds, quotes and checks.

The writer reads every source they collect and understands it. They do not need to remember it. shosei is a tool for recalling what was read: finding again where something was and what exactly it said is the work of shosei and the agent. It is not a substitute for reading the sources.

It is for people who work with Japanese-language sources (books from the National Diet Library Digital Collections, OCR text, web articles), including people whose first language is not Japanese. Sources in other languages are out of scope.

## Install

Python 3.11 or later, standard library only.

```sh
git clone <this repository>
ln -s "$PWD/shosei/shosei" ~/.local/bin/shosei   # any directory on your PATH
```

## Use

```sh
shosei init mybook --kind essay --title "Working title" --subject "山本滝之助" "千年村"
cd mybook
```

Add `--lang ja` for Japanese templates and messages. `--kind` is the kind of manuscript; it changes the rules in `CLAUDE.md` (see "Kinds of manuscript" below).

```
mybook/
  CLAUDE.md        working rules for the agent (no facts)
  shosei.toml      title, subject, kind of manuscript, language
  manuscript.md    the manuscript (you write it)
  library/
    full/          whole books you collected: <key>.txt, never edited
    survey/        what the agent collected (wide and shallow)
    clippings.txt  short excerpts you paste in
  notes/
    SOURCES.md     source ledger
    TIMELINE.md    timeline, one event per line with its source
    MITATE.md      your own readings of the subject
    VERIFIED.md    sources of statements in the manuscript, and checks made
    STYLE.md       spelling and notation rules for the manuscript
    QUESTIONS.md   open questions
    lookups/       write-ups made on request
  drafts/          drafts written on request, and notes of things to add
```

Then open the folder with an AI agent (for example Claude Code, driven from Emacs with [zellij-send](https://github.com/ichibeikatura/zellij-send.el)) and work in conversation: hand it a book to file, ask a question, state a reading, leave `@` marks in the manuscript for it to fill.

```sh
shosei list                    # sources and their keys
shosei find 語句 語句2          # all terms close together, in every source
shosei find -z 語句            # fuzzy, for OCR damage and old spellings
shosei find @genko:270         # original lines, to quote from
shosei find @1909-798787:f154  # from frame 154 of a partly fetched book
```

The manuscript carries no comments. The source of each filled `@` mark goes in `notes/VERIFIED.md` as one line: a marker string from the manuscript, `key:line`, and a short quotation in the original. The manuscript stays one file that can be posted to a blog or built into an EPUB as it is. Ask the agent for a longer draft and it writes it in `drafts/`; moving it into the manuscript is the writer's job.

Search ignores the difference between old and new character forms, katakana and hiragana, and line breaks. Each hit says whether the source is held in full, in part, or as snippets only, because "no hit" means something different in each case.

## Kinds of manuscript

The stance above (a tool for recalling) is the same for every kind. What changes is how sources are weighed and what the agent watches for.

| kind | for | how the rules differ |
|---|---|---|
| `essay` (default) | essays and critical portraits built on sources | the subject's own records of the time weigh most; do not lean toward the standard biography or edifying stories |
| `biography` | biographies | as essay, plus: the timeline is the backbone, admirers' anecdotes are checked against records of the time, keep people to compare with |
| `paper` | academic papers | prior research is kept apart in `notes/PRIOR.md`, as what the claims position against; `notes/VERIFIED.md` carries full bibliography |
| `novel` | research for historical fiction | the agent checks period accuracy; differences from history are reported, not treated as errors |

The kind is kept in `shosei.toml`, but its rules are written into `CLAUDE.md` at `init`. To change the kind later, rewrite the "Kind of manuscript" section of `CLAUDE.md`.

`novel` is for research. Check characters and settings for consistency by grepping the manuscript (`shosei find` does not search it).

## From Emacs (extra)

`M-x shosei-init` in `shosei.el` asks for the folder, language, kind of manuscript, working title and subjects, runs `shosei init`, and opens the new folder in dired. Enter subjects one at a time; an empty RET ends the list. The `shosei` script must be on your PATH.

```elisp
(use-package shosei
  :ensure (shosei :url "https://github.com/ichibeikatura/shosei")
  :commands (shosei-init)
  :custom (shosei-default-directory "~/Documents/"))  ; where the folder prompt starts
```

## MITATE

One Japanese word is kept as a term. *Mitate* (見立て) is the writer's own reading of the subject: a judgment formed from the sources and said in conversation, which may become a claim of the book. It is wider than a hypothesis; it can be a hunch, a comparison, or a way of seeing a person. `notes/MITATE.md` is where these are kept. The agent never deletes from it and writes what the sources say underneath each line, starting with `→`. The writer's own additions start with `+`, so the start of a line tells whose words it is. Before thinking, the agent reads only the MITATE and the writer's additions; the source notes grow long, so it reads them only for the MITATE a question touches. The writer decides.

## Scope

shosei stops at the manuscript. Publishing (EPUB, cover) is done with another tool (`kdp_epub`). The only publishing files allowed in the book folder are its `book.toml` (source: `manuscript.md`) and the cover folder `cover/`. Collection is done by the agent's own skills and by OCR with `triple_ocr.py` (the agent runs it after you say OK, since it is paid); shosei only gives their output a place and one search.

The design notes and the history of how this tool came about are in `docs/report.md` (Japanese).
