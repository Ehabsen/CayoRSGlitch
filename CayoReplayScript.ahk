; ==============================================================================
; PROJECT: Cayo Perico Auto-Save Interrupt (The "No Save" Glitch)
; VERSION: 2.0 (Integrated Auto-Detection)
; DESCRIPTION: Monitors for heist completion and blocks sync IP via netsh.
; ==============================================================================

#NoEnv
#Persistent
#SingleInstance Force
SendMode Input
SetWorkingDir %A_ScriptDir%

; --- Admin Privilege Escalation ---
if not A_IsAdmin
{
    Run *RunAs "%A_ScriptFullPath%"
    ExitApp
}

; --- Configuration ---
TargetIP := "192.81.241.171"
RuleName := "123456"
; Note: 0x00D7FF is the BGR (Blue-Green-Red) hex for GTA "Passed" Gold.
; We use 'Fast RGB' mode in PixelSearch to match standard HEX.
PassedGold := 0xFFD700 

; Clean up any hanging rules from previous crashes on startup
RunWait, netsh advfirewall firewall delete rule name="%RuleName%",, Hide

OnExit("AppExit")

; Initial HUD
CustomColor = 000000 
Gui +LastFound +AlwaysOnTop -Caption +ToolWindow
Gui, Color, %CustomColor%
Gui, Font, s12 Q5, Segoe UI
Gui, Add, Text, vStatusText cWhite, SYSTEM READY: MONITORING HEIST...
WinSet, TransColor, %CustomColor% 150
Gui, Show, x10 y10 NoActivate, GlitchHUD

; Start the Auto-Detection Loop (Check every 500ms for responsiveness)
SetTimer, ScanForHeistEnd, 500
return

; ==============================================================================
; AUTO-DETECTION LOGIC
; ==============================================================================

ScanForHeistEnd:
    ; We search in the middle-top area of the screen where "HEIST PASSED" appears
    ; Adjust these coordinates if you use a non-standard resolution
    PixelSearch, Px, Py, 0, 0, %A_ScreenWidth%, %A_ScreenHeight%, %PassedGold%, 5, Fast RGB
    if (ErrorLevel = 0)
    {
        SetTimer, ScanForHeistEnd, Off ; Stop scanning once triggered
        GoSub, ActivateGlitch
    }
return

; ==============================================================================
; CORE FUNCTIONALITY
; ==============================================================================

ActivateGlitch:
    ; 1. Block outbound connection
    RunWait, netsh advfirewall firewall add rule name="%RuleName%" dir=out action=block remoteip="%TargetIP%",, Hide
    UpdateHUD("GLITCH ACTIVE: SYNC BLOCKED", "Red")
    
    ; 2. The "Safety Window" 
    ; Wait 45 seconds to bypass the transaction save, then auto-restore
    Sleep, 45000 
    
    GoSub, RestoreConnection
return

RestoreConnection:
    RunWait, netsh advfirewall firewall delete rule name="%RuleName%",, Hide
    UpdateHUD("CONNECTION RESTORED", "Green")
    Sleep, 5000
    UpdateHUD("SYSTEM READY: MONITORING HEIST...", "White")
    SetTimer, ScanForHeistEnd, On ; Re-enable monitoring
return

; --- Manual Overrides ---
^]:: GoSub, ActivateGlitch ; Manually force block
^[:: GoSub, RestoreConnection ; Manually force restore

; --- Helper Functions ---
UpdateHUD(NewText, Color) {
    GuiControl, +c%Color%, StatusText
    GuiControl,, StatusText, %NewText%
}

AppExit() {
    global RuleName
    RunWait, netsh advfirewall firewall delete rule name="%RuleName%",, Hide
    ExitApp
}