using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Net.Security;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Security.Authentication;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

public class MemReader {
    [DllImport("kernel32.dll")]
    public static extern IntPtr OpenProcess(int dwDesiredAccess, bool bInheritHandle, int dwProcessId);

    [DllImport("kernel32.dll")]
    public static extern bool ReadProcessMemory(IntPtr hProcess, IntPtr lpBaseAddress, byte[] lpBuffer, int dwSize, out int lpNumberOfBytesRead);

    [DllImport("kernel32.dll")]
    public static extern int VirtualQueryEx(IntPtr hProcess, IntPtr lpAddress, out MEMORY_BASIC_INFORMATION lpBuffer, uint dwLength);

    [DllImport("kernel32.dll")]
    public static extern bool CloseHandle(IntPtr hObject);

    [DllImport("kernel32.dll")]
    public static extern IntPtr GetConsoleWindow();

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool DestroyIcon(IntPtr hIcon);

    public delegate bool EnumWindowProc(IntPtr hWnd, IntPtr parameter);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumChildWindows(IntPtr hWndParent, EnumWindowProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);

    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll", CharSet = CharSet.Auto)]
    public static extern int GetClassName(IntPtr hWnd, StringBuilder lpClassName, int nMaxCount);

    [DllImport("user32.dll")]
    public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

    [StructLayout(LayoutKind.Sequential)]
    public struct MEMORY_BASIC_INFORMATION {
        public IntPtr BaseAddress;
        public IntPtr AllocationBase;
        public uint AllocationProtect;
        public IntPtr RegionSize;
        public uint State;
        public uint Protect;
        public uint Type;
    }

    public static void SetConsoleVisibility(bool visible) {
        IntPtr hWnd = GetConsoleWindow();
        if (hWnd != IntPtr.Zero) {
            ShowWindow(hWnd, visible ? 5 : 0);
        }
    }

    public static Icon CreateStatusIcon(Color badgeColor) {
        using (Bitmap bmp = new Bitmap(32, 32))
        using (Graphics g = Graphics.FromImage(bmp)) {
            g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
            g.Clear(Color.Transparent);
            g.DrawIcon(SystemIcons.Shield, new Rectangle(0, 0, 30, 30));
            using (SolidBrush brush = new SolidBrush(badgeColor))
            using (Pen border = new Pen(Color.White, 2)) {
                g.FillEllipse(brush, 16, 16, 14, 14);
                g.DrawEllipse(border, 16, 16, 14, 14);
            }
            IntPtr hIcon = bmp.GetHicon();
            Icon tempIcon = Icon.FromHandle(hIcon);
            Icon cloned = (Icon)tempIcon.Clone();
            DestroyIcon(hIcon);
            return cloned;
        }
    }

    public static bool ClickRefreshButton(int pid) {
        bool clicked = false;
        EnumWindows((topHwnd, lParam) => {
            uint winPid;
            GetWindowThreadProcessId(topHwnd, out winPid);
            if (winPid == (uint)pid) {
                EnumChildWindows(topHwnd, (childHwnd, childParam) => {
                    StringBuilder cls = new StringBuilder(64);
                    GetClassName(childHwnd, cls, cls.Capacity);
                    if (cls.ToString().Equals("Button", StringComparison.OrdinalIgnoreCase)) {
                        StringBuilder txt = new StringBuilder(128);
                        GetWindowText(childHwnd, txt, txt.Capacity);
                        string label = txt.ToString();
                        if (label.IndexOf("Refresh", StringComparison.OrdinalIgnoreCase) >= 0 ||
                            label.IndexOf("Обновить", StringComparison.OrdinalIgnoreCase) >= 0) {
                            SendMessage(childHwnd, 0x00F5, IntPtr.Zero, IntPtr.Zero);
                            clicked = true;
                            return false;
                        }
                    }
                    return true;
                }, IntPtr.Zero);
            }
            return !clicked;
        }, IntPtr.Zero);
        return clicked;
    }

    public static string[] ExtractServerEntries(int pid, string[] countries) {
        IntPtr hProc = OpenProcess(0x0410, false, pid);
        if (hProc == IntPtr.Zero) return new string[0];

        HashSet<string> entries = new HashSet<string>();
        Regex rx = new Regex(@"(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)", RegexOptions.Compiled);

        long addr = 0;
        MEMORY_BASIC_INFORMATION mbi;
        while (VirtualQueryEx(hProc, (IntPtr)addr, out mbi, (uint)Marshal.SizeOf(typeof(MEMORY_BASIC_INFORMATION))) != 0) {
            if (mbi.State == 0x1000 && (mbi.Protect == 0x04 || mbi.Protect == 0x02)) {
                int size = (int)Math.Min((long)mbi.RegionSize, 10 * 1024 * 1024);
                byte[] buf = new byte[size];
                int read = 0;
                if (ReadProcessMemory(hProc, mbi.BaseAddress, buf, size, out read) && read > 0) {
                    string[] texts = new string[] {
                        Encoding.ASCII.GetString(buf, 0, read),
                        Encoding.Unicode.GetString(buf, 0, read)
                    };

                    foreach (string txt in texts) {
                        foreach (Match m in rx.Matches(txt)) {
                            int start = Math.Max(0, m.Index - 150);
                            int len = Math.Min(txt.Length - start, 300);
                            string ctx = txt.Substring(start, len);

                            if (ctx.Contains("Russian Federation")) continue;

                            string foundCountry = "Other";
                            foreach (string c in countries) {
                                if (ctx.Contains(c)) {
                                    foundCountry = c;
                                    break;
                                }
                            }
                            entries.Add(m.Value + "|" + foundCountry);
                        }
                    }
                }
            }
            long nextAddr = (long)mbi.BaseAddress + (long)mbi.RegionSize;
            if (nextAddr <= addr) break;
            addr = nextAddr;
        }
        CloseHandle(hProc);
        string[] res = new string[entries.Count];
        entries.CopyTo(res);
        return res;
    }

    public static string[] FastScanPorts(string[] ips, int[] ports, int timeoutMs, bool checkTls) {
        ConcurrentBag<Tuple<long, string>> openEndpoints = new ConcurrentBag<Tuple<long, string>>();
        SemaphoreSlim semaphore = new SemaphoreSlim(250);
        List<Task> tasks = new List<Task>();

        foreach (string ip in ips) {
            foreach (int port in ports) {
                string targetIp = ip;
                int targetPort = port;
                tasks.Add(Task.Run(async () => {
                    await semaphore.WaitAsync();
                    TcpClient tcp = new TcpClient();
                    Stopwatch sw = Stopwatch.StartNew();
                    try {
                        var connectTask = tcp.ConnectAsync(targetIp, targetPort);
                        var delayTask = Task.Delay(timeoutMs);
                        var completed = await Task.WhenAny(connectTask, delayTask);
                        if (completed == connectTask && tcp.Connected) {
                            await connectTask;
                            if (checkTls) {
                                using (SslStream ssl = new SslStream(tcp.GetStream(), false, (sender, cert, chain, errors) => true)) {
                                    var authTask = ssl.AuthenticateAsClientAsync(targetIp, null, SslProtocols.Tls12 | SslProtocols.Tls, false);
                                    var tlsDelay = Task.Delay(timeoutMs + 250);
                                    var tlsDone = await Task.WhenAny(authTask, tlsDelay);
                                    if (tlsDone != authTask) return;
                                    await authTask;
                                }
                            }
                            sw.Stop();
                            openEndpoints.Add(Tuple.Create(sw.ElapsedMilliseconds, targetIp + ":" + targetPort));
                        }
                    } catch { }
                    finally {
                        try { tcp.Close(); } catch { }
                        semaphore.Release();
                    }
                }));
            }
        }

        Task.WaitAll(tasks.ToArray());

        var sorted = new List<Tuple<long, string>>(openEndpoints);
        sorted.Sort((a, b) => a.Item1.CompareTo(b.Item1));

        string[] result = new string[sorted.Count];
        for (int i = 0; i < sorted.Count; i++) {
            result[i] = sorted[i].Item2 + "|" + sorted[i].Item1;
        }
        return result;
    }
}
