# Lab 09 — PowerShell Help-System Scavenger Hunt

**PowerShell version:** 7.7.1  
**Operating system:** Windows

## Question 1 — Stopping a service

**Answer:**
- Cmdlet: `Stop-Service`
- Parameter: `-Force`
- Explanation: Forces the cmdlet to stop a service even if that service has dependent services.

**Command path:**
1. `Get-Command *Service*` — discovered available service-related commands.
2. `Get-Help Stop-Service -Examples` — found an example stopping a service with dependent services.
3. `Get-Help Stop-Service -Parameter Force` — confirmed the parameter's exact description.


## Question 2 — Listing commands with the noun Process

**Answer:**

```powershell
Get-Command -Noun Process
```

**Explanation:** PowerShell commands follow the `Verb-Noun` naming convention. The `-Noun` parameter filters commands by noun. The output lists five commands: `Debug-Process`, `Get-Process`, `Start-Process`, `Stop-Process`, and `Wait-Process`.

**Command path:**
1. `Get-Command -Noun Process` — listed all commands with the noun `Process`.


## Question 3 — Get-ChildItem recursion and depth

**Answer:**
- `-Recurse` — gets items in the specified location and all its child items.
- `-Depth` — controls the number of subdirectory levels included in recursion.

**Command path:**
1. `Get-Help Get-ChildItem -Parameter Recurse` — inspected the description of recursive listing.
2. `Get-Help Get-ChildItem -Parameter Depth` — inspected how recursion depth is controlled.

**Example:** `-Depth 2` includes the starting directory and two levels of subdirectories.

## Question 4 — Listing hidden files only

**Answer:**

```powershell
Get-ChildItem -Hidden
```

**Explanation:** The `-Hidden` parameter selects items with the Hidden attribute. The help documentation also explains that hidden items are not displayed by default. This parameter is available in the FileSystem provider.

**Command path:**
1. `Get-Help Get-ChildItem -Parameter Attributes` — discovered the Hidden attribute and available filtering options.
2. `Get-Help Get-ChildItem -Parameter Hidden` — confirmed the dedicated parameter for hidden items.

**Note:** `-Hidden` selects hidden items, including hidden directories as well as files.


## Question 5 — Identifying aliases

**Answer:**

| Alias | Cmdlet |
|---|---|
| `?` | `Where-Object` |
| `%` | `ForEach-Object` |
| `sort` | `Sort-Object` |

**Command path:**
1. `Get-Alias ?, %, sort` — displayed the aliases and their corresponding cmdlets.

**Explanation:** `Get-Alias` displays aliases and the commands they represent.


## Question 6 — Displaying the last 10 lines of a file

**Answer:**

```powershell
Get-Content -Path "file.txt" -Tail 10
```

- Cmdlet: `Get-Content`
- Parameter: `-Tail`
- Value: `10`

**Explanation:** The `-Tail` parameter returns the specified number of lines from the end of a file.

**Command path:**
1. `Get-Command *Content*` — discovered content-related commands.
2. `Get-Help Get-Content -Examples` — found Example 4, demonstrating `-Tail`.
3. `1..15 | Set-Content "labs\lab09-powershell-help\evidence\test.txt"` — created a 15-line test file.
4. `Get-Content -Path "labs\lab09-powershell-help\evidence\test.txt" -Tail 10` — verified that only lines 6–15 were returned.

**Note:** The initial attempts using `file.txt` failed because that file did not exist. The test with `test.txt` succeeded.

## Question 7 — Comparison operators

**Answer:**
- Help topic: `about_Comparison_Operators`
- Case-sensitive equality operator: `-ceq`

**Explanation:** PowerShell string comparisons are case-insensitive by default. Adding `c` after the hyphen makes the operator case-sensitive. Therefore, `-ceq` is the case-sensitive version of `-eq`.

**Command path:**
1. `Get-Help about_Comparison_Operators` — opened the comparison operators documentation.
2. Inspected the EQUALITY and Common features sections to identify `-ceq`.


## Question 8 — Finding the process memory property

**Answer:**
- Property: `WorkingSet64`
- Alias: `WS`
- Meaning: The amount of physical memory (working set) used by the process, measured in bytes.

**Command path:**
1. `Get-Process | Select-Object -First 1` — inspected a sample process and noticed the `WS(M)` column.
2. `Get-Process | Select-Object -First 1 | Get-Member` — inspected the process object's members.
3. Found `WS` as an AliasProperty mapping to `WorkingSet64`.
4. Found `WorkingSet64` listed as a Property of type `long`.


## Question 9 — Finding the five processes using the most CPU

**Answer:**

```powershell
Get-Process |
    Sort-Object -Property CPU -Descending |
    Select-Object -First 5 Name, CPU
```

**Explanation:**
- `Get-Process` retrieves running processes.
- `Sort-Object -Property CPU -Descending` sorts them from highest to lowest CPU usage.
- `Select-Object -First 5 Name, CPU` selects the first five and displays only the requested properties.

**Command path:**
1. `Get-Help Sort-Object -Examples` — inspected Example 3 to understand sorting processes and selecting the highest values; also inspected Example 4 for descending sorting.
2. `Get-Process | Sort-Object -Property WS | Select-Object -Last 5` — tested the documented example, which sorts by memory usage.
3. `Get-Help Get-Process -Examples` — inspected the process examples and found the `CPU` property in Example 5.
4. `Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First 5 Name, CPU` — tested the final pipeline and verified the five highest CPU values.

## Question 10 — Checking a TCP port on another host

**Answer:**
- Cmdlet: `Test-NetConnection`
- Parameter: `-Port`
- Parameter type: Integer (`int`)
- Alias: `RemotePort`

**Explanation:**

`Test-NetConnection` checks network connectivity. The `-Port` parameter specifies the TCP port to test on the remote host.

**Command path:**

1. `Get-Command *NetConnection*` — discovered `Test-NetConnection`.
2. `Get-Help Test-NetConnection -Examples` — attempted to inspect examples, but the help files were unavailable, so PowerShell displayed only partial help.
3. `Get-Command Test-NetConnection -Syntax` — inspected the available syntax and found the parameter set containing `-Port <int>`.
4. `Get-Help Test-NetConnection -Parameter Port` — confirmed that `-Port` is a required, named integer parameter with the alias `RemotePort`.

**Dead end:**

I mistakenly attempted to execute the syntax template `Test-NetConnection [[-ComputerName] <string>] -Port <int>` directly. PowerShell returned a `ParserError` because `<string>` and `<int>` are placeholders in the syntax description, not literal arguments.


## Question 11 — Importing a semicolon-separated CSV file

**Answer:**
- Cmdlet: `Import-Csv`
- Parameter: `-Delimiter`
- Semicolon value: `';'`

**Explanation:**

`Import-Csv` converts CSV data into PowerShell custom objects. The `-Delimiter` parameter specifies the character separating columns. A semicolon must be enclosed in single quotation marks.

**Command path:**

1. `Get-Command *CSV*` — discovered `Import-Csv` and its alias `ipcsv`.
2. `Get-Help Import-Csv -Examples` — inspected Example 2, which demonstrates the `-Delimiter` parameter.
3. `Get-Help Import-Csv -Parameter Delimiter` — confirmed that `-Delimiter` accepts a character and that a semicolon must be enclosed in single quotation marks.
4. `"Name;Age;City`nAlex;20;Almaty`nSam;21;Astana" | Set-Content ".\test.csv"` — created a test CSV file with semicolon-separated columns.
5. `Get-Content ".\test.csv"` — verified the file contents.
6. `Import-Csv -Path ".\test.csv" -Delimiter ';'` — successfully imported the file and displayed three columns and two data rows.


## Question 12 — Checking execution policies for all scopes

**Answer:**

| Scope | Execution Policy |
|---|---|
| MachinePolicy | Undefined |
| UserPolicy | Undefined |
| Process | Undefined |
| CurrentUser | Undefined |
| LocalMachine | RemoteSigned |

- Help topic: `about_Execution_Policies`
- Effective execution policy: `RemoteSigned`

**Explanation:**

The `about_Execution_Policies` topic explains the five scopes and their precedence. `LocalMachine` affects all users of the computer, while `CurrentUser` affects only the current user. `Process` applies only to the current PowerShell session.

**Command path:**

1. `Get-ExecutionPolicy -List` — displayed the execution policy for every scope on the computer.
2. `Get-Help about_Execution_Policies` — opened the execution policy documentation.
3. Inspected the **Execution policy scope and precedence** section to identify and understand the five scopes.


## Question 13 — Retrieving the 20 most recent System event log entries

**Answer:**

```powershell
Get-WinEvent -LogName System -MaxEvents 20
```

**Explanation:**

- Cmdlet: `Get-WinEvent`
- `-LogName System` — selects the Windows System event log.
- `-MaxEvents 20` — returns a maximum of 20 events, newest first.

**Command path:**

1. `Get-Command *EventLog*` — searched for event-log-related commands, but did not find the required cmdlet.
2. `Get-Command -Noun Event*` — found general event-related commands, but not the Windows event-log reader.
3. `Get-Command -Verb Get | Where-Object { $_.Name -like '*WinEvent*' -or $_.Name -like '*EventLog*' }` — discovered `Get-WinEvent`.
4. `Get-Help Get-WinEvent -Examples` — inspected the examples and found the `-MaxEvents` parameter in Example 13.
5. `Get-Help Get-WinEvent -Parameter LogName` — confirmed that `-LogName` specifies the event log to retrieve events from.
6. `Get-Help Get-WinEvent -Parameter MaxEvents` — confirmed that `-MaxEvents` specifies the maximum number of returned events.
7. `Get-WinEvent -LogName System -MaxEvents 20` — successfully retrieved recent entries from the System log.

## Question 14 — Get-Date object type and adding 30 days

**Answer:**

- Object type: `System.DateTime`
- Method: `AddDays()`
- Example: `(Get-Date).AddDays(30)`

**Explanation:**

`Get-Date` returns an object of type `System.DateTime`. The `AddDays()` method returns a new date and time with the specified number of days added.

**Command path:**

1. `Get-Date | Get-Member` — inspected the object's type and available members. Found `System.DateTime` and the `AddDays(double value)` method.
2. `(Get-Date).AddDays(30)` — tested the method and received `12 January 2027` as the resulting date (the displayed time was 18:14:25).

## Question 15 — Previewing an operation without executing it

**Answer:**

- Parameter: `-WhatIf`
- Help topic: `about_CommonParameters`
- Alias: `-wi`

**Explanation:**

The `-WhatIf` parameter displays a message describing what a command would do instead of actually executing the operation. It is useful for previewing potentially destructive actions.

**Command path:**

1. `Get-Help about_CommonParameters` — opened the documentation for PowerShell common parameters.
2. Inspected the **Risk management parameters** section.
3. Found `-WhatIf` and confirmed its description: it displays the effect of a command instead of executing it.
4. Inspected the example using `Remove-Item Date.csv -WhatIf`, which demonstrates that the file is not removed.

## CMD comparison

See `evidence/cmd-equivalents.txt` for the three CMD investigations and their actual help output.

## Reflection

*To be completed after the investigation.*