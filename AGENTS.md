# Workspace

`src/` holds independent project checkouts and is ignored by the root
repository. Use `gits -C src -l` to discover repositories and `makes -C src -l`
to discover Makefiles. Search from each checkout to use that project's ignore
rules.
