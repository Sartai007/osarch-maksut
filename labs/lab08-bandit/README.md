# Lab 8 — Bandit 0–12, and your first bash script

Student: Maksut (Sartai007)
Date: 08.12.2026
Status: **work in progress** — levels 0–7 documented; levels 8–12, `scripts/bandit.sh` and evidence still to come (resubmission).

No passwords are published here.

## What I did

Each level: `ssh banditN@bandit.labs.overthewire.org -p 2220`, using the password found on the level before.

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `cat readme` | The password sits in a text file in my home directory; `cat` prints it. |
| 1 → 2 | `cat ./-` | A bare `-` means standard input to `cat`, so I wrote it as a path in the current directory. |
| 2 → 3 | `cat -- "--spaces in this filename--"` | Quoting keeps the name with spaces as one argument; `--` ends option parsing so the leading `--` is not taken as an option. |
| 3 → 4 | `ls -a inhere` → `cat inhere/...Hiding-From-You` | Names starting with a dot are hidden; `-a` lists them. |
| 4 → 5 | `file inhere/*` → `cat inhere/-file07` | `file` reports the content type; only one file was ASCII text. |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | Searching by properties instead of opening 20 folders; `c` = bytes, `!` negates "executable". |
| 6 → 7 | `find / -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file can be anywhere, so search from `/`; `2>/dev/null` hides the "Permission denied" noise on stderr. |
| 7 → 8 | `grep millionth data.txt` | `grep` prints only the line containing the word. |

## Result

Levels 0–7 solved. Remaining: levels 8–12, the script, ShellCheck, evidence.

## What did not work the first time

_TODO — fill in from my own attempts._

## Evidence

_TODO — added with the script._
