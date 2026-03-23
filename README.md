# mac-cleaner

Bash script to clean cache, logs, and temp files on macOS — no installs required.

```bash
chmod +x mac-cleaner.sh && ./mac-cleaner.sh
```

---

## Why this exists

Mac cleaning apps cost money, ask for permissions they don't need, and half of them are glorified adware. This script does the same thing in ~100 lines of bash — nothing to install, nothing hidden.

---

## What it does

| Step | Operation | Path |
|---|---|---|
| 1 | User cache | `~/Library/Caches` |
| 2 | App logs | `~/Library/Logs` |
| 3 | System logs | `/private/var/log/asl/` |
| 4 | Temp files | `/private/var/tmp`, `/tmp` |
| 5 | DNS cache | flush + restart mDNSResponder |
| 6 | Trash | `~/.Trash` |
| 7 | QuickLook cache | `qlmanage -r cache` |
| 8 | Inactive RAM | `sudo purge` |

No critical system files are touched. Only stuff that gets regenerated automatically.

---

## Setup

```bash
git clone https://github.com/kriptosamu/mac-cleaner.git
cd mac-cleaner
chmod +x mac-cleaner.sh
./mac-cleaner.sh
```

---

## Usage

```bash
./mac-cleaner.sh
```

The script asks for your admin password **once** at the start, then keeps it alive for the entire run — no interruptions mid-way.

Output:

```
  mac-cleaner v1.0.0
  ──────────────────────────────

  ⚡  Some steps need admin access.
  You'll be asked once.

  [1/8]  User cache
         ✓  freed 2.3G
  [2/8]  App logs
         ✓  freed 180M
  [3/8]  System logs
         ✓  done
  [4/8]  Temp files
         ✓  freed 340M
  [5/8]  DNS cache
         ✓  done
  [6/8]  Trash
         ✓  freed 1.1G
  [7/8]  QuickLook cache
         ✓  done
  [8/8]  Inactive RAM
         ✓  done

  ──────────────────────────────

  All done.
  Restart your Mac to maximize the effect.
```

---

## Automate it (optional)

Run it every Sunday at 2am:

```bash
crontab -e
```

```
0 2 * * 0 /absolute/path/to/mac-cleaner.sh >> ~/mac-cleaner.log 2>&1
```

---

## Compatibility

Tested on macOS Ventura, Sonoma, and Sequoia. Works on both Apple Silicon and Intel.

---

## License

MIT
