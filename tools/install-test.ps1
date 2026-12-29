# Installs, updates, starts and removes Mavara on a disposable Windows machine: first over the last version that was in
# the user's own folder (1.1.15), then over itself.
param([Parameter(Mandatory)][string]$Setup, [string]$Out)
$failed = 0
function Check($name, [bool]$ok) { Write-Host "$(if ($ok) { 'PASS' } else { 'FAIL' })  $name"; if (-not $ok) { $script:failed++ }; if ($env:GITHUB_STEP_SUMMARY) { Add-Content $env:GITHUB_STEP_SUMMARY "- $(if ($ok) { 'PASS' } else { '**FAIL**' }) $name" } }
$dir = "$env:ProgramFiles\Mavara"; $data = "$env:LOCALAPPDATA\Mavara"; $old = "$env:LOCALAPPDATA\Programs\Mavara"
$programs = [Environment]::GetFolderPath('CommonPrograms'); $desktop = [Environment]::GetFolderPath('CommonDesktopDirectory')
$ownPrograms = [Environment]::GetFolderPath('Programs'); $ownDesktop = [Environment]::GetFolderPath('Desktop')
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$quiet = '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'
function Mavaras { @(Get-CimInstance Win32_Process -Filter "Name='mavara.exe'" | Where-Object CommandLine -notmatch '-watch') }
function Core { [bool](Get-Process mavara_core -ErrorAction SilentlyContinue) }
function HasTask { schtasks /query /tn "Mavara $sid" 2>$null | Out-Null; $LASTEXITCODE -eq 0 }
function WaitFor($seconds, $what) { foreach ($i in 1..($seconds * 2)) { if (& $what) { return $true }; Start-Sleep -Milliseconds 500 }; $false }
function Quit($config) { Set-Content "$config\close-request" '1'; WaitFor 20 { -not (Get-Process mavara, mavara_core -ErrorAction SilentlyContinue) } }
function Journal { Get-Content "$data\config\gui.log" -ErrorAction SilentlyContinue }

# 1. An earlier version with a server, open, starting with Windows
Invoke-WebRequest 'https://github.com/gethoorto/mavara-app/releases/download/v1.1.15/Mavara-Windows.exe' -OutFile "$env:TEMP\old-setup.exe"
Start-Process "$env:TEMP\old-setup.exe" -ArgumentList $quiet -Wait
Check 'the earlier version is installed' (Test-Path "$old\mavara.exe")
$key = 'k' * 64; $hash = -join ([Security.Cryptography.SHA256]::HashData([Text.Encoding]::ASCII.GetBytes($key)) | ForEach-Object { $_.ToString('x2') })
New-Item -ItemType Directory -Force "$old\config\groups", "$old\config\profiles" | Out-Null
Set-Content "$old\config\groups\mavara.json" "{`"language`": 3, `"current_group`": 0, `"browser_links`": [`"$hash`"]}"
Set-Content "$old\config\groups\pm.json" '{"groups": [0]}'; Set-Content "$old\config\groups\0.json" '{"id": 0, "name": "Test"}'
Set-Content "$old\config\profiles\0.json" '{"type": "socks", "id": 0, "gid": 0, "yc": 0, "bean": {"_v": 0, "name": "Test", "addr": "127.0.0.1", "port": 18099, "v": 5}, "traffic": {"dl": 0, "ul": 0}}'
Set-Content "$old\config\keep.txt" 'mine'
if (-not (Test-Path $run)) { New-Item $run | Out-Null }
Set-ItemProperty $run mavara "`"$old\mavara.exe`" -tray"
Start-Process "$old\mavara.exe" -WorkingDirectory $env:TEMP; Start-Sleep 8
Check 'the earlier version runs' (Core)

# 2. It updates itself: the same call as in MainWindow
$p = Start-Process $Setup -ArgumentList '/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/UPDATE=1', "/LOG=$env:TEMP\update.log" -PassThru
$done = $p.WaitForExit(180000)
Check 'update from the earlier version finishes' ($done -and $p.ExitCode -eq 0)
if (-not $done -or $p.ExitCode) { Get-Content "$env:TEMP\update.log" | Select-Object -Last 60 }
Check 'program, core and guide are in Program Files' ((Test-Path "$dir\mavara.exe") -and (Test-Path "$dir\mavara_core.exe") -and (Test-Path "$dir\guide.html") -and (Test-Path "$dir\addons\xray.exe"))
Check 'licence notices are installed' ((Test-Path "$dir\NOTICE.txt") -and (Test-Path "$dir\LICENSE.txt"))
Check 'the new program starts by itself' (WaitFor 25 { (Core) -and (Mavaras | Where-Object ExecutablePath -eq "$dir\mavara.exe") })
Check 'only one copy runs' ((Mavaras).Count -eq 1); Mavaras | Select-Object ProcessId, CommandLine | Format-Table -Wrap
Check 'settings and servers moved' ((Test-Path "$data\config\profiles\0.json") -and (Get-Content "$data\config\keep.txt") -eq 'mine' -and -not (Test-Path "$old\config"))
Check 'the old settings are kept under another name' (Test-Path "$old\config-moved\profiles\0.json")
Check 'the old program is gone' (-not (Test-Path "$old\mavara.exe") -and -not (Test-Path "$old\addons") -and -not (Test-Path "$old\unins000.exe"))
if (Test-Path $old) { Get-ChildItem $old | Format-Table Name }
Check 'shortcuts are the new ones only' ((Test-Path "$programs\Mavara.lnk") -and (Test-Path "$desktop\Mavara.lnk") -and -not (Test-Path "$ownPrograms\Mavara.lnk") -and -not (Test-Path "$ownDesktop\Mavara.lnk") -and -not (Get-ChildItem $ownPrograms -Filter '*.lnk' | Where-Object Name -match 'ماوراء|Mavara'))
$listed = @(foreach ($k in 'HKLM:\Software', 'HKLM:\Software\WOW6432Node', 'HKCU:\Software') { Get-ChildItem "$k\Microsoft\Windows\CurrentVersion\Uninstall" -ErrorAction SilentlyContinue | Where-Object { $_.GetValue('DisplayName') -like 'Mavara*' } })
Check 'listed in Apps once' ($listed.Count -eq 1); $listed | ForEach-Object { "$($_.Name)  $($_.GetValue('DisplayName'))  $($_.GetValue('DisplayVersion'))" }
Check 'start with Windows points at the new copy' ((Get-ItemProperty $run).mavara -like "*$dir\mavara.exe*")
Check 'the start task is prepared' (HasTask)
$open = (Get-Acl $dir).Access | Where-Object { $_.AccessControlType -eq 'Allow' -and $_.IdentityReference -match 'Users|Everyone|Authenticated' -and ($_.FileSystemRights.value__ -band 0x10116) }
Check 'other programs cannot change the installed files' (-not $open); $open

# 3. Start without administrator rights: no question, through the task
Check 'closes when asked' (Quit "$data\config")
$c = Get-Content "$data\config\groups\mavara.json" -Raw | ConvertFrom-Json -AsHashtable
$c.want_programs = $false; $c.want_browser = $false # the machine of this test must keep its own connection
$c | ConvertTo-Json -Depth 20 | Set-Content "$data\config\groups\mavara.json"
runas /trustlevel:0x20000 "`"$dir\mavara.exe`"" | Out-Null
$byTask = WaitFor 25 { (Core) -and (Mavaras | Where-Object CommandLine -match '-by-task') }
Check 'started without rights it gets them through the task' $byTask
if (-not $byTask) { Mavaras | Format-List ProcessId, CommandLine; schtasks /query /tn "Mavara $sid" /v /fo list }
Start-Sleep 3; Check 'still one copy' ((Mavaras).Count -eq 1)
$id = (Mavaras)[0].ProcessId
runas /trustlevel:0x20000 "`"$dir\mavara.exe`"" | Out-Null; Start-Sleep 6
Check 'a second start shows the open one' ((Mavaras).Count -eq 1 -and (Mavaras)[0].ProcessId -eq $id)
Journal | Select-Object -Last 15

# 4. The browser extension and the program itself
function Ask($path, $body = '{}', $origin = 'chrome-extension://test', $k = $key) {
    $r = Invoke-WebRequest "http://127.0.0.1:20881$path" -Method Post -Body $body -SkipHttpErrorCheck -Headers @{ Origin = $origin; 'X-Mavara' = '1'; 'X-Mavara-Key' = $k }
    [pscustomobject]@{ code = $r.StatusCode; data = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) | ConvertFrom-Json -AsHashtable }
}
Check 'extension: sees the moved server' ((Ask '/state').data.servers.Count -eq 1)
Check 'extension: a web page is refused' ((Ask '/state' '{}' 'https://example.com').code -eq 403)
Check 'extension: one that was not allowed sees nothing' ((Ask '/state' '{}' 'chrome-extension://other' ('x' * 64)).code -eq 401)
[void](Ask '/connect' '{"id": 0}'); Start-Sleep 5; Check 'extension: connects' ((Ask '/state').data.running -eq 0)
[void](Ask '/disconnect'); Start-Sleep 4; Check 'extension: disconnects' ((Ask '/state').data.running -eq -1)
$windows = [regex]::Escape($env:WINDIR); $own = [regex]::Escape($dir)
$modules = @(Get-Process mavara, mavara_core -ErrorAction SilentlyContinue | ForEach-Object { $_.Modules.FileName })
$foreign = @($modules | Where-Object { $_ -notmatch "^$windows\\" -and $_ -notmatch "^$own\\" })
Check 'every DLL comes from Windows or from Mavara' ($modules.Count -gt 20 -and $foreign.Count -eq 0); $foreign
$crt = @($modules | Where-Object { $_ -match '(msvcp|vcruntime)140' })
Check 'the bundled C++ runtime is used, none has to be installed' ($crt.Count -gt 0 -and -not ($crt | Where-Object { $_ -notmatch "^$own\\" })); $crt

# 5. The next update, from the folder where the program puts it
Remove-Item "$desktop\Mavara.lnk"
New-Item -ItemType Directory -Force "$dir\temp\mavara-update" | Out-Null; Copy-Item $Setup "$dir\temp\mavara-update\setup.exe"
$before = (Mavaras).ProcessId
$p = Start-Process "$dir\temp\mavara-update\setup.exe" -ArgumentList '/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/UPDATE=1', "/LOG=$env:TEMP\next.log" -PassThru
$done = $p.WaitForExit(180000)
Check 'update over the running program' ($done -and $p.ExitCode -eq 0)
if (-not $done -or $p.ExitCode) { Get-Content "$env:TEMP\next.log" | Select-Object -Last 60 }
Check 'it starts again by itself' (WaitFor 25 { (Core) -and (Mavaras).Count -eq 1 -and (Mavaras).ProcessId -ne $before })
Check 'it keeps the settings' ((Get-Content "$data\config\keep.txt") -eq 'mine' -and (Test-Path "$data\config\profiles\0.json"))
Check 'it does not bring back a deleted icon' (-not (Test-Path "$desktop\Mavara.lnk"))

# 6. Somebody opens the setup while Mavara runs
$p = Start-Process $Setup -ArgumentList '/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART', "/LOG=$env:TEMP\again.log" -PassThru -Wait
$text = Get-Content "$env:TEMP\again.log"
Check 'setup over the running program closes it without a question' ($p.ExitCode -eq 0 -and -not ($text -match 'Message box|DeleteFile failed'))
Start-Process "$dir\mavara.exe" -WorkingDirectory $env:TEMP
Check 'the program starts after that' (WaitFor 20 { Core })

# 7. It still runs while it is removed
$u = Get-Item "$dir\unins*.exe" | Select-Object -First 1
Start-Process $u.FullName -ArgumentList $quiet -Wait; Start-Sleep 3
Check 'uninstall removes the program and shortcuts' (-not (Test-Path "$dir\mavara.exe") -and -not (Test-Path "$programs\Mavara.lnk"))
if (Test-Path $dir) { Get-ChildItem $dir -Recurse | Select-Object -First 20 FullName }
Check 'uninstall removes the start task' (-not (HasTask))
Check 'uninstall removes the start with Windows' (-not (Get-ItemProperty $run).mavara)
Check 'silent uninstall keeps the user''s servers' (Test-Path "$data\config\profiles\0.json")

# 8. A picture of every page
if ($Out) {
    New-Item -ItemType Directory -Force $Out | Out-Null
    Add-Type -AssemblyName System.Windows.Forms
    foreach ($lang in 'fa', 'en') {
        Start-Process $Setup -ArgumentList "/LANG=$lang"; Start-Sleep 6
        $w = Get-Process | Where-Object { $_.ProcessName -like 'Mavara-Setup*' -and $_.MainWindowHandle -ne 0 } | Select-Object -First 1
        Check "setup window opens ($lang)" ([bool]$w)
        foreach ($i in 1..3) {
            if (-not $w) { break }
            powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\photo.ps1" -ProcId $w.Id -Out "$Out\setup-$lang-$i-" | Out-Null
            if ($i -eq 1) { [void](New-Object -ComObject WScript.Shell).AppActivate($w.Id); Start-Sleep 1; [Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 2 }
            if ($i -eq 2) { Start-Sleep 25 }
        }
        Check "one key press installs the program ($lang)" (Test-Path "$dir\mavara.exe")
        Get-Process | Where-Object ProcessName -like 'Mavara-Setup*' | Stop-Process -Force; Start-Sleep 2
    }
    Start-Process "$dir\mavara.exe"; Start-Sleep 10
    foreach ($m in Mavaras) { powershell -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\photo.ps1" -ProcId $m.ProcessId -Out "$Out\program-" | Out-Null }
    Check 'the program opens after a new installation' (Core)
}
Write-Host "$failed failed"
exit $failed
