$ErrorActionPreference = 'Stop'
. "$PSScriptRoot/Get-TaskbarReservation.ps1"
foreach ($case in @(
    @(1793,1996,192,6,108),
    @(-1100,-897,192,6,108),
    @(100,201,96,0,101),
    @(100,201,120,6,87),
    @(100,201,144,6,74),
    @(100,201,168,6,64)
)) {
    $rule = Get-TaskbarReservation $case[0] $case[1] $case[2] $case[3]
    if ($rule.styles[0] -ne "Margin=0,0,$($case[4]),0") { throw "Failed: $case" }
}
foreach ($case in @(@(100,100,96), @(100,90,96), @(100,200,0))) {
    try { Get-TaskbarReservation $case[0] $case[1] $case[2] 6 }
    catch { if ($_.Exception.Message -eq 'Invalid taskbar geometry.') { continue }; throw }
    throw "Invalid geometry accepted: $case"
}
'9 tests passed'
