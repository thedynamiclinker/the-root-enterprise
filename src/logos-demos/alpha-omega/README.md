# Logos Demos · α Ω

The Nameless · 0x0A P.A.

| Target | Output |
| --- | --- |
| `make website` | `dist/index.html` |
| `make book` | `build/alpha-omega.pdf` |
| `make ebook` | `build/alpha-omega.epub` |
| `make dict` | `etc/dict/` |
| `make check` | Validate term definitions and reading references |

All targets use this checkout's files. The site and dictionary need Python 3.9 or newer and Make. The ebook uses Pandoc for source notes. The PDF also uses LuaLaTeX with the packages in `src/print.tex`, Libertinus Serif and Sans, DejaVu Sans and Sans Mono, and the Noto CJK, Hebrew and Emoji fonts used by the edition.

Edit the linked reading in `etc/reading.txt`. Add each definition as a term ID, a tab and space-separated IDs that are already defined. Labels in `etc/labels.tsv` control the printed form. Headings and source apparatus carry editorial and navigation text. The reading and definitions are checked against the edition's vocabulary.

Open the generated `etc/dict` as a folder root in YHWH. Each extensionless note has one definition. The wiki links use the actual filenames, with aliases for display. Plain lowercase IDs keep their names. IDs containing punctuation or other nonportable characters use an underscore followed by the UTF-8 hexadecimal form. For example, the less-than mark lives in `_3c`.

Alpha Omega also uses Noto Sans Arabic, Coptic, Runic, Old Italic, Imperial Aramaic, Phoenician and Egyptian Hieroglyphs.

The alphabet and language layers, concordance, and three source witnesses live in `etc`. The source archive includes every original Big LD Dict text. The PDF attaches the complete archive. The EPUB includes each witness in a readable appendix. The website offers the source texts and concordance together.

The Alpha Omega `src` directory is the canonical shared builder. In the multi-repo workspace, `make sync` refreshes the shared build tools and imported vocabulary in all six companions. Commit those snapshots with a changed edition when publishing its source. Each companion can then rebuild from its own checkout.

Use `./bin/book trace before` to print the ordered definitions behind a single term.
