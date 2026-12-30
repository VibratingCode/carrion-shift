// hide.exe <program> args...   Runs a program on a desktop of its own, which nobody sees: no window, no taskbar button. Passes output and exit code on, and takes the program down with it.
using System;using System.Runtime.InteropServices;
class Hide{
[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)] struct SI{public int cb;public string r,desk,title;public int x,y,w,h,cx,cy,fill,flags;public short show,r2;public IntPtr r3,i,o,e;}
[StructLayout(LayoutKind.Sequential)] struct PI{public IntPtr p,t;public int pid,tid;}
[StructLayout(LayoutKind.Sequential)] struct JL{public long a,b;public uint flags;public UIntPtr c,d;public uint e;public UIntPtr f;public uint g,h;public ulong i1,i2,i3,i4,i5,i6;public UIntPtr m1,m2,m3,m4;}
[DllImport("user32",CharSet=CharSet.Unicode,SetLastError=true)] static extern IntPtr CreateDesktop(string n,IntPtr a,IntPtr b,int f,uint acc,IntPtr s);
[DllImport("kernel32",CharSet=CharSet.Unicode,SetLastError=true)] static extern bool CreateProcess(string a,System.Text.StringBuilder c,IntPtr p,IntPtr t,bool inh,uint f,IntPtr env,string dir,ref SI s,out PI i);
[DllImport("kernel32")] static extern IntPtr GetStdHandle(int n);
[DllImport("kernel32")] static extern bool SetHandleInformation(IntPtr h,int m,int f);
[DllImport("kernel32")] static extern uint WaitForSingleObject(IntPtr h,uint ms);
[DllImport("kernel32")] static extern uint ResumeThread(IntPtr h);
[DllImport("kernel32")] static extern bool TerminateProcess(IntPtr h,uint c);
[DllImport("kernel32")] static extern bool GetExitCodeProcess(IntPtr h,out int c);
[DllImport("kernel32",SetLastError=true)] static extern IntPtr CreateJobObject(IntPtr a,IntPtr n);
[DllImport("kernel32",SetLastError=true)] static extern bool SetInformationJobObject(IntPtr j,int c,ref JL l,int n);
[DllImport("kernel32",SetLastError=true)] static extern bool AssignProcessToJobObject(IntPtr j,IntPtr p);
static int Main(){
 string line=Environment.CommandLine.TrimStart(); int k=line[0]=='"'?line.IndexOf('"',1)+1:line.IndexOf(' '); line=line.Substring(k).TrimStart();
 if(CreateDesktop("CarrionTests",IntPtr.Zero,IntPtr.Zero,0,0x10000000,IntPtr.Zero)==IntPtr.Zero){Console.Error.WriteLine("hide: no desktop "+Marshal.GetLastWin32Error());return 99;}
 SI s=new SI();s.cb=Marshal.SizeOf(s);s.desk="WinSta0\\CarrionTests";s.flags=0x100;s.i=GetStdHandle(-10);s.o=GetStdHandle(-11);s.e=GetStdHandle(-12);
 foreach(IntPtr h in new IntPtr[]{s.i,s.o,s.e}) SetHandleInformation(h,1,1);
 IntPtr j=CreateJobObject(IntPtr.Zero,IntPtr.Zero); JL l=new JL();l.flags=0x2000; if(!SetInformationJobObject(j,9,ref l,Marshal.SizeOf(l))){Console.Error.WriteLine("hide: job "+Marshal.GetLastWin32Error());return 98;}
 PI p; if(!CreateProcess(null,new System.Text.StringBuilder(line),IntPtr.Zero,IntPtr.Zero,true,0x08000004,IntPtr.Zero,null,ref s,out p)){Console.Error.WriteLine("hide: start "+Marshal.GetLastWin32Error());return 97;}
 // HIDE_KEEP=1: what it starts may outlive it (a launcher that restarts itself)
 if(Environment.GetEnvironmentVariable("HIDE_KEEP")!="1"&&!AssignProcessToJobObject(j,p.p)){Console.Error.WriteLine("hide: join "+Marshal.GetLastWin32Error());TerminateProcess(p.p,96);return 96;}
 ResumeThread(p.t); WaitForSingleObject(p.p,0xFFFFFFFF); int c; GetExitCodeProcess(p.p,out c); return c;}}
