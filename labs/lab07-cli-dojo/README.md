# Lab 07 — CLI Dojo

**Week:** 9  
**Outcome:** CLO 4  
**Duration:** 100 minutes

## Objective

Complete twenty Windows command-line challenges using Command Prompt or PowerShell, without graphical management tools.

## Challenges

| # | Challenge | Command | Time |
|---|---|---|---|
| 1 | Print the current directory | `cd` | 2 mins |
| 2 | Show computer and user names | `hostname` and `whoami` | 2 mins |
| 3 | Create required directories | `mkdir C:\dojo\logs\old C:\dojo\backup` | 2 mins |
| 4 | Create notes with start time | `(echo dojo started& time /t) > C:\dojo\notes.txt` | 2 mins |
| 5 | Find the ping executable | `where ping` | 1 min |
| 6 | Display IPv4, gateway and DNS | `ipconfig /all \| findstr /i "IPv4 Default Gateway DNS Servers"` | 3 mins |
| 7 | Save processes and count lines | `tasklist > C:\dojo\procs.txt` then `find /c /v "" C:\dojo\procs.txt` | 3 mins |
| 8 | Start and stop Notepad by PID | `start notepad`; `tasklist /fi "imagename eq notepad.exe"`; `taskkill /pid <PID> /f` | 4 mins |
| 9 | Print ERROR lines | `findstr /i "ERROR" C:\dojo\logs\app.log` | 1 min |
| 10 | Count non-INFO lines | `findstr /v "INFO" C:\dojo\logs\app.log \| find /c /v ""` | 1 min |
| 11 | Copy log and show file sizes | `copy C:\dojo\logs\app.log C:\dojo\backup\` and `dir` | 10 mins |
| 12 | Redirect command errors | `dir C:\nothing-here >nul 2>C:\dojo\errors.txt` | ~7 mins (estimated) |
| 13 | Ping gateway with conditional result | `ping -n 1 -w 1000 GATEWAY_IP >nul && echo gateway OK \|\| echo gateway DOWN` | 2 mins |
| 14 | Search user1 with line numbers | `findstr /i /n "user1" C:\dojo\logs\app.log` | 3 mins |
| 15 | Sort scores descending | `sort /r C:\dojo\scores.txt` | 1 min |
| 16 | List processes using over 50 MB | `tasklist /fi "memusage gt 51200"` | 2 mins |
| 17 | Identify process listening on TCP 135 | `netstat -ano -p tcp` and `tasklist /fi "pid eq PID"` | 3 mins |
| 18 | Add and remove dojo.test mapping | Temporarily edit the hosts file, verify the mapping, then restore it | 5 mins |
| 19 | List files and sizes recursively | `for /r C:\dojo %F in (*) do @echo %~fF ^| %~zF` | 2 mins |
| 20 | Mirror directories using Robocopy | `robocopy C:\dojo\logs C:\dojo\backup\logs /MIR /R:0 /W:0` | Record actual duration |

## Evidence

- `evidence/output-all-challenges.txt` — command output and errors
- `evidence/robocopy.log` — Robocopy output and exit codes
- `evidence/screenshots/` — screenshots for all twenty challenges

## Results

**Challenges completed:** 20 / 20

**Notes:**
- Completed all twenty CLI challenges.
- Used Command Prompt in the Windows 11 virtual machine.
- Verified the Robocopy mirror behavior.
- Restored the hosts file after Challenge 18.
- Challenge 12 duration is an estimate because the exact time was not recorded.
