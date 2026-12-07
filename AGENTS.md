# Workspace

`src/` holds independent project checkouts and is ignored by the root
repository. Use `gits -C src -l` to discover repositories and `makes -C src -l`
to discover Makefiles. Search from each checkout to use that project's ignore
rules.

After completing a `NEXT-*` prompt, move it to
`var/log/YYYYMMDD-<original-name>` using the completion date.

Update each Root enterprise org's profile catalog when repos are added or
refactors change their purpose. List private repos in member profiles.

## YHWH desktop reminders

Letter a separate copy of the clean desktop wallpaper for YHWH reminders.
Check the active display's wallpaper scaling and the live Conky window before
placing text. On Turing, use the dark space to Conky's left and leave about
40 screen pixels or more between them. Keep the desktop icons and panel clear.
Save the reminder in `~/src/nix/etc/wallpapers/` and apply it with `make` from
`~/src/nix`.
