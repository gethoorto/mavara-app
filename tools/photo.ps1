param([int]$ProcId,[string]$Out)
Add-Type -ReferencedAssemblies System.Drawing @"
using System;using System.Text;using System.Drawing;using System.Runtime.InteropServices;
public class W{
 [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
 delegate bool P(IntPtr h,IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(P p,IntPtr l);
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
 [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
 [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h,out R r);
 [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h,IntPtr dc,uint f);
 public struct R{public int l,t,r,b;}
 public static void Go(int pid,string o){SetProcessDPIAware();int n=0;EnumWindows((h,l)=>{uint p;GetWindowThreadProcessId(h,out p);if(p==pid&&IsWindowVisible(h)){R r;GetWindowRect(h,out r);int w=r.r-r.l,q=r.b-r.t;if(w>60&&q>60){var s=new StringBuilder(300);GetWindowText(h,s,300);var b=new Bitmap(w,q);using(var g=Graphics.FromImage(b)){var d=g.GetHdc();PrintWindow(h,d,2);g.ReleaseHdc(d);}b.Save(o+n+".png");Console.WriteLine(o+n+".png "+w+"x"+q+" "+s);n++;}}return true;},IntPtr.Zero);}
}
"@
[Console]::OutputEncoding=[Text.Encoding]::UTF8
[W]::Go($ProcId,$Out)
