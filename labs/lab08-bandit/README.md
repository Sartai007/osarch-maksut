# Lab 8 — Bandit 0–12, and your first bash script

Student: Maksut (Sartai007)
Machine: own laptop (Ubuntu VM in VMware) for the first pass; a friend's MacBook (macOS Terminal) to redo the levels, write the script, record the evidence and push
Date: 08.12.2026

No passwords are published here.

## What I did

Each level: `ssh banditN@bandit.labs.overthewire.org -p 2220`, using the password found on the level before.
From the second pass on I gave the command straight to `ssh` (`ssh bandit9@... -p 2220 'strings data.txt | grep =='`), so it runs on the server and the session closes by itself.

| Level | Command | Reasoning |
|---|---|---|
| 0 → 1 | `cat readme` | The password sits in a text file in my home directory; `cat` prints it. |
| 1 → 2 | `cat ./-` | A bare `-` means standard input to `cat`, so I wrote it as a path in the current directory. |
| 2 → 3 | `cat -- "--spaces in this filename--"` | Quoting keeps the name with spaces as one argument; `--` ends option parsing so the leading `--` is not taken as an option. |
| 3 → 4 | `ls -a inhere` → `cat inhere/...Hiding-From-You` | Names starting with a dot are hidden; `-a` lists them. |
| 4 → 5 | `file inhere/*` → `cat inhere/-file07` | `file` reports the content type; only `-file07` was ASCII text, the other nine were `data`. |
| 5 → 6 | `cat $(find inhere -type f -size 1033c ! -executable)` | Searching by properties instead of opening 20 folders; `c` = bytes, `!` negates "executable"; `$(...)` hands the found path to `cat`. |
| 6 → 7 | `cat $(find / -user bandit7 -group bandit6 -size 33c 2>/dev/null)` | The file can be anywhere, so search from `/`; `2>/dev/null` hides the "Permission denied" noise on stderr. |
| 7 → 8 | `grep millionth data.txt` | `grep` prints only the line containing the word. |
| 8 → 9 | `sort data.txt \| uniq -u` | `uniq` only compares neighbouring lines, so `sort` first puts equal lines next to each other; `uniq -u` then keeps the one line that has no duplicate. |
| 9 → 10 | `strings data.txt \| grep ==` | The file is binary; `strings` extracts the readable text and `grep` keeps the lines marked with `==`. |
| 10 → 11 | `base64 -d data.txt` | The file is base64-encoded; `-d` decodes it back to the sentence with the password. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Letters were rotated by 13 (ROT13). `tr` maps the two sets position by position, A→N … M→Z, N→A … Z→M, same for lower case. |
| 12 → 13 | `xxd -r`, then a loop driven by `file` (below) | A hexdump of a file compressed many times: `xxd -r` restores the bytes and `file` names each next layer, so the order never has to be guessed. |

### Level 12 → 13 in detail

The home directory is read-only, so the work happens in a temporary directory:

```bash
d=$(mktemp -d); cd "$d"
xxd -r ~/data.txt > f
for i in $(seq 20); do
  t=$(file -b f); echo "layer $i: $t"
  case "$t" in
    gzip*)  mv f f.gz;  gzip -d f.gz ;;
    bzip2*) mv f f.bz2; bzip2 -d f.bz2 ;;
    *tar*)  n=$(tar -xvf f); mv "$n" f ;;
    ASCII*) cat f; break ;;
  esac
done
```

`gzip` and `bzip2` refuse files without their suffix, hence the `mv` before each one. `tar -xvf` prints the name of the extracted file, which becomes the next `f`.

Layers in my file: hexdump → gzip → bzip2 → gzip → tar → tar → bzip2 → tar → gzip → ASCII text.

### The script: `scripts/bandit.sh`

The command I retyped on every level was the SSH connection, so the script builds it from a level number.

```bash
chmod +x scripts/bandit.sh
./scripts/bandit.sh 5      # connects as bandit5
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

- Levels 0–12 solved; logged in as `bandit13` is the next step of the game.
- `bandit.sh` is executable, takes the level as an argument, refuses a missing or non-numeric argument, and ShellCheck reports nothing.
- The script was run against two levels, 0 and 5.

## What did not work the first time

1. **SSH from my Ubuntu VM could not reach the Bandit server.**
   *What I saw:* `ssh bandit0@bandit.labs.overthewire.org -p 2220` from inside the VMware guest did not connect.
   *What it turned out to be:* the guest had no network. Its virtual network adapter was not set to NAT, so the VM had no route to the internet, and the problem was not with SSH or the server.
   *What I did:* in VMware, VM → Settings → Network Adapter, I set it to **NAT** and made sure "Connected" was ticked, then restarted networking in the guest. After that the same `ssh` command connected.
   *Lesson:* when a network command fails, first check whether the machine has a network at all (`ip a`, `ping 8.8.8.8`) before blaming the command.

2. **I had to finish and submit from someone else's computer.**
   *What happened:* I left my laptop, with my notes and passwords, at the university before the deadline, so I redid the levels, wrote the script, recorded the evidence and pushed from a friend's MacBook.
   *What went wrong:* my first `git push` failed with `Permission to Sartai007/osarch-maksut.git denied to alishok28` (HTTP 403). Git was using the credentials of the account already logged in on that Mac, not mine. A commit made there would also have carried my friend's name as the author.
   *What I did:* I set a repository-local identity with `git config user.name` / `git config user.email`, checked the author with `git log -1`, logged in to my own account with `gh auth login`, switched to it with `gh auth switch`, and pushed. Afterwards I logged my account out of the friend's machine (`gh auth logout`).
   *Lesson:* on a shared machine, check both identities: who the commit is *authored* by (`git config`) and who is *pushing* (`gh auth status`).

3. **Passwords went to the wrong place.**
   *What I saw:* several `Permission denied, please try again`, and twice `zsh: command not found: <password>`.
   *What it turned out to be:* I pasted several `ssh` commands at once, lost track of which prompt was asking for which level, and sometimes copied extra characters with the password. When a prompt had already closed, the pasted password landed on the zsh prompt and was run as a command.
   *What I did:* ran one `ssh` command at a time, checked the user name in each prompt (`bandit4@...`), and copied only the 32-character password by double-clicking it.
   *Lesson:* `ssh` reads the password only while its own prompt is open; anything pasted after that goes to the shell.

## Evidence

- [scripts/bandit.sh](scripts/bandit.sh) — the script
- [evidence/bandit-levels-0-8-n.txt](evidence/bandit-levels-0-8-n.txt) — my terminal session for levels 0 → 9, including the failed password attempts (passwords removed)
- [evidence/bandit-levels-9-12-n.txt](evidence/bandit-levels-9-12-n.txt) — my terminal session for levels 9 → 13, including the layer-by-layer output of level 12 (passwords removed)
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — the script connecting to level 5 (recorded with `script`)
- [evidence/script-run-level-0.txt](evidence/script-run-level-0.txt) — the same script on a second level, 0
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — refusal with no argument, `abc` and `-1`, each with exit code 2
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — `shellcheck scripts/bandit.sh`: no findings, exit code 0
