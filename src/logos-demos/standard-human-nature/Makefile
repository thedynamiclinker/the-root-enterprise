PYTHON ?= python3
PORT ?= 8431
BIND ?= 127.0.0.1
OPEN ?= xdg-open
READER = PYTHON="$(PYTHON)" ./bin/book

.PHONY: all website book pdf open-pdf ebook dict check serve
all: website

website book ebook dict check:
	$(READER) $@

pdf: book

open-pdf: pdf
	$(OPEN) build/standard-human-nature.pdf

serve: website
	$(PYTHON) -m http.server "$(PORT)" --bind "$(BIND)" --directory dist
