@echo off
title Max Gaming Hardening v2 - Safaire
color 0A

:: ----------------------------------------------------
:: 0. Admin check
:: ----------------------------------------------------
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Run this script as Administrator.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo  Max Gaming Hardening v2  -  START
echo ==========================================
echo.

:: ----------------------------------------------------
:: 1. Create a restore point (if System Protection is on)
:: ----------------------------------------------------
echo [1/10] Creating a system restore point (if enabled)...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {Checkpoint-Computer -Description 'MaxGamingHardening_v2' -RestorePointType 'MODIFY_SETTINGS'} catch {}"

:: ----------------------------------------------------
:: 2. Microsoft Defender: strong protection
:: ----------------------------------------------------
echo [2/10] Enabling strong Microsoft Defender settings...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    Set-MpPreference -DisableRealtimeMonitoring 0;
    Set-MpPreference -MAPSReporting Advanced;
    Set-MpPreference -SubmitSamplesConsent Always;
    Set-MpPreference -DisableBehaviorMonitoring 0;
    Set-MpPreference -DisableIOAVProtection 0;
    Set-MpPreference -DisableScriptScanning 0;
    Set-MpPreference -DisableRemovableDriveScanning 0;
    Set-MpPreference -DisableArchiveScanning 0;
    Set-MpPreference -DisableEmailScanning 0;
    Set-MpPreference -DisableBlockAtFirstSeen 0;
    Set-MpPreference -PUAProtection Enabled;
    Set-MpPreference -CloudBlockLevel High;
    Set-MpPreference -CloudExtendedTimeout 50;
    Set-MpPreference -EnableNetworkProtection Enabled;
    Set-MpPreference -CheckForSignaturesBeforeRunningScan 1;
    Set-MpPreference -SignatureUpdateInterval 8
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 3. Safe-for-competitive Attack Surface Reduction (ASR)
::    Focused on Office/macros/scripts, not games/anti-cheats.
:: ----------------------------------------------------
echo [3/10] Enabling safe-for-competitive ASR rules...

:: ASR rule IDs (kept as inline comments in batch, not PowerShell, so the
:: backtick-line-continuation isn't broken):
::   be9ba2d9-... Block executable content from email/webmail
::   b2b3f03d-... Block untrusted/unsigned from USB
::   9e6c4e1f-... Block credential stealing from LSASS
::   d4f940ab-... Block Office apps creating child processes
::   d3e037e1-... Block js/vbs launching downloaded executables
::   5beb7efe-... Block obfuscated scripts
::   3b576869-... Block Office creating executable content
::   26190899-... Block Office comm apps child processes
::   92e97fa1-... Block Win32 API calls from Office macros
::   7674ba52-... Block Adobe Reader child processes
::   75668c1f-... Block Office injecting into other processes
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $ids = @(
      'be9ba2d9-53ea-4cdc-84e5-9b1eeee46550',
      'b2b3f03d-6a65-4f7b-a9c7-1c7ef74a9ba4',
      '9e6c4e1f-7d60-472f-ba1a-a39ef669e4b2',
      'd4f940ab-401b-4efc-aadc-ad5f3c50688a',
      'd3e037e1-3eb8-44c8-a917-57927947596d',
      '5beb7efe-fd9a-4556-801d-275e5ffc04cc',
      '3b576869-a4ec-4529-8536-b80a7769e899',
      '26190899-1602-49e8-8b27-eb1d0a1ce869',
      '92e97fa1-2edf-4476-bdd6-9dd0b4dddc7b',
      '7674ba52-37eb-4a4f-a9a1-f0f9a1619a2c',
      '75668c1f-73b5-4cf0-bb93-3ecf5cb7cc84'
    );
    $acts = @(); foreach ($i in $ids) { $acts += 'Enabled' };
    Set-MpPreference -AttackSurfaceReductionRules_Ids $ids -AttackSurfaceReductionRules_Actions $acts
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 4. Core network hardening (host firewall, SMB, LLMNR)
:: ----------------------------------------------------
echo [4/10] Hardening Windows Firewall and network stack...

netsh advfirewall set allprofiles state on >nul 2>&1

:: Block inbound SMB (TCP 445, 139)
netsh advfirewall firewall add rule name="Block_Inbound_SMB_445" ^
 dir=in action=block protocol=TCP localport=445 profile=any >nul 2>&1

netsh advfirewall firewall add rule name="Block_Inbound_SMB_139" ^
 dir=in action=block protocol=TCP localport=139 profile=any >nul 2>&1

:: Block inbound Remote PowerShell
netsh advfirewall firewall add rule name="Block_Inbound_Remote_PowerShell" ^
 dir=in action=block program="%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" profile=any >nul 2>&1

:: Disable LLMNR (multicast name resolution)
reg add "HKLM\Software\Policies\Microsoft\Windows NT\DNSClient" /v EnableMulticast /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------
:: 5. Disable legacy Windows components
:: ----------------------------------------------------
echo [5/10] Disabling legacy features (SMB1, PSv2, WorkFolders)...

dism /Online /Disable-Feature /FeatureName:SMB1Protocol /NoRestart >nul 2>&1
dism /Online /Disable-Feature /FeatureName:MicrosoftWindowsPowerShellV2 /NoRestart >nul 2>&1
dism /Online /Disable-Feature /FeatureName:WorkFolders-Client /NoRestart >nul 2>&1

:: ----------------------------------------------------
:: 6. Exploit protection / memory hygiene
:: ----------------------------------------------------
echo [6/10] Enabling system-wide exploit mitigations and pagefile clearing...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    Set-ProcessMitigation -System -Enable DEP,SEHOP,ForceRelocateImages,BottomUp,HighEntropy;
  } catch { Write-Host $_ }"

:: Clear pagefile at shutdown
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" ^
 /v ClearPageFileAtShutdown /t REG_DWORD /d 1 /f >nul 2>&1

:: ----------------------------------------------------
:: 7. Security auditing + SmartScreen
:: ----------------------------------------------------
echo [7/10] Enabling full auditing and SmartScreen...

auditpol /set /category:* /success:enable /failure:enable >nul 2>&1

reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v EnableSmartScreen /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v ShellSmartScreenLevel /t REG_SZ /d Block /f >nul 2>&1

:: ----------------------------------------------------
:: 8. Defender performance exclusions - processes
::     Launchers, games, OBS, Discord, NVIDIA, capture.
:: ----------------------------------------------------
echo [8/10] Adding Defender process exclusions (launchers, OBS, Discord, NVIDIA)...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $procs = @(
      'C:\Program Files (x86)\Steam\steam.exe',
      'C:\Program Files (x86)\Battle.net\Battle.net.exe',
      'C:\Program Files\Battle.net\Battle.net.exe',
      'C:\Program Files\Epic Games\Launcher\Portal\Binaries\Win64\EpicGamesLauncher.exe',
      'C:\Riot Games\Riot Client\RiotClientServices.exe',
      'C:\Program Files\Rockstar Games\Launcher\Launcher.exe',
      'C:\Program Files (x86)\Ubisoft\Ubisoft Game Launcher\UbisoftConnect.exe',
      'C:\Program Files\Electronic Arts\EA Desktop\EA Desktop.exe',
      'C:\Program Files\Electronic Arts\EA Desktop\EADesktop.exe',
      'C:\Program Files (x86)\Origin\Origin.exe',
      'C:\Program Files (x86)\FACEIT AC\faceit.exe',
      'C:\Program Files (x86)\Minecraft Launcher\MinecraftLauncher.exe',
      'C:\Program Files\WindowsApps\Microsoft.GamingApp_8wekyb3d8bbwe\GamingApp.exe',
      'C:\Program Files (x86)\GalaxyClient\GalaxyClient.exe',
      'C:\Program Files\obs-studio\bin\64bit\obs64.exe',
      'C:\Program Files\NVIDIA Corporation\NvContainer\nvcontainer.exe',
      \"$env:USERPROFILE\AppData\Local\Discord\Update.exe\",
      \"$env:USERPROFILE\AppData\Local\Discord\Discord.exe\"
    )
    foreach ($p in $procs) {
      if (Test-Path $p) {
        Add-MpPreference -ExclusionProcess $p
      }
    }
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 9. Defender performance exclusions - paths (C: games/libs)
:: ----------------------------------------------------
echo [9/10] Adding Defender path exclusions for C: game-related folders...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $pathsC = @(
      'C:\Program Files (x86)\Steam',
      'C:\Program Files (x86)\Battle.net',
      'C:\Program Files\Battle.net',
      'C:\Program Files\Epic Games',
      'C:\Riot Games',
      'C:\Program Files\Rockstar Games',
      'C:\Program Files (x86)\Ubisoft',
      'C:\Program Files\Electronic Arts',
      'C:\Program Files (x86)\Origin Games',
      'C:\Program Files (x86)\GOG Galaxy',
      'C:\Program Files\obs-studio',
      'C:\Program Files\NVIDIA Corporation',
      'C:\Program Files\WindowsApps',
      \"$env:USERPROFILE\Videos\Captures\",
      \"$env:USERPROFILE\AppData\Local\Discord\"
    )
    foreach ($p in $pathsC) {
      if (Test-Path $p) {
        Add-MpPreference -ExclusionPath $p
      }
    }
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 9b. Defender performance exclusions - E: game SSD
::     Based on your screenshot.
:: ----------------------------------------------------
echo [9b/10] Adding Defender path exclusions for E: SSD game libraries...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $pathsE = @(
      'E:\BlizzardLibrary',
      'E:\EpicLibrary',
      'E:\SteamLibrary',
      'E:\XboxLibrary',
      'E:\Game Capture',
      'E:\convergence',
      'E:\Program Files',
      'E:\Wabbajack',
      'E:\WindowsApps',
      'E:\VhpSystem',
      'E:\.GamingRoot'
    )
    foreach ($p in $pathsE) {
      if (Test-Path $p) {
        Add-MpPreference -ExclusionPath $p
      }
    }
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 10. Done
:: ----------------------------------------------------
echo.
echo ==========================================
echo  Max Gaming Hardening v2  -  COMPLETE
echo  Reboot is strongly recommended.
echo ==========================================
echo.
pause
