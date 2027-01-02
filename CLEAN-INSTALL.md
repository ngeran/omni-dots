# Clean Install — NixOS on the ASUS X870E-PLUS TUF

Step-by-step: wipe + reinstall NixOS on the new **ASUS X870E-PLUS TUF**
(AMD AM5 / X870E chipset) and restore the full `omni-nix` flake desktop —
Hyprland + Quickshell bar/settings + the Claude/z.ai gateway.

> ⚠️ **Host: this guide is for the DESKTOP — `nixos-btw`** (ASUS X870E-PLUS TUF,
> AMD Ryzen / NVIDIA RTX 5080, `hosts/desktop/`). The flake defines this one host.

> This doc is committed to the repo, so it's on GitHub (`ngeran/omni-dots`) and
> readable from your phone / the live ISO / another machine **after** you wipe.
> Open it there while you install.

---

## Hardware context — what carries over, what changes

| Part | Old board | X870E-PLUS TUF | Flake impact |
|---|---|---|---|
| **CPU** | AMD Ryzen 7 7700X (AM5) | still AM5 (7700X drops in, or newer AM5) | **none** — `nixos-hardware common-cpu-amd` still correct |
| **GPU** | NVIDIA RTX 5080 | unchanged | **none** — `modules/nvidiagpu-compute.nix` still correct |
| **Storage** | (your drives) | same drives / new layout | **regenerate `hardware-configuration.nix`** (new UUIDs) |
| **Wifi/BT** | Realtek RTL8922AE (Wi-Fi 7) | same board | **none** — `rtw89_8922ae` auto-loads at boot; `modules/bluetooth.nix` only sets `btusb` autosuspend=off |
| **Ethernet** | — | Realtek 2.5GbE (RTL8125) | works out of the box |

**Bottom line:** no CPU/GPU module edits needed. Just regenerate the hardware
config, and check wifi after first boot.

---

## §1 — BACK UP FIRST (before wiping). These are NOT in git.

Do this on the **current** system before you wipe anything. The two repos are on
GitHub (restorable), but these are **gitignored / personal** and will be **gone**
after the wipe:

| Back up | From | Why |
|---|---|---|
| **Secrets** | the whole `~/.config/secrets/` directory (as `secrets/` on the stick) | `zai_key` is the one `configure-claude` needs (it writes `~/.claude/settings.json` from it); the others (`nvidia_key`, `context7_key`, `llm_gateway_key`, …) are exported at shell startup or read by hand. **Copy to a USB stick / password manager** — never into a repo. Without `zai_key` Claude Code won't authenticate. |
| **SSH keys** | `~/.ssh/` (private key `id_github`, `config`, `known_hosts`) | Needed to `git clone` your **private** repos on the new box. (Or `ssh-keygen` a new key + add the pubkey to GitHub.) |
| **The two repo dirs** (optional but easiest) | `~/.omni-nix/` and `~/.config/quickshell/` | Copy to USB too → lets you restore **without** network during install. GitHub stays as the fallback. |
| **Third-party skills** | the whole `~/.agents/` directory (as `agents/` on the stick) | 22 skills installed with the skills CLI (`~/.agents/skills/` + `~/.agents/.skill-lock.json`) — not in the flake: the caveman set, `archify`, `find-skills`, the `mattpocock/skills` set. One `cp -r` restores them exactly (§6 step 5); re-installing each source is the fallback. |
| Personal/untracked | `~/` project work, `~/.config/chromium`, shell history, GPG keys | Your call. (Mind the old `~/.config/chromium` leak — never commit browser profiles.) |

**Right before wiping, push both repos** so GitHub has the current state:
```bash
git -C ~/.omni-nix push        # ngeran/omni-dots
git -C ~/.config/quickshell push   # ngeran/velocity
git -C ~/.omni-nix status      # confirm clean
git -C ~/.config/quickshell status
```

## §2 — Know which drive you're wiping

The flake mounts `/mnt/INLAND-500GB` + `/mnt/WD_BLACK-500GB` (both ext4) — if those are
**separate physical drives** from the OS drive, they survive an OS-wipe untouched.
Confirm the OS drive + `/persist` location:
```bash
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT
mount | grep -E '/persist|/mnt/'
```
Note the OS drive (e.g. `/dev/nvme0n1`) — that's the one you'll wipe.

---

## §3 — Boot the NixOS ISO on the X870E

1. Flash a NixOS ISO to a USB (**graphical** GNOME/KDE ISO = easiest, has a
   NetworkManager applet for wifi; **minimal** ISO is fine if you have Ethernet —
   the X870E's 2.5GbE port works out of the box).
2. BIOS on the X870E: **disable Secure Boot** (for the ISO), confirm **UEFI** mode.
3. Boot the USB. Get network up (Ethernet cable, or wifi via the desktop applet).

## §4 — Partition + mount the OS drive

Single-drive EFI layout (adjust `nvme0n1` to your drive; add encryption/mirrors
as needed):
```bash
lsblk                                                       # confirm the OS device, e.g. /dev/nvme0n1
sudo parted /dev/nvme0n1 -- mklabel gpt
sudo parted /dev/nvme0n1 -- mkpart ESP fat32 1MiB 1GiB
sudo parted /dev/nvme0n1 -- set 1 esp on
sudo parted /dev/nvme0n1 -- mkpart primary 1GiB 100%
sudo mkfs.fat -F32 -n ESP /dev/nvme0n1p1
sudo mkfs.ext4 -L nixos   /dev/nvme0n1p2
sudo mount /dev/nvme0n1p2 /mnt
sudo mkdir -p /mnt/boot && sudo mount /dev/nvme0n1p1 /mnt/boot
```

## §5 — Generate hardware config + get the flake + install

```bash
sudo nixos-generate-config --root /mnt     # → /mnt/etc/nixos/hardware-configuration.nix (NEW board's UUIDs/filesystems)
```

Get the flake into its final location and **swap in the new hardware config**
(the committed `hosts/desktop/hardware-configuration.nix` is for the *old* board
— reusing it = won't mount/boot). Restore from your USB backup, or clone:

```bash
# Option A — restore from USB backup (no network needed):
sudo cp -r /run/media/usb/omni-nix  /mnt/home/nikos/.omni-nix
# Option B — clone from GitHub (needs the SSH key on the ISO, or HTTPS + a PAT):
sudo mkdir -p /mnt/home/nikos
sudo git clone git@github.com:ngeran/omni-dots.git /mnt/home/nikos/.omni-nix

# overwrite the committed hardware-configuration.nix with the new board's:
sudo cp /mnt/etc/nixos/hardware-configuration.nix \
        /mnt/home/nikos/.omni-nix/hosts/desktop/hardware-configuration.nix
```

Install (builds the **whole** system — long, ~30–90 min depending on bandwidth):
```bash
sudo nixos-install --root /mnt --flake /mnt/home/nikos/.omni-nix#nixos-btw
# set root + nikos passwords when prompted
sudo reboot
```
(If you changed CPU/GPU (you didn't here), edit `flake.nix`'s `nixosConfigurations.nixos-btw`
imports before `nixos-install` — e.g. `common-cpu-amd`→`common-cpu-intel`. Not needed for AM5→AM5.)

## §6 — First boot: restore + apply + verify

Log in as `nikos`. Then:

```bash
# 1. Restore secrets — the whole directory (zai_key is what the configure-claude
#    activation script turns into ~/.claude/settings.json; the rest is exported
#    at shell startup or read by hand):
mkdir -p ~/.config/secrets
cp -r /run/media/usb/secrets/. ~/.config/secrets/
find ~/.config/secrets -type f -exec chmod 600 {} +

# 2. Restore SSH keys (or ssh-keygen + add new pubkey to GitHub):
cp -r /run/media/usb/.ssh ~/.ssh && chmod 700 ~/.ssh && chmod 600 ~/.ssh/*

# 3. Restore the Quickshell desktop shell:
git clone git@github.com:ngeran/velocity.git ~/.config/quickshell

# 3b. Restore the skills repo (a flake input since 2027-01-02; on the non-Nix
#     machines its install.sh does this job instead):
mkdir -p ~/github/ngeran && git clone git@github.com:ngeran/agent-skills.git ~/github/ngeran/agent-skills

# 4. First full build on the new box (long):
omni-apply   # = sudo nixos-rebuild switch --flake ~/.omni-nix/#nixos-btw

# 5. Restore the third-party skills (not in the flake). The fallback needs the
#    first build's nodejs:
mkdir -p ~/.agents && cp -r /run/media/usb/agents/. ~/.agents/
ls ~/.agents/skills | wc -l    # 22 on 2026-12-29
# Fallback without the backup — one line per source, then `npx skills check`:
#   npx --yes skills add JuliusBrussee/caveman -g -a opencode -y --skill caveman \
#       --skill caveman-commit --skill caveman-compress --skill caveman-help \
#       --skill caveman-review --skill investigate-first --skill lean-build \
#       --skill megacave --skill migration --skill safe-refactor \
#       --skill surgical-patch --skill ultracave
#   npx --yes skills add vercel-labs/skills -g -a opencode -y --skill find-skills
#   npx --yes skills add archify.si -g -a opencode -y --skill archify --skill archify-pr
#   npx --yes skills add mattpocock/skills -g -a opencode -y --skill tdd --skill code-review \
#       --skill diagnosing-bugs --skill grilling --skill grill-me --skill writing-for-agents \
#       --skill codebase-design
```

Then verify (re-login if needed for the desktop to come up):
- **Desktop:** Hyprland + Quickshell bar/settings render.
- **Claude gateway:** `cat ~/.claude/settings.json` shows the token (written by the
  `configure-claude` activation script from `~/.config/secrets/zai_key`). If empty,
  confirm the secret is present + `omni-apply` again.
- **Skills:** `ls ~/.agents/skills | wc -l` → 22 (2026-12-29); the bar's SKILLS tab
  lists them with source `agents`.
- **Theme:** `~/.cache/theme/colors.json` reseeded by activation; bar shows the theme.
- **Data mounts:** `ls /mnt/INLAND-500GB /mnt/WD_BLACK-500GB` (auto-mounted per the flake — only
  if those drives are connected).
- **`/persist`:** the flake bind-mounts nvim state onto `/persist`; old k3s/docker
  state under `/persist/var/lib/...` is no longer needed and can be removed. If a
  boot stalls on a `/persist` mount, `sudo mkdir -p`
  the target dir (see `hosts/desktop/default.nix`) + `omni-apply`.

**Wifi on the X870E (verify):** the board's Wi-Fi 7 is a **Realtek RTL8922AE**,
driven by the `rtw89_8922ae` kernel module which **auto-loads** — no flake wifi
config to touch. If it's not detected, check `ip link` +
`lspci -nnk | grep -iA3 net`. Bluetooth comes up on `btusb`; the flake only
disables `btusb` autosuspend in `modules/bluetooth.nix` (to avoid the reconnect
storm). Ethernet (RTL8125 2.5GbE) works regardless, so wifi never blocks the install.

## §7 — Done checklist

- [ ] Backed up **secrets** + **SSH keys** + (optional) the two repo dirs **before** wiping
- [ ] Pushed both repos before wiping
- [ ] Wiped only the **OS** drive (data drives left intact)
- [ ] **Regenerated** `hardware-configuration.nix` for the new board (didn't reuse the committed one)
- [ ] `nixos-install --flake …#nixos-btw` succeeded
- [ ] Restored secrets + SSH + velocity
- [ ] Restored the third-party skills (`~/.agents/`, 22 on 2026-12-29)
- [ ] `omni-apply` succeeded; desktop + Quickshell up
- [ ] Claude gateway works; data mounts present; `/persist` OK

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| Boot fails / can't mount root | `hardware-configuration.nix` UUIDs/filesystems are wrong — re-check §5 (regenerate, don't reuse the old one). |
| Blank display after boot | RTX 5080 needs the NVIDIA driver (`modules/nvidiagpu-compute.nix`). Boot the ISO, re-check `nixos-install` built it; the `nvidia` driver must be in the toplevel. |
| `omni-apply`: "would be clobbered" / `.backup` files | the flake's `backupFileExtension = "backup"` moves conflicting live files aside; if still stuck, move the live file out of the way and re-run. |
| `/persist` mount fails at boot | `sudo mkdir -p /persist/<subdir>` for each bind target in `hosts/desktop/default.nix`, then `omni-apply`. |
| Wifi not detected | the board uses Realtek RTL8922AE (`rtw89_8922ae`, auto-loads). Check `ip link` / `lspci -nnk` — there's no flake wifi module to edit. Ethernet (RTL8125) works meanwhile. |
| Can't clone private repos on the ISO | restore the repo dirs from the USB backup (§5 Option A), or copy the SSH key onto the ISO, or clone over HTTPS with a GitHub PAT. |
