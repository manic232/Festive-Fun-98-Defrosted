// Festive Fun '98 Defrosted Setup - installer and uninstaller in one .exe.
// Built by installer/build_installer.ps1 with the C# compiler that comes with
// Windows (.NET Framework 4, C# 5). The files to install are embedded as
// resources named "file:<relative path>"; the welcome text is "welcome.txt".
//
//   Setup.exe              show the welcome screen and install
//   Setup.exe /uninstall   remove it (used by Windows' Installed apps list)
//
// Everything is per-user (no administrator rights needed):
//   files     %LOCALAPPDATA%\Programs\Festive Fun 98
//   uninstall HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\FestiveFun98
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Festive Fun '98 Defrosted v" + BuildInfo.Version + " Setup")]
[assembly: AssemblyDescription("Festive Fun '98 Defrosted v" + BuildInfo.Version + " Setup - unofficial update for Windows 10 and 11")]
[assembly: AssemblyProduct("Festive Fun '98 Defrosted")]
[assembly: AssemblyCopyright("Festive Fun '98 (c) 1998 Zoo Software Solutions")]
[assembly: AssemblyVersion(BuildInfo.FileVersion)]
[assembly: AssemblyFileVersion(BuildInfo.FileVersion)]

static class Setup
{
    public const string Version = BuildInfo.Version;  // from the VERSION file, by build_installer.ps1
    public const string ScrName = "Festive Fun 98.scr";
    public const string UninstallerName = "Uninstall Festive Fun 98.exe";
#if TESTBUILD
    public const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\FestiveFun98Test";
#else
    public const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\FestiveFun98";
#endif
    public const string SettingsKey = @"Software\Zoo Software Solutions";

    public static string InstallDir
    {
        get
        {
#if TESTBUILD
            return Path.Combine(Path.GetTempPath(), "FF98SetupTest");
#else
            return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                                @"Programs\Festive Fun 98");
#endif
        }
    }

    public static string ScrPath { get { return Path.Combine(InstallDir, ScrName); } }

    [STAThread]
    static int Main(string[] args)
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        if (args.Length > 0 && args[0].Equals("/uninstall", StringComparison.OrdinalIgnoreCase))
            return Uninstall();
        Application.Run(new SetupForm());
        return 0;
    }

    public static Stream Resource(string name)
    {
        return Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
    }

    // ---- install ------------------------------------------------------------

    public static void Install(bool makeScreensaver)
    {
        string dir = InstallDir;
        Directory.CreateDirectory(dir);
        Assembly asm = Assembly.GetExecutingAssembly();
        long total = 0;
        foreach (string name in asm.GetManifestResourceNames())
        {
            if (!name.StartsWith("file:")) continue;
            string dest = Path.Combine(dir, name.Substring(5));
            Directory.CreateDirectory(Path.GetDirectoryName(dest));
            using (Stream src = asm.GetManifestResourceStream(name))
            using (FileStream f = File.Create(dest))
            {
                src.CopyTo(f);
                total += f.Length;
            }
        }

        // A copy of this program removes it again (Settings > Apps).
        string uninstaller = Path.Combine(dir, UninstallerName);
        string self = Assembly.GetExecutingAssembly().Location;
        if (!string.Equals(Path.GetFullPath(self), Path.GetFullPath(uninstaller), StringComparison.OrdinalIgnoreCase))
            File.Copy(self, uninstaller, true);
        total += new FileInfo(uninstaller).Length;

        using (RegistryKey k = Registry.CurrentUser.CreateSubKey(UninstallKey))
        {
            k.SetValue("DisplayName", "Festive Fun '98 Defrosted");
            k.SetValue("DisplayVersion", Version);
            k.SetValue("Publisher", "Unofficial update (original by Zoo Software Solutions)");
            k.SetValue("Comments", "Christmas screensaver from 1998, updated for Windows 10 and 11");
            k.SetValue("DisplayIcon", ScrPath + ",0");
            k.SetValue("InstallLocation", dir);
            k.SetValue("UninstallString", "\"" + uninstaller + "\" /uninstall");
            k.SetValue("NoModify", 1, RegistryValueKind.DWord);
            k.SetValue("NoRepair", 1, RegistryValueKind.DWord);
            k.SetValue("EstimatedSize", (int)(total / 1024), RegistryValueKind.DWord);
        }

        // Windows' own right-click > Install for screensavers: selects it and
        // opens Screen Saver Settings. The path must not be quoted, or the
        // quotes are saved as part of the file name.
#if !TESTBUILD
        if (makeScreensaver)
            Process.Start("rundll32.exe", "desk.cpl,InstallScreenSaver " + ScrPath);
#endif
    }

    // ---- uninstall ----------------------------------------------------------

    static int Uninstall()
    {
        const string title = "Festive Fun '98 Defrosted";
        if (MessageBox.Show("Remove Festive Fun '98 Defrosted from this PC?", title,
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
            return 1;

        // If it is the current screensaver, set the screensaver back to (None).
        using (RegistryKey desk = Registry.CurrentUser.OpenSubKey(@"Control Panel\Desktop", true))
        {
            if (desk != null)
            {
                string cur = desk.GetValue("SCRNSAVE.EXE") as string;
                if (cur != null && SamePath(cur, ScrPath))
                    desk.DeleteValue("SCRNSAVE.EXE", false);
            }
        }

        string dir = InstallDir;
        if (Directory.Exists(dir))
        {
            string self = Path.GetFullPath(Assembly.GetExecutingAssembly().Location);
            try
            {
                foreach (string f in Directory.GetFiles(dir, "*", SearchOption.AllDirectories))
                    if (!string.Equals(Path.GetFullPath(f), self, StringComparison.OrdinalIgnoreCase))
                        File.Delete(f);
            }
            catch (Exception e)
            {
                MessageBox.Show("Some files could not be removed. Close Screen Saver Settings and any " +
                    "running screensaver, then try again.\n\n" + e.Message, title,
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return 2;
            }
        }
        Registry.CurrentUser.DeleteSubKeyTree(UninstallKey, false);

        if (MessageBox.Show("Also remove your Festive Fun '98 settings (display mode, music playlist and " +
                "so on)?\n\nChoose No to keep them in case you install it again.", title,
                MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes)
            Registry.CurrentUser.DeleteSubKeyTree(SettingsKey, false);

        // This program may be running from the folder being removed, so the
        // folder itself is deleted by a hidden command once we have exited.
        if (Directory.Exists(dir))
        {
            ProcessStartInfo psi = new ProcessStartInfo("cmd.exe",
                "/c ping -n 3 127.0.0.1 >nul & rmdir /s /q \"" + dir + "\"");
            psi.CreateNoWindow = true;
            psi.UseShellExecute = false;
            psi.WorkingDirectory = Path.GetTempPath();
            Process.Start(psi);
        }

        MessageBox.Show("Festive Fun '98 Defrosted has been removed.", title, MessageBoxButtons.OK, MessageBoxIcon.Information);
        return 0;
    }

    [DllImport("kernel32.dll", CharSet = CharSet.Auto)]
    static extern int GetLongPathName(string shortPath, StringBuilder longPath, int size);

    static string LongPath(string p)
    {
        p = p.Trim().Trim('"').Trim();
        StringBuilder sb = new StringBuilder(1024);
        return GetLongPathName(p, sb, sb.Capacity) > 0 ? sb.ToString() : p;
    }

    static bool SamePath(string a, string b)
    {
        return string.Equals(LongPath(a), LongPath(b), StringComparison.OrdinalIgnoreCase);
    }
}

// =============================================================================
// The setup window: welcome page, then a finished page.
// =============================================================================
class SetupForm : Form
{
    static readonly Color Holly = Color.FromArgb(0, 100, 40);
    static readonly Color Berry = Color.FromArgb(200, 16, 32);

    RichTextBox text;
    Label lblWhere;
    Button btnInstall, btnCancel;

    public SetupForm()
    {
        Text = "Festive Fun '98 Defrosted v" + Setup.Version + " Setup";
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = true;
        StartPosition = FormStartPosition.CenterScreen;
        AutoScaleDimensions = new SizeF(96F, 96F);
        AutoScaleMode = AutoScaleMode.Dpi;
        Font = new Font("Segoe UI", 9F);
        ClientSize = new Size(620, 780);
        BackColor = Color.White;
        try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }

        // Header: the original Festive Fun '98 logo (green is its see-through colour).
        Panel header = new Panel();
        header.Dock = DockStyle.Top;
        header.Height = 100;
        header.BackColor = Color.White;
        Bitmap logo = new Bitmap(Setup.Resource("logo.bmp"));
        logo.MakeTransparent(logo.GetPixel(0, logo.Height - 1));
        PictureBox pic = new PictureBox();
        pic.Image = ScaleNearest(logo, 2);
        pic.SizeMode = PictureBoxSizeMode.Zoom;
        pic.SetBounds(20, 13, 440, 74);
        header.Controls.Add(pic);
        Label frost = new Label();
        frost.Text = "Defrosted";
        frost.TextAlign = ContentAlignment.MiddleRight;
        frost.ForeColor = Color.FromArgb(30, 120, 190);   // icy blue
        frost.Font = new Font("Segoe UI", 16F, FontStyle.Bold | FontStyle.Italic);
        frost.SetBounds(442, 12, 160, 36);
        header.Controls.Add(frost);
        Label ver = new Label();
        ver.Text = "Version " + Setup.Version + "\nWindows 10 & 11";
        ver.TextAlign = ContentAlignment.TopRight;
        ver.UseMnemonic = false;
        ver.ForeColor = Holly;
        ver.Font = new Font("Segoe UI", 9F, FontStyle.Bold);
        ver.SetBounds(462, 50, 140, 40);
        header.Controls.Add(ver);

        // Red and green candy stripe under the header.
        Panel stripe = new Panel();
        stripe.Dock = DockStyle.Top;
        stripe.Height = 8;
        stripe.Paint += PaintStripe;
        stripe.Resize += delegate { stripe.Invalidate(); };

        text = new RichTextBox();
        text.ReadOnly = true;
        text.BorderStyle = BorderStyle.None;
        text.BackColor = Color.White;
        text.ScrollBars = RichTextBoxScrollBars.Vertical;
        text.TabStop = false;
        text.SetBounds(24, 120, 572, 570);
        text.LinkClicked += delegate(object s, LinkClickedEventArgs e) { Process.Start(e.LinkText); };
        Load += delegate { FillWelcome(); };

        lblWhere = new Label();
        lblWhere.Text = "Installs for you only (no administrator rights needed) in " + Setup.InstallDir +
            ", and makes it your screensaver.";
        lblWhere.ForeColor = Color.DimGray;
        lblWhere.AutoEllipsis = true;
        lblWhere.SetBounds(24, 702, 572, 34);

        Panel bottom = new Panel();
        bottom.Dock = DockStyle.Bottom;
        bottom.Height = 48;
        bottom.BackColor = Color.FromArgb(240, 240, 240);
        btnInstall = new Button();
        btnInstall.Text = "&Install";
        btnInstall.SetBounds(420, 12, 88, 26);
        btnInstall.Click += OnInstall;
        btnCancel = new Button();
        btnCancel.Text = "Cancel";
        btnCancel.SetBounds(516, 12, 88, 26);
        btnCancel.Click += delegate { Close(); };
        bottom.Controls.Add(btnInstall);
        bottom.Controls.Add(btnCancel);

        Controls.Add(text);
        Controls.Add(lblWhere);
        Controls.Add(bottom);
        Controls.Add(stripe);
        Controls.Add(header);
        AcceptButton = btnInstall;
        CancelButton = btnCancel;
    }

    static Bitmap ScaleNearest(Bitmap src, int k)
    {
        Bitmap b = new Bitmap(src.Width * k, src.Height * k);
        using (Graphics g = Graphics.FromImage(b))
        {
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.DrawImage(src, 0, 0, b.Width, b.Height);
        }
        return b;
    }

    void PaintStripe(object sender, PaintEventArgs e)
    {
        Control c = (Control)sender;
        e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
        e.Graphics.Clear(Color.White);
        int h = c.Height, w = 14;
        for (int x = -h, i = 0; x < c.Width + h; x += w, i++)
        {
            using (SolidBrush br = new SolidBrush(i % 2 == 0 ? Berry : Holly))
                e.Graphics.FillPolygon(br, new Point[] {
                    new Point(x, h), new Point(x + h, 0), new Point(x + h + w, 0), new Point(x + w, h) });
        }
    }

    // welcome.txt: "# Heading", "- bullet", other lines are paragraphs.
    void FillWelcome()
    {
        string all;
        using (StreamReader r = new StreamReader(Setup.Resource("welcome.txt"), Encoding.UTF8))
            all = r.ReadToEnd();
        Font body = new Font("Segoe UI", 9.75F);
        Font head = new Font("Segoe UI", 11.5F, FontStyle.Bold);
        bool first = true;
        foreach (string raw in all.Replace("\r", "").Split('\n'))
        {
            string line = raw.TrimEnd();
            if (line.Length == 0) continue;
            if (line.StartsWith("# "))
            {
                if (!first) Add("\n", body, Color.Black, false);
                Add(line.Substring(2) + "\n", head, Holly, false);
            }
            else if (line.StartsWith("- "))
                Add(line.Substring(2) + "\n", body, Color.Black, true);
            else
                Add(line + "\n", body, Color.Black, false);
            first = false;
        }
        text.Select(0, 0);
    }

    void Add(string s, Font f, Color c, bool bullet)
    {
        text.SelectionStart = text.TextLength;
        text.SelectionLength = 0;
        text.SelectionFont = f;
        text.SelectionColor = c;
        text.SelectionBullet = bullet;
        text.SelectionIndent = bullet ? 8 : 0;
        text.SelectionHangingIndent = bullet ? 12 : 0;
        text.SelectedText = s;
    }

    void OnInstall(object sender, EventArgs e)
    {
        btnInstall.Enabled = false;
        btnCancel.Enabled = false;
        Cursor = Cursors.WaitCursor;
        try
        {
            Setup.Install(true);
        }
        catch (Exception ex)
        {
            Cursor = Cursors.Default;
            MessageBox.Show(this, "Festive Fun '98 Defrosted could not be installed.\n\nIf Screen Saver Settings is open, " +
                "or the screensaver is running, close it and try again.\n\n" + ex.Message, Text,
                MessageBoxButtons.OK, MessageBoxIcon.Warning);
            btnInstall.Enabled = true;
            btnCancel.Enabled = true;
            return;
        }
        Cursor = Cursors.Default;
        ShowFinished();
    }

    void ShowFinished()
    {
        Font body = new Font("Segoe UI", 9.75F);
        Font head = new Font("Segoe UI", 11.5F, FontStyle.Bold);
        text.Clear();
        Add("Festive Fun '98 Defrosted is installed. Merry Christmas!\n", head, Holly, false);
        Add("\n", body, Color.Black, false);
        Add("It is now your screensaver, and Screen Saver Settings has opened. Set how long Windows " +
                "waits before starting it there, and use Preview to see it straight away.\n\n", body, Color.Black, false);
        Add("The Settings button in Screen Saver Settings opens Festive Fun '98's own options: display " +
            "mode, how often the scene changes, speed, snow, your MIDI music playlist, and the new " +
            "Splash Screens options.\n\n", body, Color.Black, false);
        Add("To remove it, go to Settings > Apps > Installed apps and uninstall Festive Fun '98 Defrosted.\n",
            body, Color.Black, false);
        text.Select(0, 0);
        lblWhere.Text = "Installed in " + Setup.InstallDir;
        btnInstall.Visible = false;
        btnCancel.Text = "Close";
        btnCancel.Enabled = true;
        AcceptButton = btnCancel;
        btnCancel.Focus();
    }
}
