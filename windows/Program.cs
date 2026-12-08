using System;
using System.Drawing;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows.Forms;
using Microsoft.Web.WebView2.WinForms;

namespace LivingAquarium;

static class Win32
{
    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr FindWindow(string? lpClassName, string? lpWindowName);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr FindWindowEx(IntPtr parentHandle, IntPtr childAfter, string? className, string? windowTitle);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr SendMessageTimeout(
        IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam,
        uint fuFlags, uint uTimeout, out IntPtr lpdwResult);

    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr SetParent(IntPtr hWndChild, IntPtr hWndNewParent);

    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, string? pvParam, uint fWinIni);

    public static void RefreshDesktopWallpaper()
    {
        // Forces Explorer to cleanly repaint the user's original wallpaper on exit
        SystemParametersInfo(0x0014, 0, null, 0x02);
    }

    public static IntPtr GetWorkerW()
    {
        IntPtr progman = FindWindow("Progman", null);
        SendMessageTimeout(progman, 0x052C, IntPtr.Zero, IntPtr.Zero, 0x0, 1000, out _);

        IntPtr workerw = IntPtr.Zero;
        EnumWindows((topHandle, _) =>
        {
            IntPtr shell = FindWindowEx(topHandle, IntPtr.Zero, "SHELLDLL_DefView", null);
            if (shell != IntPtr.Zero)
            {
                workerw = FindWindowEx(IntPtr.Zero, topHandle, "WorkerW", null);
            }
            return true;
        }, IntPtr.Zero);

        return workerw != IntPtr.Zero ? workerw : progman;
    }
}

class WallpaperForm : Form
{
    private readonly WebView2 _webView;
    private readonly NotifyIcon _tray;
    private bool _paused;

    public WallpaperForm()
    {
        FormBorderStyle = FormBorderStyle.None;
        ShowInTaskbar = false;
        BackColor = Color.FromArgb(4, 21, 36);
        StartPosition = FormStartPosition.Manual;
        Bounds = SystemInformation.VirtualScreen;

        _webView = new WebView2 { Dock = DockStyle.Fill };
        Controls.Add(_webView);

        var menu = new ContextMenuStrip();
        var pauseItem = new ToolStripMenuItem("Pause Aquarium");
        pauseItem.Click += (_, _) =>
        {
            _paused = !_paused;
            pauseItem.Text = _paused ? "Resume Aquarium" : "Pause Aquarium";
            Visible = !_paused;
            if (_paused) Win32.RefreshDesktopWallpaper();
        };
        var reloadItem = new ToolStripMenuItem("Reload");
        reloadItem.Click += (_, _) => _webView.Reload();
        var quitItem = new ToolStripMenuItem("Quit Living Aquarium");
        quitItem.Click += (_, _) =>
        {
            _tray.Visible = false;
            Hide();
            Win32.RefreshDesktopWallpaper();
            Application.Exit();
        };

        menu.Items.Add(pauseItem);
        menu.Items.Add(reloadItem);
        menu.Items.Add(new ToolStripSeparator());
        menu.Items.Add(quitItem);

        _tray = new NotifyIcon
        {
            Text = "Living Aquarium Wallpaper",
            Icon = SystemIcons.Application,
            ContextMenuStrip = menu,
            Visible = true
        };

        Load += async (_, _) =>
        {
            IntPtr workerW = Win32.GetWorkerW();
            if (workerW != IntPtr.Zero)
            {
                Win32.SetParent(Handle, workerW);
            }
            Location = new Point(0, 0);
            Size = SystemInformation.VirtualScreen.Size;

            await _webView.EnsureCoreWebView2Async();
            string htmlPath = Path.Combine(AppContext.BaseDirectory, "Aquarium_Wallpaper.html");
            if (File.Exists(htmlPath))
            {
                _webView.CoreWebView2.Navigate(new Uri(htmlPath).AbsoluteUri);
            }
        };

        FormClosed += (_, _) => Win32.RefreshDesktopWallpaper();
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) _tray.Dispose();
        base.Dispose(disposing);
    }
}

internal static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new WallpaperForm());
    }
}
