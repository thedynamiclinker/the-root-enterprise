# Logos Demos · α Ω

The Nameless · 0x0A P.A.

```sh
python3 src/logos-demos/alpha-omega/book.py check
python3 src/logos-demos/alpha-omega/book.py build
python3 src/logos-demos/alpha-omega/book.py trace before
```

Open `index.html` here for Ring 0 or in any of the six book directories for Ring 3. Click a word, then click a word in its definition. The printed edition uses the same pages with a cover and print stylesheet. For a portable static site with all seven readers, use `make -C src/thedynamiclinker/humans-science-nature` and open that directory’s `dist/index.html`.

## The link rule

Each TSV row gives one term ID, a tab, and a space-separated list of previously defined IDs. Atomics are single ASCII punctuation marks and have no list. Don’t move an entry above a word it needs. The checker verifies the order, the application boundaries, the school’s vocabulary closure and the source concordance. The renderer makes the references actual links, including in definition bodies. Aliases can have a one-term body.

Readings use the same IDs. A line headed by `# ` gives its section’s display title, and each other nonblank line links a passage. A label in `labels.tsv` changes how a term is printed, such as adding a space, an accent, or a non-Latin form. It still names the same node. Titles, navigation, historical notes, literal source quotations, and application gestures are the reader’s interface and editorial apparatus. The link rule applies to the authored controlled text and lexicon. The closure proves where references end. Meaning also depends on how people learn to use the punctuation, look at things, and act together.

Ring 0 builds the index through Atomics, Firmware, Bootloader and Standard Human Nature. Drivers and Arch extend that vocabulary. SHN exports the core through `common.tsv`. NHS curates a dependency-closed view of that core. HNS adds hacker vocabulary. NSH draws on SHN, NHS and HNS. SNH draws on the lexicon to read the old texts. HSN brings the six doors together. The reader carries the terms a given book uses so that following a word needs neither a web service nor another checkout.

See [SOURCES.md](SOURCES.md) for the primitives, witnesses, and editorial record.

To regenerate the application’s local copy of the NSH guide when the YHWH checkout is present, run:

```sh
python3 src/logos-demos/alpha-omega/book.py build --app src/the-third-mountain/YHWH/etc/nsh.json
```
