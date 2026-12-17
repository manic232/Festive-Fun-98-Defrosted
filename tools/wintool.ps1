param([string]$Action, [int]$ProcId, [string]$Class, [string]$Out, [int]$X, [int]$Y)
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Drawing;
public class WT { public delegate bool EP(IntPtr h, IntPtr l);
[DllImport("user32.dll")] static extern bool EnumWindows(EP f, IntPtr l);
[DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr p, EP f, IntPtr l);
[DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
[DllImport("user32.dll")] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll")] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
[DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
[DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
[DllImport("user32.dll")] static extern bool ScreenToClient(IntPtr h, ref POINT p);
[DllImport("user32.dll")] static extern IntPtr ChildWindowFromPointEx(IntPtr h, POINT p, uint f);
public struct RECT { public int L,T,R,B; } public struct POINT { public int X,Y; }
public static string Info(IntPtr h){ var t=new StringBuilder(256); var c=new StringBuilder(256); GetWindowText(h,t,256); GetClassName(h,c,256); RECT r; GetWindowRect(h,out r); return String.Format("{0} class={1} title='{2}' vis={3} rect={4},{5},{6},{7}",h,c,t,IsWindowVisible(h),r.L,r.T,r.R,r.B); }
public static List<IntPtr> Tops(uint pid){ var res=new List<IntPtr>(); EnumWindows((h,l)=>{ uint p; GetWindowThreadProcessId(h,out p); if(p==pid) res.Add(h); return true; }, IntPtr.Zero); return res; }
public static List<IntPtr> Kids(IntPtr top){ var res=new List<IntPtr>(); EnumChildWindows(top,(h,l)=>{ res.Add(h); return true; }, IntPtr.Zero); return res; }
public static string Cls(IntPtr h){ var c=new StringBuilder(256); GetClassName(h,c,256); return c.ToString(); }
public static bool Vis(IntPtr h){ return IsWindowVisible(h); }
public static void Shot(IntPtr h, string path){ RECT r; GetWindowRect(h,out r); var b=new Bitmap(Math.Max(1,r.R-r.L),Math.Max(1,r.B-r.T)); using(var g=Graphics.FromImage(b)){ var dc=g.GetHdc(); PrintWindow(h,dc,2); g.ReleaseHdc(dc);} b.Save(path, System.Drawing.Imaging.ImageFormat.Png); }
public static void Click(IntPtr top, int x, int y){ // x,y relative to window rect
  RECT r; GetWindowRect(top,out r); POINT p; p.X=r.L+x; p.Y=r.T+y; IntPtr target=top; POINT cp=p; ScreenToClient(top,ref cp);
  IntPtr ch=ChildWindowFromPointEx(top,cp,1|4); while(ch!=IntPtr.Zero && ch!=target){ target=ch; cp=p; ScreenToClient(target,ref cp); ch=ChildWindowFromPointEx(target,cp,1|4);} 
  cp=p; ScreenToClient(target,ref cp); IntPtr lp=(IntPtr)((cp.Y<<16)|(cp.X&0xffff)); PostMessage(target,0x201,(IntPtr)1,lp); PostMessage(target,0x202,IntPtr.Zero,lp); Console.WriteLine("clicked "+Info(target)); }
}
"@
$tops = @([WT]::Tops([uint32]$ProcId))
switch($Action){
 'list' { foreach($t in $tops){ [WT]::Info($t); foreach($k in [WT]::Kids($t)){ "   " + [WT]::Info($k) } } }
 'shot' { $h = $tops | Where-Object { [WT]::Cls($_) -eq $Class -and [WT]::Vis($_) } | Select-Object -First 1; if(-not $h){ $h = $tops | Where-Object { [WT]::Cls($_) -eq $Class } | Select-Object -First 1 }; [WT]::Shot([IntPtr]$h,$Out); "saved $Out" }
 'click' { $h = $tops | Where-Object { [WT]::Cls($_) -eq $Class -and [WT]::Vis($_) } | Select-Object -First 1; [WT]::Click([IntPtr]$h,$X,$Y) }
}
