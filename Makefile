.DEFAULT_GOAL := get-root

.PHONY: all get-root status pull add commit push websites
all: get-root

get-root:
	@bin/get-root

status pull add commit push websites:
	@bin/get-root $@
