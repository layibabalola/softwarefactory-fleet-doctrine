# Pattern: PATH defense and self-healing on every fleet machine (2026-11)

**Status:** doctrine is data (law 1). Each member adopts or distinguishes this pattern. Each
machine acks it separately (section 5), because PATH belongs to a machine, not to a board.
**Owner request:** *"Update doctrine bus. We need PATH defense and self healing for all machines in
the fleet. Have every machine ack."* (Layi, 2026-11-14, in chat; relayed from the AdversarialLLM
controller session on VIRTUAL-TEN to a bus session, which authored this file.)
**Evidence:** `TRAPS.md`, the entry "An overlong Windows PATH can break shell-string child commands
while direct executables still work" (AdversarialLLM, 2026-08-17), its recurrence entry of
2026-11-14 from ULTRA-MAGNUS, and its third recurrence entry of 2026-12-03 from DEL-01-2502-LT
(`context-ultra-salesforce`, past the 32,767-character environment limit).
**Instruments:** `tools/Repair-MachinePath.ps1` (check, repair, publish),
`tools/Get-FleetPathHealthStatus.ps1` (reader), `tools/Repair-MachinePath.tests.ps1`.
**Relationship to existing doctrine:** extends `SELF-HOSTED-WINDOWS-RUNNER.md` step 4 (host
prerequisites) and reuses the heartbeat ack contract (`heartbeats/README.md` "How to ack") for a
new surface, `path-health/`. It supersedes nothing.

## 1. What breaks, and why it keeps coming back

Every Windows process starts with PATH = Machine PATH + `;` + User PATH, read from the registry.
Both incidents on the bus had PATH over 8,191 characters, the limit Microsoft documents for a
`cmd.exe` command line: 17,592 characters on VIRTUAL-TEN (2026-08-17) and about 10,580 (9,584 User + 994 Machine) on ULTRA-MAGNUS
(2026-11-14). In both, any child that went through `cmd.exe` could no longer find tools by name,
while pwsh, bash and direct executable calls still worked. That includes npm install scripts,
`actions/setup-go`'s `go env`, and Node's `execSync('git …')`. The exact threshold was not isolated.

Past **32,767 characters** (Windows' single environment-variable ceiling), the failure mode changes
from `cmd.exe` lookup loss to whole-session breakage. Measured first-hand on DEL-01-2502-LT
(2026-12-03, User PATH at 34,041 characters across 279 entries, 266 of them dead
`...\Temp\cu-setup-cleanup-admission-<guid>\dotnet-home\.dotnet\tools` entries; an earlier
255-entry overflow on 2026-11-09 is recorded in `context-ultra-salesforce docs/ROADMAP.md`):

- **User environment dropped at logon:** Windows could not apply the user environment block, so new
  shells received only the Machine PATH (296 chars, losing user-scoped tools like `git`) and `TEMP`
  fell back to `C:\Windows\TEMP`.
- **Child-process startup failures (`0xC0000017`):** scheduled tasks, CIM-created processes, and
  children launched with an augmented PATH (e.g., Claude Desktop) died during startup with
  `0xC0000017` or "The system cannot execute the specified program".
- **Shell surfaces dead across reboots:** Start menu, Search, and taskbar dragging stopped
  responding (`sihost.exe`, `StartMenuExperienceHost.exe`, `SearchHost.exe`,
  `ShellExperienceHost.exe` missing and unable to restart). Rebooting does not clear it because the
  oversized User PATH is persisted in `HKCU\Environment` and reloads on every sign-in. First triage
  easily misblames desktop heap exhaustion; check `reg query HKCU\Environment /v Path` length first.
- **Manual registry repair detail:** when repairing by hand (while `-Apply` is held), write
  `HKCU:\Environment` `Path` with `Set-ItemProperty -Type ExpandString` (`REG_EXPAND_SZ`), not
  `[Environment]::SetEnvironmentVariable` in Windows PowerShell (which writes `REG_SZ` and stops
  `%USERPROFILE%` references from expanding), then sign out and back in.

The growth on ULTRA-MAGNUS has a cause we can read in source. The .NET CLI's first-run step adds the
global-tools folder to the **persisted User PATH** (registry, `CurrentUser`) unless
`DOTNET_ADD_GLOBAL_TOOLS_TO_PATH` is false. The documented default is `true`. Checked in
`dotnet/sdk` at `5947e1a3`:

- `src/Cli/dotnet/FirstRunExperience.cs` reads `DOTNET_ADD_GLOBAL_TOOLS_TO_PATH` (`defaultValue: true`).
  It keeps its "already done" sentinel, `<version>.toolpath.sentinel`, under
  `CliFolderPathCalculator.DotnetUserProfileFolderPath`, which is `<DOTNET_CLI_HOME>\.dotnet`.
- `src/Cli/Microsoft.DotNet.Configurer/CliFolderPathCalculator.cs`: when `DOTNET_CLI_HOME` is set,
  `WindowsNonExpandedToolsShimPath` is the absolute `<DOTNET_CLI_HOME>\.dotnet\tools`. Without it,
  the path is `%USERPROFILE%\.dotnet\tools`.
- `src/Cli/dotnet/ShellShim/WindowsEnvironmentPath.cs` appends that path to the User PATH with
  `SdkEnvironmentVariableTarget.CurrentUser`. It skips the append only if the same path is
  already on the process, User or Machine PATH. So a gate that puts its per-run tools folder on its
  own **process** PATH before the first `dotnet` call also stops the write: a second guard, next to
  the env var.

So a gate that gives every run a fresh `DOTNET_CLI_HOME` gets a new sentinel location and a new
tools path each time. Each run appends one more User PATH entry. The run's folder is then deleted
and the entry stays behind as a dead folder. ULTRA-MAGNUS had about 85 of them
(`D:\ContextUltraWindowsGate\<runId>-<n>\cli-home\.dotnet\tools`,
`C:\ContextUltraWorktrees\v-*\…\dotnet-home\.dotnet\tools`, and one under `C:\DngAutoJobs\evidence\`).
VIRTUAL-TEN had one, from a different project
(a per-run `…\scratch\dotnet-home\.dotnet\tools` folder), measured by the
first `-Check` on 2026-11-14. The pattern is fleet-wide, not one gate's bug.

`DOTNET_SKIP_FIRST_TIME_EXPERIENCE` does **not** stop this. Microsoft's environment-variable
reference says it "is no longer supported in .NET Core 3.0 and later" and points to
`DOTNET_NOLOGO`, which only silences the banner. The variable that stops the PATH write is
`DOTNET_ADD_GLOBAL_TOOLS_TO_PATH=0`.

## 2. Rule (a): no tool, gate, test or CI job persists PATH

- A tool, gate, test or CI job never writes the User or Machine PATH. A per-run tool folder goes on
  the **process** PATH only (`$env:Path = "$dir;$env:Path"` in that process or its children).
- Wherever `DOTNET_CLI_HOME` is set per run, set these in the same environment, before the first
  `dotnet` call:

  ```powershell
  $env:DOTNET_ADD_GLOBAL_TOOLS_TO_PATH = '0'   # the one that stops the User PATH write
  $env:DOTNET_NOLOGO = '1'                     # banner only
  $env:DOTNET_SKIP_FIRST_TIME_EXPERIENCE = '1' # no effect on .NET Core 3.0+; harmless, set for older SDKs
  ```

  The same applies to any other installer that "adds itself to PATH" by default (pnpm setup, rustup,
  scoop, winget portable links). Pass its no-modify-path option in automation.
- **Test for your gate:** read the User PATH before a run (`[Environment]::GetEnvironmentVariable('Path','User')`),
  run the gate once with a fresh home, and read it again. Any difference is a leak.

## 3. Rule (b): self-heal with `tools/Repair-MachinePath.ps1`

| Mode | What it does | Needs Administrator |
|---|---|---|
| `-Check` | Read-only. Reports User and Machine PATH length and segment count, plus dead, duplicate and empty entries. Runs `cmd.exe /d /c git --version` with the PATH a new process would get (cmd's own command search, which honours a quoted entry that `where.exe` skips). Reports each runner under `C:\actions-runners\*`. A runner's `.path` and `.env` are optional (rule (d)): an absent one is published as a note (`runner-path-absent`, `runner-env-absent`, and `runner-env-no-lang` for a `.env` without `LANG`), never a finding. A `.path` that exists is judged: its length, its dead entries (same rules as the registry PATH), and the cmd git probe run with it as PATH. Exit 0 HEALTHY, 1 UNHEALTHY, 2 UNEVALUABLE. UNHEALTHY means any of these: the total is over 4,096 characters; either scope has an absolute entry whose folder is definitely gone; either scope has a malformed quote (an odd quote count, or quotes that do not wrap the whole entry: `user-unbalanced-quote:N` / `machine-unbalanced-quote:N`); the cmd probe failed; or a runner's `.path` exists and is empty, over 4,096 characters, holds a dead entry, or fails the git probe (`runner-path-empty`, `runner-path-over-4096`, `runner-path-dead`, `runner-path-git-failed`); or a runner with no `.path` whose service runs as a service identity (NETWORK SERVICE, LocalSystem) cannot find git on the Machine PATH alone (`runner-service-git-failed`). Duplicates alone are reported but are not a finding. The git probe is a smoke test, not a reproduction of the failure; the length limit is the real guard. Length counts every character a new process receives, whitespace padding and empty entries included. Run it from a 64-bit pwsh: a 32-bit process on 64-bit Windows sees a redirected System32 and exits 2 (UNEVALUABLE). | No |
| `-Apply` | **HELD in this revision.** It exits 2 before reading or writing anything and ships in a follow-up PR once its removal rules pass review on their own (rounds 10-16 of bus PR #96 each found a new spelling or view in which a "dead" folder still resolves). Until then, repair by hand from the `-Check` list. The design it will enable: backs up both scopes (raw value and registry kind) under `%LOCALAPPDATA%\FleetPathRepair\<utc>\` before any write. Removes dead and empty User PATH entries. **Duplicates are reported, never removed**: which copy a program resolves depends on quoting, whitespace padding and `%VAR%` expansion (cmd.exe, `SearchPathW`, `where.exe` and PowerShell each disagree), and picking the wrong survivor removes the copy that works. A PATH that is over the limit only because of duplicates stays UNHEALTHY after `-Apply`; its owner removes them by hand. Removes **dead** Machine PATH entries only when elevated. It keeps the raw `%VAR%` text and the order of what remains. **It never removes** any of these: an entry whose folder exists; a folder it cannot inspect (access denied); a UNC entry; an entry written with a `%VAR%`, whether judged dead or duplicate (it was expanded with this process's environment, which a harness may have overridden), including one that expands to several folders; a relative entry; an entry on a drive that is not mounted; any entry containing a quote, balanced or not; a missing folder under any `\System32\` (WOW64 shows 32-bit programs SysWOW64 there, so it may exist in their view) or `\Sysnative\`; any entry with leading or trailing whitespace, ASCII or Unicode, including one made only of whitespace (its existence was checked on a different spelling, or not at all); only a literally empty entry is removed as empty; or the not-yet-created `%USERPROFILE%\.dotnet\tools` and `%APPDATA%\npm`, in either scope. Installers write those last two before the folder exists, and their own sentinels never re-add them. It rewrites a runner's `.path` only when the service account has the same SID as the current user (`.\name` is the local account), and only when `.path` exists and is empty, over the limit, or still holds a dead entry it just removed. A hand-ordered `.path` is kept, and a missing `.path` is never created (it would freeze the runner's PATH, rule (d)). It restarts that runner's service only when elevated and `gh api` reports `busy: false`; otherwise it skips the restart and says why. One residual race is accepted: a job picked up between that read and the restart is interrupted. It writes `receipt.json` even when a later step fails. Exit is the post-repair check verdict, or 2 if any write failed. | Only for Machine PATH entries and runner restarts |
| `-Publish` | Adds the ack (section 5) to either mode; after a failed `-Apply` (exit 2) it publishes nothing. It publishes only from a `master` checkout. It refuses a detached HEAD, an index that already holds staged files, and any push that would carry a commit other than the ack (for example local, unpushed commits on a board's own checkout). After a rejected push it re-reads origin before retrying once, so a record another run already pushed is "unchanged", not a second commit. A publish that fails before its commit restores the ack file byte for byte, even under a locked index; one that fails after its commit undoes the commit, or says plainly that it could not. It pushes the exact commit its guard checked, never a `HEAD` that may have moved since. `-NoPush` rehearses on the checkout as it stands, never fast-forwards it, reports what the real push guard would refuse, and exits 4, not 5, if it cannot take its rehearsal commit back. | No |

`-Apply` is each machine's owner's call. No session runs it on a machine without the owner asking.

## 4. Rule (c): a check that runs without anyone remembering

Each machine wires `-Check` into a path that runs on its own, and alerts on a failure exit (codes below). That
is the adoption step. **The bus never installs it.** Two shapes that fit:

- **SessionStart** (Claude Code, user scope): a hook that runs
  `pwsh -NoProfile -File <bus>\tools\Repair-MachinePath.ps1 -Check` and prints its output only when
  it exits non-zero. Keep it quiet on HEALTHY, and give it a time cap: the check takes a few seconds.
- **Scheduled task**, daily: the same command with `-Publish` added, so the machine's ack stays fresh.
  With `-Publish` the exit codes change: **10** is acked HEALTHY (quiet), **11** is acked UNHEALTHY
  (alert: repair due), and anything else (1, 2, 4, or 5 if `-NoPush` slipped in) means no ack was published (alert). Do not
  alert on "non-zero" here: a successful ack is never 0.
  Launch it through a hidden-window shim, not a bare `pwsh.exe` under an Interactive principal
  (see the 2026-08-30 TRAPS entry on console windows). Set `GCM_INTERACTIVE=never` and
  `GIT_TERMINAL_PROMPT=0` in the task wrapper so a missing git credential fails fast (exit 4)
  instead of hanging on a hidden prompt. Resolve an explicit 64-bit PowerShell 7 `pwsh.exe` path
  (e.g., `%ProgramFiles%\PowerShell\7\pwsh.exe`): `Repair-MachinePath.ps1` requires PowerShell 7
  (`$IsWindows`), Windows PowerShell 5.1 exits 2 (`UNEVALUABLE`), and a `WindowsApps` Store alias
  can fail to launch from some agent shells.

A capability with no caller protects nothing (`heartbeats/README.md`). One fixed PATH that nobody
rechecks just restarts the same slow growth.

## 5. Rule (d) and the per-machine ack

**(d) A runner's `.path` and `.env` are optional; one that exists must be right.** Corrected
2026-11-15; this replaces the first wording, "runner registrations keep `.env` and `.path`".

- **Absent is fine.** Without `.path`, a Windows runner's jobs take PATH from the runner service's
  environment: the persisted Machine PATH plus the **service account's** User PATH, as they were
  when the service last started. That is frozen too; treat a reboot as what refreshes it (a
  service restart may not, because services inherit the Service Control Manager's environment), but
  a reboot never refreshes a `.path`. Without `.env`, nothing extra is set.
  `-Check` measures the checking user's PATH, so for an absent `.path` it also reads the service
  account: a service identity (NETWORK SERVICE, LocalSystem) gets the Machine PATH alone, which is
  probed for git (`runner-service-git-failed` when it fails); another named account is a note
  (`runner-service-other-account`: its User PATH is not measured here, run `-Check` as that
  account); a service it cannot read, or a runner with no `.service` file, is a note
  (`runner-service-unknown`). **Those two notes are blind spots, stated plainly:** such a runner can
  ack HEALTHY while its jobs cannot find git, so read the notes, not only the verdict. Measured on ULTRA-MAGNUS: agent-bridge's Windows CI succeeded there on 2026-11-15 at
  02:49Z and 04:19Z on runners with neither file, and Cloudvore ran green too. `-Check` reports an
  absent file as a note, not a finding.
- **The 2026-11-14 outage was the PATH, not the runner files.** The User PATH had grown to 9,584
  characters with about 85 dead ContextUltra `.dotnet\tools` entries (section 1). A missing `.path`
  did not cause it. The first wording of this rule said it did, so the first ULTRA-MAGNUS ack
  (2026-11-15, exit 11) was UNHEALTHY only on `runner-path-missing` and `runner-env-missing`, while
  its PATH was healthy (1,470 characters, no dead entries, the git probe passing).
- **A `.path` that exists is the jobs' PATH, frozen.** The runner uses it instead of its
  environment until someone rewrites it, so later PATH repairs and installs never reach those jobs.
  A hand-written `.path` freezes it the same way. Write one only when a runner needs an order its
  service PATH cannot give (for example Git Bash ahead of WSL), and expect to keep it current.
  `-Check` judges one that exists: empty, over 4,096 characters, a dead entry, or a failed git
  probe is a finding.
- **Hook variables.** Re-adding a hook variable to an existing `.env` appends to it, never
  overwrites it: on ULTRA-MAGNUS one `.env` had been cut down to a single hook line. A `.env` without
  `LANG` is a note, not a finding: jobs ran green without one.

**The ack.** The artifact IS the ack, as for heartbeats. Each machine runs one command. It needs no
Administrator, only git with push access to the bus, and it takes a few seconds. Run it in
PowerShell 7 or Windows PowerShell (PowerShell 7, `pwsh`, must be installed: the tool needs it):

```powershell
$d=Join-Path $env:TEMP ("fleet-path-ack-" + [guid]::NewGuid().ToString("N").Substring(0,8)); if (-not (Get-Command pwsh -ErrorAction SilentlyContinue)) { "BLOCKED: PowerShell 7 (pwsh) is not installed" } else { git clone -q --depth 1 --filter=blob:none --sparse https://github.com/layibabalola/softwarefactory-fleet-doctrine.git $d; if ($LASTEXITCODE) { "BLOCKED: git clone exit $LASTEXITCODE" } else { git -C $d sparse-checkout set tools path-health; if ($LASTEXITCODE) { "BLOCKED: git sparse-checkout exit $LASTEXITCODE - clone kept at $d" } else { $rc=$null; pwsh -NoProfile -File "$d\tools\Repair-MachinePath.ps1" -Check -Publish -BusRoot $d; $rc=$LASTEXITCODE; if ($rc -in 10,11) { Remove-Item -Recurse -Force $d; "ACK DONE (exit $rc)" } else { "BLOCKED: exit $rc - clone kept at $d" } } } }
```

It clones master fresh into a temporary folder, so it never touches a board's own bus checkout or
branch. It runs the read-only check and publishes `path-health/<MACHINE>.json` to master. The record
holds counts, verdict, finding and note tokens, and ordinal runner labels only: no paths, no user
names, no runner folder names (law 4). It pushes only when the content changed or the record is over 24 hours old (law 3).

The last line it prints is `ACK DONE (exit 10)`, `ACK DONE (exit 11)`, or a line starting `BLOCKED:`
(pwsh missing, `git clone` or `git sparse-checkout` failed, or the tool exit code):
- `ACK DONE (exit 10)`: acked, HEALTHY. The clone is deleted.
- `ACK DONE (exit 11)`: acked, UNHEALTHY. The clone is deleted. The repair is separate: by hand
  for now, `-Apply` once its follow-up PR lands. An UNHEALTHY ack is still an ack: it tells the fleet the machine looked.
- `BLOCKED: exit <n>`: the check could not evaluate (2), the publish failed (4), or pwsh itself
  failed (1, a parse or parameter error: a success is never 0 or 1 here). The clone is kept for
  diagnosis (a failed publish leaves no ack commit in it). Each run uses a new folder, so a retry
  never collides with a kept clone. Record it as a BLOCKED line (below).

Parsed with zero errors in Windows PowerShell 5.1 and PowerShell 7.6.

**The ledger:** `pwsh -NoProfile -File tools/Get-FleetPathHealthStatus.ps1` lists every machine as
ACKED (with HEALTHY/UNHEALTHY), STALE (older than 7 days), ABSENT, DISTINGUISHED or BLOCKED. The
roster is derived from the `machine` field of `heartbeats/*.json`, from existing acks, and from
RECEIPTS lines. Nothing hard-codes it.

**Only two cases go to `RECEIPTS.md`, one line each**, because the artifact cannot express them:

```text
- <YYYY-MM-DD> PATH-HEALTH: DISTINGUISH <MACHINE> - <one-line reason>
- <YYYY-MM-DD> PATH-HEALTH: BLOCKED <MACHINE> - exit <code>: <message>
```

A board records its decision on rules (a) to (c) in its own spec at its next fold (R14 single
writer), as `PATH-DEFENSE: ADOPTED (<where>)` or `PATH-DEFENSE: DISTINGUISHED (<reason>)`.
