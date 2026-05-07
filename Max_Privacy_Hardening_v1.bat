@echo off
title Max Privacy Hardening v1 - Safaire
color 0B

:: ----------------------------------------------------
:: Companion to Max_Gaming_Hardening_v2.bat
:: Goal:  maximum Windows privacy that still allows
::        Vanguard / EAC / BattlEye / Ricochet / VAC /
::        FACEIT to load, AND keeps Claude Code, npm,
::        and Node.js working without friction.
::
:: Reboot once after running this script.
:: ----------------------------------------------------

:: 0. Admin check
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Run this script as Administrator.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo  Max Privacy Hardening v1  -  START
echo ==========================================
echo.

:: ----------------------------------------------------
:: 1. Restore point
:: ----------------------------------------------------
echo [1/14] Creating a system restore point (if enabled)...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try { Checkpoint-Computer -Description 'MaxPrivacyHardening_v1' -RestorePointType 'MODIFY_SETTINGS' } catch {}"

:: ----------------------------------------------------
:: 2. Diagnostic data: Required (lowest non-zero on Home/Pro)
::    AllowTelemetry: 0=Security (Enterprise/Edu only), 1=Required,
::    2=Enhanced (deprecated), 3=Optional. We force 1 and turn off
::    everything optional. Safe for all anti-cheats.
:: ----------------------------------------------------
echo [2/14] Minimizing Windows telemetry...
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v AllowTelemetry /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v DoNotShowFeedbackNotifications /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v AllowDeviceNameInTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v LimitDiagnosticLogCollection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v LimitDumpCollection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v DisableOneSettingsDownloads /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\DataCollection" /v DisableEnterpriseAuthProxy /t REG_DWORD /d 1 /f >nul 2>&1

:: Application Compatibility / CEIP / Inventory
reg add "HKLM\Software\Policies\Microsoft\Windows\AppCompat" /v AITEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppCompat" /v DisableInventory /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppCompat" /v DisableUAR /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\SQMClient\Windows" /v CEIPEnable /t REG_DWORD /d 0 /f >nul 2>&1

:: Error Reporting upload off (Defender behavior unchanged)
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Error Reporting" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Error Reporting" /v DontSendAdditionalData /t REG_DWORD /d 1 /f >nul 2>&1

:: ----------------------------------------------------
:: 3. Per-user privacy: ad ID, activity history, suggestions
:: ----------------------------------------------------
echo [3/14] Disabling advertising ID, activity history, and suggestions...

:: Advertising ID
reg add "HKLM\Software\Policies\Microsoft\Windows\AdvertisingInfo" /v DisabledByGroupPolicy /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1

:: Activity History / Timeline / clipboard cloud sync
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v EnableActivityFeed /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v PublishUserActivities /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v UploadUserActivities /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v AllowClipboardHistory /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\System" /v AllowCrossDeviceClipboard /t REG_DWORD /d 0 /f >nul 2>&1

:: Tailored experiences / suggestions / lockscreen ads / tips
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Privacy" /v TailoredExperiencesWithDiagnosticDataEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsConsumerFeatures /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableTailoredExperiencesWithDiagnosticData /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableSoftLanding /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsSpotlightFeatures /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsSpotlightOnActionCenter /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v DisableWindowsSpotlightOnSettings /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\CloudContent" /v ConfigureWindowsSpotlight /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338388Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338389Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353698Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SystemPaneSuggestionsEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SilentInstalledAppsEnabled /t REG_DWORD /d 0 /f >nul 2>&1

:: Settings page suggestions / "Get even more out of Windows"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" /v ScoobeSystemSettingEnabled /t REG_DWORD /d 0 /f >nul 2>&1

:: Feedback frequency: never
reg add "HKCU\Software\Microsoft\Siuf\Rules" /v NumberOfSIUFInPeriod /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Siuf\Rules" /v PeriodInNanoSeconds /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------
:: 4. Cortana, Bing in Start, web search
:: ----------------------------------------------------
echo [4/14] Disabling Cortana and web results in Start...
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Search" /v DisableWebSearch /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Search" /v ConnectedSearchUseWeb /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Search" /v AllowSearchToUseLocation /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\Windows Search" /v AllowCloudSearch /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BingSearchEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v CortanaConsent /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------
:: 5. Location, sensors, app permissions defaults
::    "Deny" defaults for non-essential broker access. Camera and
::    microphone left at user-level so games/voice chat still work.
:: ----------------------------------------------------
echo [5/14] Tightening location and sensor permissions...
reg add "HKLM\Software\Policies\Microsoft\Windows\LocationAndSensors" /v DisableLocation /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\LocationAndSensors" /v DisableLocationScripting /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\LocationAndSensors" /v DisableSensors /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}" /v SensorPermissionState /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessLocation /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessAccountInfo /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessContacts /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessCalendar /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessCallHistory /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessEmail /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessMessaging /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessPhone /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessTasks /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsActivateWithVoice /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsActivateWithVoiceAboveLock /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsGetDiagnosticInfo /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsAccessMotion /t REG_DWORD /d 2 /f >nul 2>&1

:: Speech recognition / inking & typing personalization
reg add "HKCU\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy" /v HasAccepted /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization" /v RestrictImplicitInkCollection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization" /v RestrictImplicitTextCollection /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization\TrainedDataStore" /v HarvestContacts /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Personalization\Settings" /v AcceptedPrivacyPolicy /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------
:: 6. WiFi Sense, sync settings, Find My Device
:: ----------------------------------------------------
echo [6/14] Disabling WiFi Sense, settings sync, and Find My Device...
reg add "HKLM\Software\Microsoft\PolicyManager\default\WiFi\AllowWiFiHotSpotReporting" /v Value /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\PolicyManager\default\WiFi\AllowAutoConnectToWiFiSenseHotspots" /v Value /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\FindMyDevice" /v AllowFindMyDevice /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\SettingSync" /v DisableSettingSync /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Windows\SettingSync" /v DisableSettingSyncUserOverride /t REG_DWORD /d 1 /f >nul 2>&1

:: ----------------------------------------------------
:: 7. Edge / Office / Store privacy policies
:: ----------------------------------------------------
echo [7/14] Hardening Edge, Office, and Store privacy...
reg add "HKLM\Software\Policies\Microsoft\Edge" /v DiagnosticData /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v MetricsReportingEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v PersonalizationReportingEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v EdgeShoppingAssistantEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v HubsSidebarEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v SearchSuggestEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v BrowserSignin /t REG_DWORD /d 0 /f >nul 2>&1

reg add "HKCU\Software\Policies\Microsoft\Office\Common\ClientTelemetry" /v DisableTelemetry /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Office\Common\ClientTelemetry" /v SendTelemetry /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Office\16.0\Common" /v QMEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Office\16.0\Common\Feedback" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1

reg add "HKLM\Software\Policies\Microsoft\WindowsStore" /v DisableOSUpgrade /t REG_DWORD /d 0 /f >nul 2>&1

:: Lock screen ads, Start ads, "Tips on the lock screen"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v RotatingLockScreenEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v RotatingLockScreenOverlayEnabled /t REG_DWORD /d 0 /f >nul 2>&1

:: ----------------------------------------------------
:: 8. Disable telemetry / non-essential services
::    Anti-cheat-safe set. Does NOT touch BFE, MpsSvc, BITS,
::    CryptSvc, CDPSvc, Xbox*, vgc, EasyAntiCheat, BEService.
:: ----------------------------------------------------
echo [8/14] Disabling telemetry and unused services...
for %%S in (
    DiagTrack
    dmwappushservice
    diagsvc
    diagnosticshub.standardcollector.service
    MapsBroker
    RetailDemo
    WMPNetworkSvc
    lfsvc
    PcaSvc
    WerSvc
) do (
    sc stop %%S >nul 2>&1
    sc config %%S start= disabled >nul 2>&1
)

:: ----------------------------------------------------
:: 9. Disable known telemetry scheduled tasks
:: ----------------------------------------------------
echo [9/14] Disabling telemetry scheduled tasks...
for %%T in (
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser"
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "\Microsoft\Windows\Application Experience\StartupAppTask"
    "\Microsoft\Windows\Application Experience\PcaPatchDbTask"
    "\Microsoft\Windows\Autochk\Proxy"
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "\Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask"
    "\Microsoft\Windows\Feedback\Siuf\DmClient"
    "\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload"
    "\Microsoft\Windows\Windows Error Reporting\QueueReporting"
    "\Microsoft\Windows\Maps\MapsToastTask"
    "\Microsoft\Windows\Maps\MapsUpdateTask"
    "\Microsoft\Windows\Clip\License Validation"
) do (
    schtasks /Change /TN %%T /Disable >nul 2>&1
)

:: ----------------------------------------------------
:: 10. Network privacy: NetBIOS, WPAD, mDNS, Teredo
::     (LLMNR is already off via the v2 hardening script.)
:: ----------------------------------------------------
echo [10/14] Disabling NetBIOS, WPAD, mDNS, and Teredo...

:: Disable NetBIOS over TCP/IP on every adapter (option 2 = Disable)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -Filter 'TcpipNetbiosOptions IS NOT NULL' |
      ForEach-Object {
        try { Invoke-CimMethod -InputObject $_ -MethodName SetTcpipNetbios -Arguments @{TcpipNetbios=2} | Out-Null } catch {}
      }
  } catch { Write-Host $_ }"

:: WPAD off (per-user)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v AutoDetect /t REG_DWORD /d 0 /f >nul 2>&1
:: Disable WinHTTP web proxy auto-discovery service
sc stop WinHttpAutoProxySvc >nul 2>&1
sc config WinHttpAutoProxySvc start= demand >nul 2>&1

:: mDNS off (Windows 10 2004+ / Windows 11)
reg add "HKLM\System\CurrentControlSet\Services\Dnscache\Parameters" /v EnableMDNS /t REG_DWORD /d 0 /f >nul 2>&1

:: Teredo off, 6to4 disabled, ISATAP disabled (reduces v6 leakage surface)
netsh interface teredo set state disabled >nul 2>&1
netsh interface 6to4 set state disabled >nul 2>&1
netsh interface isatap set state disabled >nul 2>&1

:: ----------------------------------------------------
:: 11. DNS over HTTPS - Cloudflare 1.1.1.1 / 1.0.0.1
::     Edit the IPs/templates below if you prefer Quad9 or NextDNS.
::     Cloudflare:  1.1.1.1 / 1.0.0.1   https://cloudflare-dns.com/dns-query
::     Quad9:       9.9.9.9 / 149.112.112.112  https://dns.quad9.net/dns-query
:: ----------------------------------------------------
echo [11/14] Configuring DNS over HTTPS (Cloudflare 1.1.1.1)...
netsh dns add encryption server=1.1.1.1 dohtemplate=https://cloudflare-dns.com/dns-query autoupgrade=yes udpfallback=no >nul 2>&1
netsh dns add encryption server=1.0.0.1 dohtemplate=https://cloudflare-dns.com/dns-query autoupgrade=yes udpfallback=no >nul 2>&1

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $ifs = Get-NetAdapter -Physical | Where-Object Status -eq 'Up';
    foreach ($i in $ifs) {
      try { Set-DnsClientServerAddress -InterfaceIndex $i.ifIndex -ServerAddresses ('1.1.1.1','1.0.0.1') } catch {}
    }
    Clear-DnsClientCache
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 12. SmartScreen + URL filtering for Edge
::     Keeps phishing/malware checks but disables tracking-style
::     personalization. Anti-cheat compatible.
:: ----------------------------------------------------
echo [12/14] Hardening SmartScreen for Edge...
reg add "HKLM\Software\Policies\Microsoft\Edge" /v SmartScreenEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v SmartScreenPuaEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Policies\Microsoft\Edge" /v PreventSmartScreenPromptOverride /t REG_DWORD /d 1 /f >nul 2>&1

:: ----------------------------------------------------
:: 13. Defender exclusions for Claude Code, Node, npm, VS Code
::     Keeps "use Claude stress-free" experience: prevents AV
::     scanning from churning npm caches and slowing CLI runs.
::     None of these excluded paths run kernel-mode code that
::     would interfere with anti-cheats.
:: ----------------------------------------------------
echo [13/14] Adding Defender exclusions for Claude Code / Node / VS Code...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "try {
    $paths = @(
      \"$env:USERPROFILE\.claude\",
      \"$env:LOCALAPPDATA\AnthropicClaude\",
      \"$env:LOCALAPPDATA\Programs\claude-code\",
      \"$env:APPDATA\npm\",
      \"$env:APPDATA\npm-cache\",
      \"$env:LOCALAPPDATA\npm-cache\",
      'C:\Program Files\nodejs',
      \"$env:LOCALAPPDATA\Programs\Microsoft VS Code\",
      \"$env:APPDATA\Code\",
      \"$env:USERPROFILE\.vscode\"
    );
    foreach ($p in $paths) { if (Test-Path $p) { Add-MpPreference -ExclusionPath $p } }

    $procs = @(
      'C:\Program Files\nodejs\node.exe',
      \"$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe\",
      \"$env:LOCALAPPDATA\Programs\claude-code\claude.exe\",
      \"$env:LOCALAPPDATA\AnthropicClaude\Claude.exe\"
    );
    foreach ($x in $procs) { if (Test-Path $x) { Add-MpPreference -ExclusionProcess $x } }
  } catch { Write-Host $_ }"

:: ----------------------------------------------------
:: 14. Done
:: ----------------------------------------------------
echo.
echo ==========================================
echo  Max Privacy Hardening v1  -  COMPLETE
echo ==========================================
echo.
echo Manual steps the script CAN'T do for you:
echo  - BIOS:  Secure Boot ON, TPM 2.0 / fTPM / PTT ON
echo           (required by Vanguard on Windows 11)
echo  - Windows Security ^> Device Security ^> Core Isolation:
echo           Memory Integrity ON (also required by Vanguard)
echo  - Settings ^> Accounts: switch to a local account, or use
echo           a Microsoft account dedicated to gaming only
echo  - Browser:  Firefox + uBlock Origin (or Brave); disable
echo              third-party cookies and any Chrome/Edge sync
echo  - Use a separate gaming Windows user with no PII
echo  - Reboot now to apply telemetry/service changes.
echo.
pause
