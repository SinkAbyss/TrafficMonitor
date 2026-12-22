# Measures the left-aligned primary taskbar. Does not write settings.
[CmdletBinding()]
param([ValidateRange(0,128)][int]$Gap = 6)

$ErrorActionPreference = 'Stop'
function Get-TaskbarReservation {
    param([int]$Left, [int]$TrayLeft, [int]$Dpi, [int]$Gap)
    if ($Dpi -le 0 -or $TrayLeft -le $Left) { throw 'Invalid taskbar geometry.' }
    $width = [int][Math]::Ceiling(($TrayLeft - $Left) * 96.0 / $Dpi) + $Gap
    [pscustomobject]@{
        target = 'Microsoft.UI.Xaml.Controls.ItemsRepeater#TaskbarFrameRepeater'
        styles = @("Margin=0,0,$width,0")
    }
}
if ($MyInvocation.InvocationName -eq '.') { return }

if ((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced').TaskbarAl -ne 0) {
    throw 'This rule is for the left-aligned Windows 11 taskbar only.'
}
$ep = Get-ItemProperty 'HKCU:\Software\ExplorerPatcher' -ErrorAction SilentlyContinue
if ($null -ne $ep.OldTaskbar -and $ep.OldTaskbar -ne 0) {
    throw 'ExplorerPatcher replacement taskbar selected. Do not apply Windows 11 styles.'
}
if ($null -ne $ep) {
    Write-Warning 'ExplorerPatcher settings detected. Verify mod compatibility before applying a rule.'
}
if (-not ('TrafficMonitor.TaskbarGeometry' -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
namespace TrafficMonitor {
    public static class TaskbarGeometry {
        [StructLayout(LayoutKind.Sequential)]
        public struct Rect { public int Left, Top, Right, Bottom; }
        [DllImport("user32.dll", CharSet=CharSet.Unicode)]
        public static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string cls, string title);
        [DllImport("user32.dll")]
        public static extern bool GetWindowRect(IntPtr hwnd, out Rect bounds);
        [DllImport("user32.dll")]
        public static extern uint GetDpiForWindow(IntPtr hwnd);
        [DllImport("user32.dll")]
        public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
        public static IntPtr Find(IntPtr parent, string cls, string title) {
            IntPtr hwnd = FindWindowEx(parent, IntPtr.Zero, cls, title);
            if (hwnd == IntPtr.Zero) throw new InvalidOperationException("Window not found: " + cls + title);
            return hwnd;
        }
        public static Rect Read(IntPtr hwnd) {
            Rect r;
            if (!GetWindowRect(hwnd, out r) || r.Right <= r.Left)
                throw new InvalidOperationException("Cannot measure taskbar window.");
            return r;
        }
        public static int[] Measure() {
            IntPtr old = SetThreadDpiAwarenessContext(new IntPtr(-4));
            if (old == IntPtr.Zero) throw new InvalidOperationException("DPI context unavailable.");
            try {
                IntPtr bar = Find(IntPtr.Zero, "Shell_TrayWnd", null);
                Find(bar, "Windows.UI.Composition.DesktopWindowContentBridge", null);
                Rect taskbar = Read(bar);
                Rect monitor = Read(Find(bar, null, "TrafficMonitorTaskbarWindow"));
                Rect tray = Read(Find(bar, "TrayNotifyWnd", null));
                if (monitor.Left < taskbar.Left || monitor.Top >= taskbar.Bottom ||
                    monitor.Bottom <= taskbar.Top || monitor.Right > tray.Left + 2)
                    throw new InvalidOperationException("Check taskbar position and horizontal offset.");
                return new int[] {monitor.Left, tray.Left, (int)GetDpiForWindow(bar)};
            } finally { SetThreadDpiAwarenessContext(old); }
        }
    }
}
"@
}
$geometry = [TrafficMonitor.TaskbarGeometry]::Measure()
Get-TaskbarReservation $geometry[0] $geometry[1] $geometry[2] $Gap | ConvertTo-Json
