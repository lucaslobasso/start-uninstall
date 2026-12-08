# Drives the real Start menu with SendInput to capture docs/*.png against the fake test app (see setup.ps1; compile app.cs/remover.cs with csc first).
# The click coordinates are specific to one screen layout: re-measure them (UIA rects) before reuse. Never use a real app.
param([string]$Step)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes
Add-Type @'
using System;using System.Runtime.InteropServices;
public class In{
 [StructLayout(LayoutKind.Sequential)]public struct MI{public int dx,dy;public uint data,flags,time;public IntPtr extra;}
 [StructLayout(LayoutKind.Sequential)]public struct KI{public ushort vk,scan;public uint flags,time;public IntPtr extra;}
 [StructLayout(LayoutKind.Explicit)]public struct U{[FieldOffset(0)]public MI mi;[FieldOffset(0)]public KI ki;}
 [StructLayout(LayoutKind.Sequential)]public struct INPUT{public uint type;public U u;}
 [DllImport("user32.dll")]public static extern uint SendInput(uint n,INPUT[] i,int sz);
 [DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();
 public static void Mouse(int x,int y,uint flags){var i=new INPUT[1];i[0].type=0;i[0].u.mi.dx=x;i[0].u.mi.dy=y;i[0].u.mi.flags=flags;SendInput(1,i,Marshal.SizeOf(typeof(INPUT)));}
 public static void Key(ushort vk,bool up){var i=new INPUT[1];i[0].type=1;i[0].u.ki.vk=vk;i[0].u.ki.flags=up?2u:0u;SendInput(1,i,Marshal.SizeOf(typeof(INPUT)));}
}
'@
[In]::SetProcessDPIAware() | Out-Null
$sw=[Windows.Forms.SystemInformation]::VirtualScreen
function Shot($path,$rect){ $b=New-Object Drawing.Bitmap $sw.Width,$sw.Height,([Drawing.Imaging.PixelFormat]::Format24bppRgb); $g=[Drawing.Graphics]::FromImage($b); $g.CopyFromScreen($sw.Left,$sw.Top,0,0,$b.Size); $b.Save($path); $g.Dispose();$b.Dispose() }
function MoveTo($x,$y){ # absolute over virtual desktop, in 3 hops so Start sees real moves
  $ax=[int](($x-$sw.Left)*65535/($sw.Width-1)); $ay=[int](($y-$sw.Top)*65535/($sw.Height-1))
  [In]::Mouse($ax,$ay,0x8001 -bor 0x4000) }   # MOVE|ABSOLUTE|VIRTUALDESK
function Click($right){ if($right){[In]::Mouse(0,0,0x8);Start-Sleep -Milliseconds 60;[In]::Mouse(0,0,0x10)}else{[In]::Mouse(0,0,0x2);Start-Sleep -Milliseconds 60;[In]::Mouse(0,0,0x4)} }
function Find($pat){
  $root=[Windows.Automation.AutomationElement]::RootElement
  $all=$root.FindAll('Children',[Windows.Automation.Condition]::TrueCondition)
  foreach($w in $all){ if($w.Current.ClassName -in 'Windows.UI.Core.CoreWindow','Shell_TrayWnd' -or $w.Current.Name -match 'Start|Search'){
    $els=$w.FindAll('Descendants',[Windows.Automation.Condition]::TrueCondition)
    foreach($e in $els){ if($e.Current.Name -match $pat -and -not $e.Current.BoundingRectangle.IsEmpty){ [pscustomobject]@{N=$e.Current.Name;T=$e.Current.ControlType.ProgrammaticName;R=$e.Current.BoundingRectangle;Id=$e.Current.AutomationId} } } } }
}
"virtual: $($sw.Left),$($sw.Top) $($sw.Width)x$($sw.Height)"
if($Step -eq 'open'){ [In]::Key(0x5B,$false);[In]::Key(0x5B,$true); Start-Sleep 2; [Windows.Forms.SendKeys]::SendWait('Fake Uninstall Test'); Start-Sleep 3; Shot "$PSScriptRoot\s1.png"; Find 'Fake Uninstall' | ft -auto | Out-String -Width 250 }
if($Step -eq 'find'){ Find 'Fake Uninstall' | ft -auto | Out-String -Width 250 }
if($Step -eq 'shot'){ Shot "$PSScriptRoot\s0.png" }
if($Step -eq 'win'){ [In]::Key(0x5B,$false);[In]::Key(0x5B,$true); Start-Sleep 2; Shot "$PSScriptRoot\s0.png"; $fg=[In]::GetForegroundWindow(); $e=[Windows.Automation.AutomationElement]::FromHandle($fg); "fg: $($e.Current.Name) / $($e.Current.ClassName)" }
if($Step -eq 'ctrlesc'){ [Windows.Forms.SendKeys]::SendWait('^{ESC}'); Start-Sleep 2; Shot "$PSScriptRoot\s0.png"; $fg=[In]::GetForegroundWindow(); $e=[Windows.Automation.AutomationElement]::FromHandle($fg); "fg: $($e.Current.Name) / $($e.Current.ClassName)"; $r=$e.Current.BoundingRectangle; "$r" }
if($Step -eq 'type'){ $fg=[In]::GetForegroundWindow(); $e=[Windows.Automation.AutomationElement]::FromHandle($fg); if($e.Current.Name -ne 'Search'){ 'abort: fg is '+$e.Current.Name; exit }
  [Windows.Forms.SendKeys]::SendWait('Fake Uninstall Test'); Start-Sleep 3; Shot "$PSScriptRoot\s1.png"; Find 'Fake Uninstall' | ft -auto | Out-String -Width 250 }
if($Step -eq 'rclick'){ $fg=[In]::GetForegroundWindow(); $e=[Windows.Automation.AutomationElement]::FromHandle($fg); if($e.Current.Name -ne 'Search'){ 'abort: fg is '+$e.Current.Name; exit }
  foreach($p in @(@(1300,600),@(1400,650),@(1480,695),@(1494,702))){ MoveTo $p[0] $p[1]; Start-Sleep -Milliseconds 250 }
  Start-Sleep 1; Click $true; Start-Sleep 1.5; Shot "$PSScriptRoot\s2.png" }
if($Step -eq 'uninst'){
  foreach($p in @(@(1520,820),@(1555,865),@(1564,878))){ MoveTo $p[0] $p[1]; Start-Sleep -Milliseconds 250 }
  Start-Sleep 1; Click $false; Start-Sleep 0.5; Shot "$PSScriptRoot\s3a.png"; Start-Sleep 3; Shot "$PSScriptRoot\s3.png" }

