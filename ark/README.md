# ιχ

```sh
make
```

The bootable image is in `result/iso/`. Ark clones the `ark` branch of
[wnixpkgs](https://github.com/yhwhs-sacred-landfill/wnixpkgs/tree/ark) into
`src/nixpkgs` on the first run. `make pull` updates the checkouts under `src`
using `bin/gits`. The Nixpkgs checkout also has an `upstream` remote for
bringing NixOS changes into the fork. When advancing the fork for a release,
run `nix flake update nixpkgs --flake path:./template` before building the
image to update the installed configuration's pin.

Boot the ISO, connect to the network, and prepare and mount the target
filesystems as in the [NixOS manual](https://nixos.org/manual/nixos/stable/).
Then run `sudo ix-install`. The installer detects the hardware, opens
`configuration.nix` in an editor, and asks before installing. On a UEFI
machine, mount the EFI system partition at `/mnt/boot`.

After reboot, sign in and run `cd ~/ix`. The edited configuration, detected
hardware, and overlays are in that Git repo. Edit `configuration.nix` and
run `make` to switch to the new system. Use `make check` to evaluate it first.

`nix shell ix#YHWH` exposes YHWH on the ISO or the installed system. Use
`root-repos.logos-demos.sudocode` in the package list to install the Book of
Roots source tree. Add personal recipes to `~/ix/overlay/default.nix`.
