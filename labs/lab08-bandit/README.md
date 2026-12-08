# Lab 8 — Bandit 0–12, and your first bash script

Student: Maksut (Sartai007)
Machine: own laptop (Ubuntu VM in VMware) for the levels; a friend's MacBook (macOS Terminal) for the script, evidence and push
Date: 08.12.2026
Status: **work in progress** — levels 0–8 and the script are done; levels 9–12 and the level-5 script run are still to come (resubmission).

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
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq` only compares neighbouring lines, so `sort` first puts equal lines next to each other; `uniq -u` then keeps the one line that has no duplicate. |

### The script: `scripts/bandit.sh`

The command I retyped on every level was the SSH connection, so the script builds it from a level number.

```bash
chmod +x scripts/bandit.sh
./scripts/bandit.sh 0      # connects as bandit0
./scripts/bandit.sh        # refused: no argument
./scripts/bandit.sh abc    # refused: not a number
```

- `set -euo pipefail` stops the script on errors, unset variables and failed pipes.
- `[[ $# -eq 1 ]]` requires exactly one argument.
- `[[ $1 =~ ^[0-9]+$ ]]` accepts digits only, so `abc`, `-1` and `5a` are refused.
- `die()` prints the reason and a usage line to stderr and exits with code 2.
- `$((10#$1))` turns `05` into `5`, so the user name is `bandit5`, not `bandit05`.
- The password is never stored in the script; SSH asks for it.

## Result

- Levels 0–8 solved.
- `bandit.sh` is executable, takes the level as an argument, refuses a missing or non-numeric argument, and ShellCheck reports nothing.
- Still to do: levels 9–12, and a recorded run on level 5 (a second level besides 0).

## What did not work the first time

1. **SSH from my Ubuntu VM could not reach the Bandit server.**
   *What I saw:* `ssh bandit0@bandit.labs.overthewire.org -p 2220` from inside the VMware guest did not connect.
   *What it turned out to be:* the guest had no network. Its virtual network adapter was not set to NAT, so the VM had no route to the internet, and the problem was not with SSH or the server.
   *What I did:* in VMware, VM → Settings → Network Adapter, I set it to **NAT** and made sure "Connected" was ticked, then restarted networking in the guest. After that the same `ssh` command connected.
   *Lesson:* when a network command fails, first check whether the machine has a network at all (`ip a`, `ping 8.8.8.8`) before blaming the command.

2. **I had to finish and submit from someone else's computer.**
   *What happened:* I solved levels 0–8 on my own laptop, then left it at the university before the deadline, so I wrote the script, recorded the evidence and pushed from a friend's MacBook.
   *What went wrong:* my first `git push` failed with `Permission to Sartai007/osarch-maksut.git denied to alishok28` (HTTP 403). Git was using the credentials of the account already logged in on that Mac, not mine. A commit made there would also have carried my friend's name as the author.
   *What I did:* I set a repository-local identity with `git config user.name` / `git config user.email`, checked the author with `git log -1`, logged in to my own account with `gh auth login`, switched to it with `gh auth switch`, and pushed. Afterwards I logged my account out of the friend's machine (`gh auth logout`).
   *Lesson:* on a shared machine, check both identities: who the commit is *authored* by (`git config`) and who is *pushing* (`gh auth status`).

## Evidence

- [scripts/bandit.sh](scripts/bandit.sh) — the script
- [evidence/script-run-level-0.txt](evidence/script-run-level-0.txt) — the script connecting to level 0 (recorded with `script`)
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — refusal with no argument, `abc` and `-1`, each with exit code 2
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck scripts/bandit.sh`: no findings, exit code 0
- `evidence/script-run-level-5.txt` — to be added after I redo levels 0–5
