# Lab 06 — Processes and Memory

## Objective

The objective of this lab was to investigate how operating systems manage processes and memory, compare process-monitoring tools, observe memory pressure in Linux, and examine operating-system logs.

## Task 1 — Process Investigation

### Windows 11: Task Manager and Process Explorer

The process `vmtoolsd.exe` (PID 7300) was investigated using both Task Manager and Process Explorer inside the Windows 11 virtual machine.

The same process instance was selected in both tools to make the comparison more consistent.

**Task Manager:**

- Process: `vmtoolsd.exe`
- PID: 7300
- Working Set: 22,916 KB
- Commit size: 5,724 KB
- Handles: 276

The parent process was identified using PowerShell and `Get-CimInstance`.

```powershell
Get-CimInstance Win32_Process -Filter "ProcessId=7300" |
    Select-Object ProcessId, ParentProcessId, Name
```

The result showed:

- PID: 7300
- Parent PID: 3144
- Process: `vmtoolsd.exe`

The parent process was then investigated:

```powershell
Get-CimInstance Win32_Process -Filter "ProcessId=3144" |
    Select-Object ProcessId, ParentProcessId, Name
```

The result showed that PID 3144 was `explorer.exe`, with parent PID 2616.

**Process Explorer:**

- Process: `vmtoolsd.exe`
- PID: 7300
- Working Set: 23,108 KB
- WS Private: 2,096 KB
- WS Shareable: 20,976 KB
- WS Shared: 20,976 KB
- Private Bytes: 5,740 KB
- Virtual Size: 2,151,838,340 KB
- Handles: 277

Evidence:

- `evidence/task-manager-vmtoolsd.png`
- `evidence/task-manager-vmtoolsd-parent.png`
- `evidence/process-explorer-vmtoolsd.png`
- `evidence/process-explorer-vmtoolsd-properties.png`

### Linux: htop

The Ubuntu virtual machine was investigated using `htop`. The selected process was `vmtoolsd`, allowing a comparison of the same program across the Windows and Linux virtual machines.

**Linux process information:**

- Process: `vmtoolsd`
- PID: 1177
- Parent PID: 1
- User: root
- State: S
- VIRT: 113,648 KB (from `ps`)
- RSS: 10,520 KB (from `ps`)
- htop VIRT: approximately 246 MB
- htop RES: 10,648 KB
- htop SHR: 8,900 KB

The process command was:

`/usr/bin/vmtoolsd`

The process's open file descriptors were counted using:

```bash
sudo ls -1 /proc/1177/fd | wc -l
```

The result was **8 open file descriptors**.

Evidence:

- `evidence/htop-vmtoolsd.png`

**Note:** `vmtoolsd` was examined in both operating systems, but these were separate process instances running in different virtual machines. The Windows process PID was 7300, and the Linux process PID was 1177.

## Task 2 — Differences Between Monitoring Tools

Task Manager and Process Explorer use different labels and may show slightly different values for memory usage. They also provide different levels of detail.

For the Windows process `vmtoolsd.exe` (PID 7300):

- Task Manager Working Set: 22,916 KB
- Process Explorer Working Set: 23,108 KB
- Task Manager Commit size: 5,724 KB
- Process Explorer Private Bytes: 5,740 KB
- Task Manager Handles: 276
- Process Explorer Handles: 277

The tools showed small but measurable differences. Task Manager reported a Working Set of 22,916 KB, while Process Explorer reported 23,108 KB. Task Manager reported 276 handles, while Process Explorer reported 277 handles.

These differences may occur because the tools capture values at slightly different moments or use different measurement and display methods. The Working Set values differ by 192 KB, and the handle counts differ by one.

### Working Set and Private Memory

The **Working Set** represents memory pages currently resident in physical RAM for a process. It can include both private pages and pages shared with other processes.

The **Private Bytes** metric represents committed private memory associated with the process. It is not the same as the process's current resident memory.

Process Explorer showed:

- WS Shareable: 20,976 KB
- WS Private: 2,096 KB
- Working Set: 23,108 KB

Most of the measured working set was shareable rather than private. Therefore, the total Working Set should not be interpreted as memory used exclusively by the process.

Task Manager's default Memory column generally reflects the process's private working set, while Process Explorer provides separate columns for private, shareable, and shared working-set memory. This helps explain why the displayed values and labels differ.

### Parent Process Investigation

Task Manager does not directly display the parent process ID in its standard process list. PowerShell's `Get-CimInstance Win32_Process` was used to retrieve the `ParentProcessId` field.

For `vmtoolsd.exe` PID 7300, the parent was `explorer.exe` PID 3144. The parent process's own parent PID was 2616.

### Linux Memory and File Descriptors

Linux `htop` displays:

- VIRT: virtual memory size
- RES: resident memory currently in physical RAM
- SHR: shared resident memory

The Linux process had 8 open file descriptors.

Windows handles and Linux file descriptors are not directly comparable. Windows handles can refer to many types of system objects, while Linux file descriptors are process-specific references to open files, sockets, pipes, and other I/O resources.

## Task 3 — Memory Pressure Experiment

The original memory-pressure experiment was conducted on **22 November 2026**. A later recapture of raw memory and monitoring output was conducted on **30 November 2026** to address the feedback about missing raw evidence.

### Original Experiment — 22 November 2026

The Ubuntu VM had approximately:

- Total RAM: 3.3 GiB
- Swap total: 3.8 GiB
- Available memory before allocation: approximately 2.7 GiB
- Swap used before allocation: 0 B

A Python script was used to allocate memory in repeated 100 MB blocks. During the experiment, available RAM decreased and swapping activity was observed.

The allocation reached approximately 7,000 MB. The Linux kernel eventually terminated the Python process because the system ran out of memory.

The process was killed:

- Process: `python3`
- PID: 3489

After the original experiment, the system recovered most of its available memory. Approximately 50 MiB of swap remained in use.

Evidence:

- `evidence/memory-pressure.txt`
- `evidence/kernel-log-extract.txt`

### Raw Evidence Recapture — 30 November 2026

The memory-pressure experiment was documented again with raw command output.

The baseline was captured using:

```bash
free -h
swapon --show
```

Monitoring was performed using:

```bash
vmstat 1 60
```

The baseline showed approximately 2.32 GB of free memory in the `vmstat` output, with no swap usage or swap-in/swap-out activity during the recorded samples.

The recapture allocation reached 7,000 MB. The Linux kernel terminated Python process PID 3385.

**Responsiveness:** Ubuntu remained responsive during the memory allocation experiment. I did not notice a significant decrease in responsiveness before the process was terminated.

The kernel reported:

- `total-vm`: 6,952,556 kB
- `anon-rss`: 3,078,948 kB

These values represent different memory measurements. `total-vm` is virtual memory size, while `anon-rss` is resident anonymous memory.

After the recapture, approximately 92.6 MiB of swap was in use.

Raw evidence:

- `evidence/lab06-memory-before.txt`
- `evidence/lab06-vmstat-during.txt`
- `evidence/lab06-memory-after.txt`
- `evidence/lab06-kernel-oom.txt`

Screenshot evidence:

- `evidence/memory-pressure-oom.png`
- `evidence/memory-pressure-after.png`
- `evidence/kernel-oom-exact.png`

## Task 4 — Linux Kernel Response

The Linux kernel log was inspected using:

```bash
sudo journalctl -k --no-pager
```

The original experiment's kernel extract recorded that Python PID 3489 invoked the OOM killer and was terminated.

During the November 30 recapture, the exact kernel log recorded:

`Out of memory: Killed process 3385 (python3)`

The log also reported the process's memory usage at the time of termination.

This confirms that the Linux kernel responded to memory exhaustion by terminating the memory-consuming process.

The raw kernel output was saved directly from the journal rather than manually reconstructing the log.

Evidence:

- `evidence/kernel-log-extract.txt` — original experiment
- `evidence/lab06-kernel-oom.txt` — raw recapture kernel output
- `evidence/kernel-oom-exact.png` — screenshot of the exact kernel log

## Task 5 — Windows Event Log and Memory Pressure

The Windows System log was checked using the Event ID 2004 query from the lecture.

One event was returned, but it came from `Microsoft-Windows-Setup` and reported successful OS information logging. It was not a memory-exhaustion event.

An additional check for events from `Microsoft-Windows-Resource-Exhaustion-Detector` returned no matching events.

The Windows memory-pressure investigation did not produce a corresponding Resource-Exhaustion-Detector event in the available System log.

Evidence:

- `evidence/windows-event-log.png`
- `evidence/windows-no-memory-event.png`
- `evidence/windows-memory-log.txt`

## Conclusion

This lab demonstrated how processes can be investigated using different operating-system tools and how their memory metrics differ.

Using `vmtoolsd` in both Windows and Linux provided a more comparable process investigation, while also showing that the two process instances were separate and had different PIDs and memory measurements.

The Linux memory-pressure experiments showed that when memory resources become exhausted, the kernel can invoke the OOM killer to terminate a memory-consuming process and protect system stability. The raw monitoring and kernel logs provided evidence of memory usage, swap activity, and the OOM response.

The Windows investigation demonstrated how to examine process memory, parent-process information, handles, and event logs. No corresponding Windows memory-exhaustion event was found in the available System log.
