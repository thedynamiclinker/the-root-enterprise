# Workspace

`src/` holds independent project checkouts and is ignored by the root
repository. Use `gits -C src -l` to discover repositories and `makes -C src -l`
to discover Makefiles. Search from each checkout to use that project's ignore
rules.

Update each Root enterprise org's profile catalog when repos are added or
refactors change their purpose. List private repos in member profiles.
