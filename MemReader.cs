using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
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

    public static string[] FastScanPorts(string[] ips, int[] ports, int timeoutMs) {
        ConcurrentBag<string> openEndpoints = new ConcurrentBag<string>();
        List<Tuple<string, int>> pairs = new List<Tuple<string, int>>();
        foreach (string ip in ips) {
            foreach (int port in ports) {
                pairs.Add(Tuple.Create(ip, port));
            }
        }

        Parallel.ForEach(pairs, new ParallelOptions { MaxDegreeOfParallelism = 64 }, pair => {
            TcpClient tcp = new TcpClient();
            try {
                var task = tcp.BeginConnect(pair.Item1, pair.Item2, null, null);
                if (task.AsyncWaitHandle.WaitOne(timeoutMs, false) && tcp.Connected) {
                    tcp.EndConnect(task);
                    openEndpoints.Add(pair.Item1 + ":" + pair.Item2);
                }
            } catch { }
            finally {
                try { tcp.Close(); } catch { }
            }
        });
        return openEndpoints.ToArray();
    }
}
