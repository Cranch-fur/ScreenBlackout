@echo off
setlocal
set "SELF=%~f0"
set "BATDIR=%~dp0"

:: --- SETTINGS ---
:: Force a language instead of following Windows, e.g. en, es, fr, de, ru,
:: ja, ko, zh-CN, zh-TW. Leave empty to use the Windows display language.
:: You can also pass it when launching:  ScreenBlackout.bat --lang ja
:: (works on the exe / a shortcut to it too). A launch argument wins.
set "FORCE_LANG="
:: ----------------

:: Windows XP has no LOCALAPPDATA variable, so fall back to APPDATA
set "BASEDIR=%LOCALAPPDATA%"
if not defined BASEDIR set "BASEDIR=%APPDATA%"
set "APPDIR=%BASEDIR%\ScreenBlackout"
set "EXE=%APPDIR%\ScreenBlackout.exe"
set "SRC=%APPDIR%\ScreenBlackout.cs"
if not exist "%APPDIR%\" mkdir "%APPDIR%"

:: Extract the C# source stored at the end of this file
set "LINE="
for /f "delims=:" %%N in ('findstr /n /b /c:"//#CSHARP#" "%~f0"') do set "LINE=%%N"
if not defined LINE (
    echo Source marker not found inside this file.
    pause
    exit /b 1
)
more +%LINE% "%~f0" > "%SRC%.new"

:: Rebuild only if the exe is missing or the source has changed
if exist "%EXE%" if exist "%SRC%" fc /b "%SRC%.new" "%SRC%" >nul 2>&1 && goto :run

echo Building Screen Blackout, this only happens once...
set "CSC="
:: Newest compiler first. .NET 4 ships with Windows 8 and later, .NET 3.5 with
:: Windows 7 and .NET 2.0 with Vista. Windows XP needs .NET 2.0 or newer installed.
for %%V in (v4.0.30319 v3.5 v2.0.50727) do (
    if not defined CSC if exist "%WINDIR%\Microsoft.NET\Framework64\%%V\csc.exe" set "CSC=%WINDIR%\Microsoft.NET\Framework64\%%V\csc.exe"
    if not defined CSC if exist "%WINDIR%\Microsoft.NET\Framework\%%V\csc.exe" set "CSC=%WINDIR%\Microsoft.NET\Framework\%%V\csc.exe"
)
if not defined CSC (
    echo Could not find a .NET Framework C# compiler, csc.exe.
    echo On Windows XP, install .NET Framework 2.0 or newer, then run this again.
    pause
    exit /b 1
)
move /y "%SRC%.new" "%SRC%" >nul

:: Decode the icon stored as text at the bottom of this file
set "ICO=%APPDIR%\ScreenBlackout.ico"
set "ICONARGS="
certutil -f -decode "%~f0" "%ICO%" >nul 2>&1
if exist "%ICO%" set "ICONARGS=/win32icon:"%ICO%" /resource:"%ICO%",app.ico"

"%CSC%" /nologo /target:winexe /optimize+ /out:"%EXE%" /r:System.Windows.Forms.dll /r:System.Drawing.dll %ICONARGS% "%SRC%" > "%APPDIR%\build.log" 2>&1
if errorlevel 1 (
    del "%SRC%" >nul 2>&1
    type "%APPDIR%\build.log"
    pause
    exit /b 1
)

:run
if exist "%SRC%.new" del "%SRC%.new" >nul 2>&1
set "LANGARG="
if defined FORCE_LANG set "LANGARG=--lang %FORCE_LANG%"
start "" "%EXE%" %* %LANGARG%
call :shortcut
exit /b

:: Adds a "Screen Blackout" shortcut to the Start menu that runs this .bat
:: (minimized), so it can be pinned to the taskbar or Start. It is created once
:: and recreated only if it goes missing or this .bat is moved.
:shortcut
set "PROGS=%APPDATA%\Microsoft\Windows\Start Menu\Programs"
if not exist "%PROGS%\" set "PROGS=%USERPROFILE%\Start Menu\Programs"
if not exist "%PROGS%\" exit /b
set "LNK=%PROGS%\Screen Blackout.lnk"
set "LNKARGS=/c ""%SELF%"""
set "OLDBAT="
if exist "%APPDIR%\shortcut.txt" set /p OLDBAT=<"%APPDIR%\shortcut.txt"
if exist "%LNK%" if /i "%OLDBAT%"=="%SELF%" exit /b
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:LNK);$s.TargetPath=$env:ComSpec;$s.Arguments=$env:LNKARGS;$s.WorkingDirectory=$env:BATDIR;$s.WindowStyle=7;$s.IconLocation=$env:EXE+',0';$s.Description='Screen Blackout';$s.Save()" >nul 2>&1
if errorlevel 1 call :shortcut_vbs
if exist "%LNK%" >"%APPDIR%\shortcut.txt" echo %SELF%
exit /b

:: Fallback for Windows without PowerShell (e.g. XP)
:shortcut_vbs
set "VBS=%TEMP%\ScreenBlackoutShortcut.vbs"
>"%VBS%"  echo Set sh = CreateObject("WScript.Shell")
>>"%VBS%" echo Set env = sh.Environment("Process")
>>"%VBS%" echo Set s = sh.CreateShortcut(env("LNK"))
>>"%VBS%" echo s.TargetPath = env("ComSpec")
>>"%VBS%" echo s.Arguments = env("LNKARGS")
>>"%VBS%" echo s.WorkingDirectory = env("BATDIR")
>>"%VBS%" echo s.WindowStyle = 7
>>"%VBS%" echo s.IconLocation = env("EXE") ^& ",0"
>>"%VBS%" echo s.Description = "Screen Blackout"
>>"%VBS%" echo s.Save
cscript //nologo "%VBS%" >nul 2>&1
del "%VBS%" >nul 2>&1
exit /b

:: ===================== Icon (base64, decoded by certutil) =====================
-----BEGIN CERTIFICATE-----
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
cuLI1mc1AAAAAElFTkSuQmCC
-----END CERTIFICATE-----

:: ===================== C# program below =====================
//#CSHARP#
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

static class ScreenBlackout
{
    const int CHOICE_SELECTED = -3;
    const int CHOICE_CANCEL   = -2;
    const int CHOICE_ALL      = -1;

    // Phases: 1 = choosing monitors, 2 = blackout active, 0 = switching / finished
    static volatile int phase = 0;

    static readonly bool[] keyDown       = new bool[256]; // keys currently held (seen by the hook)
    static readonly bool[] ignoreUntilUp = new bool[256]; // keys held when the blackout started
    static readonly List<IntPtr> blackHandles = new List<IntPtr>(); // List, not HashSet: works on .NET 2.0
    static bool allBlack;
    static DateTime blackSince;
    static DateTime lastModeSwitch;
    const int GRACE_MS = 400; // keys pressed right after the blackout appears don't close it

    static Screen[] screens;
    static bool[] selected;
    static DateTime[] lastToggle;
    static ApplicationContext ctx;
    static Control invoker;
    static Icon darkIcon, lightIcon;
    static Strings text;
    static string tipFormat; // hint text with {0} = monitor count, {1} = mode line

    static readonly List<Form>          idForms    = new List<Form>();          // every window shown while choosing
    static readonly List<Form>          boxes      = new List<Form>();          // number box per screen
    static readonly List<Label>         numLabels  = new List<Label>();
    static readonly List<Label>         tipLabels  = new List<Label>();
    static readonly List<CheckSquare>   checks     = new List<CheckSquare>();   // checkbox per screen
    static readonly List<OverlayButton> buttons    = new List<OverlayButton>(); // every button under the boxes
    static readonly List<OverlayButton> selButtons = new List<OverlayButton>(); // "Black out ticked" per screen
    static readonly List<Form>          blackForms = new List<Form>();

    // ---------- Dark (black) / bright (white) mode ----------
    static bool lightMode;

    class Theme
    {
        public Color Fill, Box, BoxTicked, Num, Tip, CheckBorder, CheckHover,
                     Btn, BtnHover, BtnText, Sel, SelHover, DisabledBack, DisabledText;
    }

    static readonly Theme DarkTheme  = MakeDarkTheme();
    static readonly Theme LightTheme = MakeLightTheme();
    static readonly Color Accent = Color.FromArgb(0, 120, 215);

    static Theme MakeDarkTheme()
    {
        Theme t = new Theme();
        t.Fill = Color.Black;
        t.Box = Color.FromArgb(20, 20, 20);    t.BoxTicked = Color.FromArgb(22, 45, 78);
        t.Num = Color.White;                    t.Tip = Color.Gray;
        t.CheckBorder = Color.FromArgb(190, 190, 190); t.CheckHover = Color.FromArgb(50, 255, 255, 255);
        t.Btn = Color.FromArgb(20, 20, 20);    t.BtnHover = Color.FromArgb(55, 55, 55); t.BtnText = Color.White;
        t.Sel = Color.FromArgb(0, 90, 170);    t.SelHover = Color.FromArgb(0, 120, 215);
        t.DisabledBack = Color.FromArgb(28, 28, 28); t.DisabledText = Color.FromArgb(95, 95, 95);
        return t;
    }

    static Theme MakeLightTheme()
    {
        Theme t = new Theme();
        t.Fill = Color.White;
        t.Box = Color.FromArgb(242, 242, 242); t.BoxTicked = Color.FromArgb(204, 226, 250);
        t.Num = Color.FromArgb(20, 20, 20);    t.Tip = Color.FromArgb(105, 105, 105);
        t.CheckBorder = Color.FromArgb(100, 100, 100); t.CheckHover = Color.FromArgb(35, 0, 0, 0);
        t.Btn = Color.FromArgb(242, 242, 242); t.BtnHover = Color.FromArgb(218, 218, 218); t.BtnText = Color.FromArgb(20, 20, 20);
        t.Sel = Color.FromArgb(0, 103, 192);   t.SelHover = Color.FromArgb(0, 120, 215);
        t.DisabledBack = Color.FromArgb(232, 232, 232); t.DisabledText = Color.FromArgb(165, 165, 165);
        return t;
    }

    static Theme T { get { return lightMode ? LightTheme : DarkTheme; } }
    static Icon CurrentIcon { get { return lightMode ? lightIcon : darkIcon; } }

    static string SettingsPath
    {
        get { return Path.Combine(Path.GetDirectoryName(Application.ExecutablePath), "settings.txt"); }
    }

    static void LoadMode()
    {
        try { lightMode = File.Exists(SettingsPath) && File.ReadAllText(SettingsPath).Trim() == "mode=light"; }
        catch { lightMode = false; }
    }

    static void SaveMode()
    {
        try { File.WriteAllText(SettingsPath, lightMode ? "mode=light" : "mode=dark"); }
        catch { }
    }

    // Space switches between black and white; the choice is remembered for next time
    static void SwitchMode()
    {
        lightMode = !lightMode;
        SaveMode();
        ApplyTheme();
    }

    static void RequestModeSwitch()
    {
        // The hook and the hotkey can both report the same press: only switch once
        if ((DateTime.UtcNow - lastModeSwitch).TotalMilliseconds < 150) return;
        lastModeSwitch = DateTime.UtcNow;
        Later(SwitchMode);
    }

    static string TipText()
    {
        return string.Format(tipFormat, screens.Length, lightMode ? text.ModeToBlack : text.ModeToWhite);
    }

    static void ApplyTheme()
    {
        Theme t = T;
        for (int i = 0; i < boxes.Count; i++)
        {
            boxes[i].BackColor     = selected[i] ? t.BoxTicked : t.Box;
            numLabels[i].ForeColor = t.Num;
            tipLabels[i].ForeColor = t.Tip;
            tipLabels[i].Text      = TipText();
            checks[i].Invalidate();
        }
        foreach (OverlayButton b in buttons) b.Refresh();
        foreach (Form f in blackForms) f.BackColor = t.Fill;

        Icon ic = CurrentIcon;
        if (ic != null)
        {
            foreach (Form f in idForms)    f.Icon = ic;
            foreach (Form f in blackForms) f.Icon = ic;
        }
    }

    // ---------- Win32 ----------
    const int WH_KEYBOARD_LL = 13;
    const int WM_KEYDOWN = 0x0100, WM_KEYUP = 0x0101, WM_SYSKEYDOWN = 0x0104, WM_SYSKEYUP = 0x0105;
    const int WM_HOTKEY = 0x0312;
    const int VK_RETURN = 0x0D, VK_CONTROL = 0x11, VK_ESCAPE = 0x1B, VK_SPACE = 0x20;
    const int LLKHF_INJECTED = 0x10;
    const uint MOD_CONTROL  = 0x0002;
    const uint MOD_NOREPEAT = 0x4000;

    delegate IntPtr LowLevelKeyboardProc(int nCode, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll", SetLastError = true)]
    static extern IntPtr SetWindowsHookEx(int idHook, LowLevelKeyboardProc lpfn, IntPtr hMod, uint dwThreadId);
    [DllImport("user32.dll")]
    static extern bool UnhookWindowsHookEx(IntPtr hhk);
    [DllImport("user32.dll")]
    static extern IntPtr CallNextHookEx(IntPtr hhk, int nCode, IntPtr wParam, IntPtr lParam);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr GetModuleHandle(string lpModuleName);
    [DllImport("user32.dll")]
    static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")]
    static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    static extern short GetAsyncKeyState(int vKey);
    [DllImport("user32.dll")]
    static extern bool RegisterHotKey(IntPtr hWnd, int id, uint fsModifiers, uint vk);
    [DllImport("user32.dll")]
    static extern bool UnregisterHotKey(IntPtr hWnd, int id);
    [DllImport("user32.dll")]
    static extern IntPtr CreateCursor(IntPtr hInst, int xHotSpot, int yHotSpot, int nWidth, int nHeight,
                                      byte[] pvANDPlane, byte[] pvXORPlane);

    static readonly LowLevelKeyboardProc hookProc = HookCallback; // kept alive for the hook
    static IntPtr hook = IntPtr.Zero;

    // ---------- Global hotkeys while choosing ----------
    // These still work when the app in front runs as administrator (e.g. many games),
    // where Windows hides key presses from the keyboard hook.
    static HotkeyWindow hotkeys;
    static readonly List<int> hotkeyIds = new List<int>();

    class HotkeyWindow : NativeWindow
    {
        public HotkeyWindow() { CreateHandle(new CreateParams()); }
        protected override void WndProc(ref Message m)
        {
            if (m.Msg == WM_HOTKEY && phase == 1)
            {
                long lp = (long)m.LParam;
                int mods = (int)(lp & 0xFFFF);
                int vk   = (int)((lp >> 16) & 0xFFFF);
                SelectByKey(vk, (mods & (int)MOD_CONTROL) != 0);
            }
            base.WndProc(ref m);
        }
    }

    static void RegisterChoiceHotkeys()
    {
        RegisterKey(VK_ESCAPE, 0);
        RegisterKey(VK_RETURN, 0);
        RegisterKey(VK_SPACE, 0);
        for (int vk = 0x30; vk <= 0x39; vk++) { RegisterKey(vk, 0); RegisterKey(vk, MOD_CONTROL); }
        for (int vk = 0x60; vk <= 0x69; vk++) { RegisterKey(vk, 0); RegisterKey(vk, MOD_CONTROL); }
    }

    static void RegisterKey(int vk, uint mods)
    {
        int id = (mods != 0 ? 0x1000 : 0) + vk;
        // MOD_NOREPEAT only exists on Windows 7+; older Windows rejects it, so retry without
        if (RegisterHotKey(hotkeys.Handle, id, mods | MOD_NOREPEAT, (uint)vk) ||
            RegisterHotKey(hotkeys.Handle, id, mods, (uint)vk))
            hotkeyIds.Add(id);
    }

    static void UnregisterChoiceHotkeys()
    {
        foreach (int id in hotkeyIds) UnregisterHotKey(hotkeys.Handle, id);
        hotkeyIds.Clear();
    }

    // ---------- Start ----------
    [STAThread]
    static void Main(string[] args)
    {
        bool firstInstance;
        using (Mutex mutex = new Mutex(true, "ScreenBlackout.SingleInstance", out firstInstance))
        {
            if (!firstInstance) return;

            CultureInfo culture = ParseLanguage(args);
            text = Strings.For(culture ?? CultureInfo.CurrentUICulture);
            LoadMode();

            screens = Screen.AllScreens;
            selected = new bool[screens.Length];
            lastToggle = new DateTime[screens.Length];
            darkIcon  = LoadDarkIcon();
            lightIcon = LoadLightIcon();
            if (lightIcon == null) lightIcon = darkIcon;
            ctx = new ApplicationContext();
            invoker = new Control();
            IntPtr forceHandle = invoker.Handle; // create the handle so BeginInvoke works
            hotkeys = new HotkeyWindow();

            hook = SetWindowsHookEx(WH_KEYBOARD_LL, hookProc, GetModuleHandle(null), 0);

            if (screens.Length == 1)
            {
                // Only one screen: nothing to choose, black it out right away
                ShowBlack(new List<Screen>(screens));
                phase = 2;
            }
            else
            {
                ShowIds();
            }

            Application.Run(ctx);

            UnregisterChoiceHotkeys();
            if (hook != IntPtr.Zero) UnhookWindowsHookEx(hook);
            hotkeys.DestroyHandle();
        }
    }

    // Accepts: --lang ja | --lang=ja | -lang ja | /lang:ja | /lang ja   (any Windows culture name, e.g. zh-TW)
    static CultureInfo ParseLanguage(string[] args)
    {
        string[] prefixes = { "--lang=", "--lang:", "-lang=", "-lang:", "/lang=", "/lang:" };
        for (int i = 0; i < args.Length; i++)
        {
            string a = args[i];
            string lower = a.ToLowerInvariant();
            string val = null;
            foreach (string p in prefixes)
                if (lower.StartsWith(p)) { val = a.Substring(p.Length); break; }
            if (val == null && (lower == "--lang" || lower == "-lang" || lower == "/lang") && i + 1 < args.Length)
                val = args[++i];
            if (!string.IsNullOrEmpty(val))
            {
                try { return new CultureInfo(val.Trim().Trim('"')); }
                catch { }
            }
        }
        return null;
    }

    // ---------- Keyboard ----------
    static IntPtr HookCallback(int nCode, IntPtr wParam, IntPtr lParam)
    {
        if (nCode >= 0)
        {
            int msg   = wParam.ToInt32();
            int vk    = Marshal.ReadInt32(lParam);
            int flags = Marshal.ReadInt32(lParam, 8);
            bool down = (msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN);
            bool up   = (msg == WM_KEYUP   || msg == WM_SYSKEYUP);
            if ((down || up) && OnKey(vk, down, (flags & LLKHF_INJECTED) != 0))
                return (IntPtr)1; // swallow the key so it doesn't reach other apps
        }
        return CallNextHookEx(hook, nCode, wParam, lParam);
    }

    // Returns true if the key was handled (and should be swallowed)
    static bool OnKey(int vk, bool down, bool injected)
    {
        vk &= 0xFF;
        bool repeat = down && keyDown[vk];   // auto-repeat from a key being held
        keyDown[vk] = down;

        // Keys that were already held when the blackout started never close it
        if (ignoreUntilUp[vk])
        {
            if (!down) ignoreUntilUp[vk] = false;
            return false;
        }
        if (!down) return false;

        if (phase == 1)
        {
            if (repeat) return IsChoiceKey(vk);
            bool ctrl = (GetAsyncKeyState(VK_CONTROL) & 0x8000) != 0;
            return SelectByKey(vk, ctrl);
        }

        if (phase == 2)
        {
            // When only some monitors are black, keys typed into another app
            // (e.g. a game on another screen) belong to that app: leave them alone.
            if (!allBlack && !BlackHasFocus()) return false;

            // With a single screen there was no chooser, so Space switches black / white here
            if (vk == VK_SPACE && screens.Length == 1)
            {
                if (!repeat && !injected) RequestModeSwitch();
                return true;
            }

            if (repeat || injected) return true;
            if ((DateTime.UtcNow - blackSince).TotalMilliseconds < GRACE_MS) return true;

            phase = 0;
            Later(Finish);
            return true;
        }
        return false;
    }

    static bool IsChoiceKey(int vk)
    {
        return vk == VK_ESCAPE || vk == VK_RETURN || vk == VK_SPACE || Digit(vk) >= 0;
    }

    // Handles keys while choosing. Returns true if the key was used.
    //   1-9 = black out that monitor     0 = all       Esc = cancel
    //   Ctrl+1-9 = tick/untick monitor   Enter = black out ticked monitors
    //   Space = switch between black and white
    static bool SelectByKey(int vk, bool ctrl)
    {
        if (phase != 1) return false;
        int choice;
        if (vk == VK_ESCAPE)
        {
            choice = CHOICE_CANCEL;
        }
        else if (vk == VK_SPACE)
        {
            RequestModeSwitch();
            return true;
        }
        else if (vk == VK_RETURN)
        {
            if (!AnySelected()) return true;
            choice = CHOICE_SELECTED;
        }
        else
        {
            int d = Digit(vk);
            if (d < 0) return false;
            if (ctrl)
            {
                if (d >= 1 && d <= screens.Length)
                {
                    int t = d - 1;
                    // The hook and the hotkey can both report the same press: only toggle once
                    if ((DateTime.UtcNow - lastToggle[t]).TotalMilliseconds > 150)
                    {
                        lastToggle[t] = DateTime.UtcNow;
                        Later(delegate { Toggle(t); });
                    }
                }
                return true;
            }
            if (d == 0) choice = CHOICE_ALL;
            else if (d <= screens.Length) choice = d - 1;
            else return true; // digit without a monitor: ignore, but don't type it elsewhere
        }
        phase = 0;
        ignoreUntilUp[vk] = true; // holding the key down must not end the blackout
        Later(delegate { Choose(choice); });
        return true;
    }

    static int Digit(int vk)
    {
        if (vk >= 0x30 && vk <= 0x39) return vk - 0x30; // top-row 0-9
        if (vk >= 0x60 && vk <= 0x69) return vk - 0x60; // numpad 0-9
        return -1;
    }

    static bool BlackHasFocus()
    {
        return blackHandles.Contains(GetForegroundWindow());
    }

    static bool AnySelected()
    {
        foreach (bool b in selected) if (b) return true;
        return false;
    }

    static void Later(MethodInvoker action)
    {
        invoker.BeginInvoke(action);
    }

    // ---------- Flow ----------
    static void Pick(int choice)
    {
        if (phase != 1) return;
        phase = 0;
        Later(delegate { Choose(choice); });
    }

    static void Toggle(int i)
    {
        if (phase != 1 || i < 0 || i >= screens.Length) return;
        selected[i] = !selected[i];
        checks[i].Checked  = selected[i];
        boxes[i].BackColor = selected[i] ? T.BoxTicked : T.Box;

        bool any = AnySelected();
        foreach (OverlayButton b in selButtons) b.Enabled = any;
    }

    static void Choose(int choice)
    {
        UnregisterChoiceHotkeys();
        foreach (Form f in idForms.ToArray()) f.Close();
        idForms.Clear();
        boxes.Clear();
        numLabels.Clear();
        tipLabels.Clear();
        checks.Clear();
        buttons.Clear();
        selButtons.Clear();

        if (choice == CHOICE_CANCEL) { Finish(); return; }

        List<Screen> targets = new List<Screen>();
        if (choice == CHOICE_ALL) targets.AddRange(screens);
        else if (choice == CHOICE_SELECTED)
        {
            for (int i = 0; i < screens.Length; i++) if (selected[i]) targets.Add(screens[i]);
        }
        else targets.Add(screens[choice]);

        if (targets.Count == 0) { Finish(); return; }

        ShowBlack(targets);
        phase = 2;
    }

    static void Finish()
    {
        phase = 0;
        foreach (Form f in blackForms.ToArray()) f.Close();
        blackForms.Clear();
        blackHandles.Clear();
        ctx.ExitThread();
    }

    // ---------- Windows ----------
    static Form NewOverlay()
    {
        Form f = new Form();
        f.FormBorderStyle = FormBorderStyle.None;
        f.StartPosition   = FormStartPosition.Manual;
        f.TopMost         = true;
        f.ShowInTaskbar   = false;
        f.KeyPreview      = true;
        if (CurrentIcon != null) f.Icon = CurrentIcon;
        // Fallback keyboard path (used only if the global hook could not be installed)
        f.KeyDown += delegate(object s, KeyEventArgs e) { if (hook == IntPtr.Zero && OnKey((int)e.KeyCode, true,  false)) e.Handled = true; };
        f.KeyUp   += delegate(object s, KeyEventArgs e) { if (hook == IntPtr.Zero && OnKey((int)e.KeyCode, false, false)) e.Handled = true; };
        return f;
    }

    static void BringToFront(Form f)
    {
        f.Activate();
        SetForegroundWindow(f.Handle);
    }

    // Right-click anywhere on a monitor's box ticks / unticks it
    static void RightClickToggles(Control c, int index)
    {
        c.MouseClick       += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Right) Toggle(index); };
        // A fast second click arrives as a double-click: count it as another toggle
        c.MouseDoubleClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Right) Toggle(index); };
    }

    // A clickable box with text, used for the buttons under each number box
    class OverlayButton
    {
        public readonly Form Win;
        readonly Label lbl;
        readonly bool primary; // primary = blue "Black out ticked" button
        bool enabled = true;
        bool hovering;

        public OverlayButton(string title, string label, Font font, bool primary, MethodInvoker onClick)
        {
            this.primary = primary;
            Size ts = TextRenderer.MeasureText(label, font);

            Win = NewOverlay();
            Win.Text = title;
            Win.Size = new Size(ts.Width + 48, ts.Height + 28);

            lbl = new Label();
            lbl.Text        = label;
            lbl.Dock        = DockStyle.Fill;
            lbl.TextAlign   = ContentAlignment.MiddleCenter;
            lbl.Font        = font;
            lbl.RightToLeft = text.Rtl ? RightToLeft.Yes : RightToLeft.No;
            lbl.MouseClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Left && enabled) onClick(); };
            lbl.MouseEnter += delegate { hovering = true;  Refresh(); };
            lbl.MouseLeave += delegate { hovering = false; Refresh(); };
            Win.Controls.Add(lbl);

            // Closing it any other way (e.g. Alt+F4) cancels
            Win.FormClosed += delegate { if (phase == 1) Pick(CHOICE_CANCEL); };
            Refresh();
        }

        // Disabled = dimmed and not clickable (e.g. "Black out ticked" with nothing ticked)
        public bool Enabled
        {
            get { return enabled; }
            set { enabled = value; Refresh(); }
        }

        // Re-applies colors for the current state and mode
        public void Refresh()
        {
            Theme t = T;
            if (!enabled)
            {
                Win.BackColor = t.DisabledBack;
                lbl.ForeColor = t.DisabledText;
                lbl.Cursor    = Cursors.Default;
                return;
            }
            if (primary)
            {
                Win.BackColor = hovering ? t.SelHover : t.Sel;
                lbl.ForeColor = Color.White;
            }
            else
            {
                Win.BackColor = hovering ? t.BtnHover : t.Btn;
                lbl.ForeColor = t.BtnText;
            }
            lbl.Cursor = Cursors.Hand;
        }
    }

    // ---------- Phase 1: ID number + checkbox on every screen ----------
    static void ShowIds()
    {
        bool rtl = text.Rtl;

        tipFormat = text.Hint + "\n" + text.SelectHint + "\n{1}";

        Font numFont = PickFont(new string[] { "Segoe UI", "Tahoma", "Arial" }, 140, FontStyle.Bold);
        Font tipFont = PickFont(text.Fonts, 14);
        Font btnFont = PickFont(text.Fonts, 20);

        // Size the box for the longer of the two mode lines, so it never changes size
        Size s1 = TextRenderer.MeasureText(string.Format(tipFormat, screens.Length, text.ModeToWhite), tipFont);
        Size s2 = TextRenderer.MeasureText(string.Format(tipFormat, screens.Length, text.ModeToBlack), tipFont);
        int boxW = Math.Max(360, Math.Max(s1.Width, s2.Width) + 40);
        int tipH = Math.Max(s1.Height, s2.Height) + 16;
        int boxH = 280 + tipH;

        string allLabel = text.All + "   (0)";
        string selLabel = text.Selected + "   (" + text.EnterKey + ")";
        const int gap = 10;

        for (int i = 0; i < screens.Length; i++)
        {
            int index = i;
            Rectangle b = screens[i].Bounds;

            Form f = NewOverlay();
            f.Text     = "MonitorID";
            f.Size     = new Size(boxW, boxH);
            f.Location = new Point(b.X + (b.Width - boxW) / 2, b.Y + (b.Height - boxH) / 2);

            Label num = new Label();
            num.Text      = (i + 1).ToString();
            num.Dock      = DockStyle.Fill;
            num.TextAlign = ContentAlignment.MiddleCenter;
            num.Font      = numFont;
            num.Cursor    = Cursors.Hand;
            num.MouseClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Left) Pick(index); };

            Label tip = new Label();
            tip.Dock        = DockStyle.Bottom;
            tip.Height      = tipH;
            tip.TextAlign   = ContentAlignment.MiddleCenter;
            tip.Font        = tipFont;
            tip.RightToLeft = rtl ? RightToLeft.Yes : RightToLeft.No;

            CheckSquare chk = new CheckSquare();
            chk.Size     = new Size(44, 44);
            chk.Location = rtl ? new Point(12, 12) : new Point(boxW - 56, 12);
            chk.MouseClick += delegate(object s, MouseEventArgs e)
            {
                if (e.Button == MouseButtons.Left || e.Button == MouseButtons.Right) Toggle(index);
            };

            RightClickToggles(f, index);
            RightClickToggles(num, index);
            RightClickToggles(tip, index);

            f.Controls.Add(num);
            f.Controls.Add(tip);
            f.Controls.Add(chk);
            chk.BringToFront();

            f.FormClosed += delegate { if (phase == 1) Pick(CHOICE_CANCEL); };

            idForms.Add(f);
            boxes.Add(f);
            numLabels.Add(num);
            tipLabels.Add(tip);
            checks.Add(chk);

            // Buttons directly under the number box:  [ All monitors (0) ]  [ Black out ticked (Enter) ]
            OverlayButton all = new OverlayButton("AllMonitors", allLabel, btnFont, false,
                                                  delegate { Pick(CHOICE_ALL); });
            OverlayButton sel = new OverlayButton("BlackOutTicked", selLabel, btnFont, true,
                                                  delegate { if (AnySelected()) Pick(CHOICE_SELECTED); });
            sel.Enabled = false; // dimmed until a monitor is ticked

            int h    = Math.Max(all.Win.Height, sel.Win.Height);
            int wAll = all.Win.Width;
            int wSel = sel.Win.Width;
            int total = wAll + gap + wSel;
            if (total < boxW)
            {
                // Stretch the row to the width of the box above it
                int extra = boxW - total;
                wAll += extra / 2;
                wSel += extra - extra / 2;
                total = boxW;
            }
            all.Win.Size = new Size(wAll, h);
            sel.Win.Size = new Size(wSel, h);

            int x0 = f.Left + (boxW - total) / 2;
            int y  = f.Bottom + gap;
            if (!rtl)
            {
                all.Win.Location = new Point(x0, y);
                sel.Win.Location = new Point(x0 + wAll + gap, y);
            }
            else
            {
                sel.Win.Location = new Point(x0, y);
                all.Win.Location = new Point(x0 + wSel + gap, y);
            }

            idForms.Add(all.Win);
            idForms.Add(sel.Win);
            buttons.Add(all);
            buttons.Add(sel);
            selButtons.Add(sel);
        }

        ApplyTheme();
        foreach (Form f in idForms) f.Show();
        BringToFront(boxes[0]);
        phase = 1;
        RegisterChoiceHotkeys();
    }

    // ---------- Phase 2: black (or white) out the chosen screen(s) ----------
    static void ShowBlack(List<Screen> targets)
    {
        foreach (Screen s in targets)
        {
            Form f = NewOverlay();
            f.Text      = "Screen Blackout";
            f.BackColor = T.Fill;
            f.Location  = s.Bounds.Location;
            f.Size      = s.Bounds.Size;
            // When every screen is covered (or there is only one), the mouse pointer is hidden.
            // It belongs to these windows only, so it comes back as soon as they close.
            f.Cursor    = (targets.Count == screens.Length) ? BlankCursor() : Cursors.Default;
            // One taskbar button for the whole blackout (on the first screen)
            f.ShowInTaskbar = (blackForms.Count == 0);
            // Never let it be minimized (e.g. by Win+D); keep the screen covered
            f.Resize += delegate(object sender, EventArgs e)
            {
                Form me = (Form)sender;
                if (me.WindowState == FormWindowState.Minimized) me.WindowState = FormWindowState.Normal;
            };
            f.Click      += delegate { if (phase == 2) { phase = 0; Later(Finish); } };
            f.FormClosed += delegate { if (phase == 2) { phase = 0; Later(Finish); } };
            blackForms.Add(f);
        }

        foreach (Form f in blackForms) { f.Show(); blackHandles.Add(f.Handle); }

        allBlack   = (targets.Count == screens.Length);
        blackSince = DateTime.UtcNow;
        // Remember which keys are being held right now (e.g. movement keys in a game)
        for (int vk = 1; vk < 256; vk++)
        {
            bool held = (GetAsyncKeyState(vk) & 0x8000) != 0;
            ignoreUntilUp[vk] = held || (ignoreUntilUp[vk] && keyDown[vk]);
        }

        BringToFront(blackForms[0]);
    }

    // ---------- Checkbox drawn to match the boxes ----------
    class CheckSquare : Control
    {
        bool isChecked, hover;

        public CheckSquare()
        {
            SetStyle(ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer |
                     ControlStyles.UserPaint | ControlStyles.ResizeRedraw |
                     ControlStyles.SupportsTransparentBackColor, true);
            SetStyle(ControlStyles.StandardDoubleClick, false); // every click toggles
            BackColor = Color.Transparent;
            Cursor = Cursors.Hand;
        }

        public bool Checked
        {
            get { return isChecked; }
            set { isChecked = value; Invalidate(); }
        }

        protected override void OnMouseEnter(EventArgs e) { hover = true;  Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hover = false; Invalidate(); base.OnMouseLeave(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Theme t = T;
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(5, 5, Width - 11, Height - 11);

            using (GraphicsPath p = Rounded(r, 7))
            {
                if (isChecked)
                    using (Brush br = new SolidBrush(Accent)) g.FillPath(br, p);
                else if (hover)
                    using (Brush br = new SolidBrush(t.CheckHover)) g.FillPath(br, p);

                using (Pen pen = new Pen(isChecked ? Accent : t.CheckBorder, 2.5f))
                    g.DrawPath(pen, p);
            }

            if (isChecked)
            {
                using (Pen pen = new Pen(Color.White, 3.5f))
                {
                    pen.StartCap = LineCap.Round;
                    pen.EndCap   = LineCap.Round;
                    pen.LineJoin = LineJoin.Round;
                    float x = r.X, y = r.Y, w = r.Width, h = r.Height;
                    g.DrawLines(pen, new PointF[] {
                        new PointF(x + w * 0.24f, y + h * 0.52f),
                        new PointF(x + w * 0.43f, y + h * 0.71f),
                        new PointF(x + w * 0.77f, y + h * 0.31f) });
                }
            }
        }

        static GraphicsPath Rounded(Rectangle r, int radius)
        {
            int d = radius * 2;
            GraphicsPath p = new GraphicsPath();
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }
    }

    // ---------- Helpers ----------
    // A fully transparent mouse pointer
    static Cursor blankCursor;
    static Cursor BlankCursor()
    {
        if (blankCursor != null) return blankCursor;
        try
        {
            const int size = 32;
            byte[] andMask = new byte[size * size / 8];
            byte[] xorMask = new byte[size * size / 8];
            for (int i = 0; i < andMask.Length; i++) andMask[i] = 0xFF; // AND 1 + XOR 0 = transparent
            IntPtr h = CreateCursor(GetModuleHandle(null), 0, 0, size, size, andMask, xorMask);
            if (h != IntPtr.Zero) blankCursor = new Cursor(h);
        }
        catch { }
        return blankCursor != null ? blankCursor : Cursors.Default;
    }

    // Dark icon: embedded in the exe at build time (decoded from the .bat file)
    static Icon LoadDarkIcon()
    {
        try
        {
            Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.ico");
            if (s != null) return new Icon(s);
        }
        catch { }
        return null;
    }

    // Light icon: stored in this source as text
    static Icon LoadLightIcon()
    {
        try { return new Icon(new MemoryStream(Convert.FromBase64String(LightIconData))); }
        catch { return null; }
    }

    static Font PickFont(string[] names, float px)
    {
        return PickFont(names, px, FontStyle.Regular);
    }

    // First installed font from the list; falls back to Segoe UI, then Tahoma (Windows XP)
    static Font PickFont(string[] names, float px, FontStyle style)
    {
        List<string> all = new List<string>(names);
        all.Add("Segoe UI");
        all.Add("Tahoma");
        foreach (string n in all)
        {
            Font f = new Font(n, px, style, GraphicsUnit.Pixel);
            if (string.Equals(f.Name, n, StringComparison.OrdinalIgnoreCase)) return f;
            f.Dispose();
        }
        return new Font(FontFamily.GenericSansSerif, px, style, GraphicsUnit.Pixel);
    }

    const string LightIconData =
        "AAABAAgAEBAAAAAAIABCAgAAhgAAABQUAAAAACAA4AIAAMgCAAAYGAAAAAAgANYDAACoBQAAICAAAAAAIACzBAAAfgkAACgoAAAA" +
        "ACAATwYAADEOAAAwMAAAAAAgAKgHAACAFAAAQEAAAAAAIABRCgAAKBwAAAAAAAAAACAAnCQAAHkmAACJUE5HDQoaCgAAAA1JSERS" +
        "AAAAEAAAABAIBgAAAB/z/2EAAAIJSURBVHhepVO/ixpREP7m7dvdixcVzHGFac6DIHIQrrCyMRZJYW9AyB+QlCGF9VVp0yVtKouA" +
        "VlamSZnqumAhQVCEM2YJuLq+7I8Jb10T5XLkIAOPYWfn+3befN8SACIiFkKAmXGbIKK4N4oiQQlA5+xtwDuxBrDWwONms/mhXC4/" +
        "9DyPiUhcJ2KATIAD/Ypt28ZoNHI6nc4zpFKperfb5X+G/2OvZTAYcKVSeSOJyPd9P9q5ShKbUvRzBQQuwqvPEEfnoIMjCPMwVOu1" +
        "sCxrJZhZX0OPrfOfw0SImKC+k3/5mtTHpxR+eUfwrggICCQ0VsgbF0cbLpJ3INInENkHoMP7IJkCoGEbxW4miBcnAJmCefYcRv4R" +
        "KH0CMuzkmzsEf9d/ozCZdzc5cwoyM9o18fPWMnoCMk0zTGba+iLGJLuJd0lWdtdloZQS2nwyDMPAdV3D8zysVqu4uOO0GC2EELoW" +
        "M0URLMsydO9yuYwVOKjVahelUqmslIqklCtmVkqp48ViUdWgdDr9ybbtmRDC8H0/Y9u2mEwm3/r9/qvdkePIZDJPCoXCWRAEpwBe" +
        "JBt7K6X86jiOMx6P319TrlqtSmY28vn8vVarxfP5nIfD4d6ZzWbcbrc5l8s91vo3Gg0r/hG3bNpQRCTr9fpFsVg8V0r9lpmIAsuy" +
        "MJ1OnV6v99J13fmelv8TvwCYwwkFIBYl4AAAAABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAAAUAAAAFAgGAAAAjYkdDQAAAqdJ" +
        "REFUeF61VM9LG0EU/mZms3HTjZBY6klpQKnQQz1UwXO8FAqlBwXvRfBf8Cbiv+BBCrbYg2AvpdBC8dSLp3oLVEpp1kKwRWnExGTN" +
        "zrzyZjdrFaIi9INJdn69973vvTcCMeTMzIxIvm+Nra0tfevLvWBZFYvFyVKptJLNZqUx5hqmlNhKjxkhhAqC4HWtVnvFq/m5ubnK" +
        "4uLi0JV0hQTIQMiMPUY6BK8REVzXxerqKo8pB4A7Pj5+Z3R0VGezWXbfg2EHQAZo/Ij9+g9S/81mk8rlsrO+vl6Q7KzT6egwDJUx" +
        "RgG4NMjO6fRQRd/eKBOFyrTrSu9/UKaxb/fCdlu1Wi0IISI2yB+MHhHzOgFCQfjDONtdRvh5HuYkgPAGQUZDSAkpY1P292oQQARz" +
        "+AV0UoX5+Qn6cJdZQO9/BKLTC2ZYw2sQM1RDTxAF76FKz6EgLVt1bxIi4wP0J7VxA4ZJINEpRN9duBPLcO4/s+Ga+p5lyhF0cQOG" +
        "CZwc1OAUiA0XH0L6w8kG63vOyxqkGF1hrwBBODkb7jniZBpjmCaxQeG6rnJdl0uHpJQX0k1EPO9S4K7gLKXlykQcx6FcLucQUYYN" +
        "nu3s7DTL5XJRKWUPJKXU9fzvmkzKw4LP8vA8D9vb29RutwN7q7+/f2JkZGTF8zyZMNJKqRbroLUeIyLbFkKIPaXUVy5aZqO17hNC" +
        "GEa1Wl07ODh426uauWEfA4gGBgbmfd9/wQYbjcbLo6OjNcBq/x3A70uCp+1h38Pp6WlZq9V0pVJ5t7Cw8LTT4f6NI0/+OQLk83ls" +
        "bm7+2tjYGKvX6yezs7N2m9/DVGyeFAoFs7S0ZGzKE3BLCiFkMlLdOOrj42N2xHftfSvLZcpx46IA4BFnL9E0RSwfCa11AICfnu6d" +
        "/4O/Oy82sVnrjHIAAAAASUVORK5CYIKJUE5HDQoaCgAAAA1JSERSAAAAGAAAABgIBgAAAOB3PfgAAAOdSURBVHhezVVNSCRHGH1f" +
        "VfeM85eO40TWmRGHRQPZZC/rwYMJA5ucRMTLHHJIDpJD4t5y8OotgZBTDrlEvAb0kMMuiGASBA9CBgLDaMBAyEZ0yI+w7c/0jN1d" +
        "Fb4aR8f/3ewlD4qq6qp6r+p7VV8TziBLpVJH9+WwuLgYMgOd0AgAiqjdfTlorU8JThnj8fhwvV53APDof1UyzF1dXarZbK6yEGmt" +
        "qb+//9Ph4eEvR0dH4fs+nv8k5/fChJZloVKpYH19/dt8Pj9FjuN0FwqF3+fm5l4ZGBgIDg4OhBAcsZtAgFaAjAAqAHQIkDACtm1D" +
        "CKGnp6flysrKe5bruhSLxZpSStRqNZnJZK4PD3vExFqBRBTB0yeQrz0Ape5Chx6gNXMgk8noZDKpGo2GZfE+OUxBEKCnpwfZbPaW" +
        "3fvQG1+D3pwG/AyQHwJqa0D6PhDLw/PqCMMQSikOgz6NBcddKWWO2a65fb4oADbw+kfwf11AvfwZGj9+jEBJ6FjeOKJCdc5Dc4JO" +
        "tA2+bDQvFwj/eAIdNBBUvwLqNYTPfoHMPYSqrUGm7wHSPrmILdzmZgda1ojMA8g7b0M4Q9DHLijSDfHqGy3Dr8ClE9wMBYpnET59" +
        "DGvoQ4g770B03wP8Q1D6LSCaBsK/AXEm9oICxjeI9H1QqgD652fTp2Q/lPcXkOiDuWkdeEEBBhlyvpKUyLW+xHohUm3WawTMsz5R" +
        "v2zwFSAyxBdpL641JyAixa/X8zwcHh6eE7sZ7aRGp2uYI5FIGE6On5XNZqnRaMRt2w4TiYTa3d2lq1KFUkp2JEEthDDpuBMchXg8" +
        "DsdxtOd5djQata3x8fH9paWl7+bn5z8YGxuTvINrBE7TMBHxJi75xwKRSATlchkbGxvVwcHBsnGkWCxaW1tbnxBRmvucOriORCI+" +
        "t4lIW5Y1JaW8y9/DMPwtCIL59tjx8TG/LhY2MQuCIOzt7f2mWq3++dx5v6+v7/toNPqQCZrN5g+1Wu3dWwxqaZ5MomKxyDHGzs6O" +
        "zOVy4d7e3hcTExNTjuOEvu9LpVRMa23mEFEopfQ49UgpxfLy8lqlUnm/UCg0eDyZTOrV1VX26OzX1sbs7KxJHyMjIz9tb2/ro6Mj" +
        "7bqu3t/fN3W7zf12mZycZKLukyt6LiqXjNrc3DQTXNf9fGZm5lEqlVJBEAg24sKNYV+U67qiWq0+BvBMa5Od+Xr+PyAWFhYkx/2m" +
        "wnNKpZLx5ir8C3RPukjLfRRFAAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAEeklEQVR4Xs1X" +
        "TUxcVRT+7n0/QxkKDmPJ0BmJMylMNFJNiQt3mFiIJMaN7AxdaN0QV0hMZDUbgolujYnGpDYuBFcYcGFNqaY10ZBKjIshHQimzDSA" +
        "xQ6DdGbevdec2/dGfuYHhpL4JS/z8t7LOd895zs/A/zPYAwODhoATvpi5c5d9uEJQvvb4zQSibyYyWSaTtApAoGAGB4evpVIJBzy" +
        "TwSMyclJjI6OfhIOh9+JRqMQQoDpV48PSikYhoGNjQ0sLi7eam1tfX1+fv6+9hIOh9/s7u6+Oj4+7oRCIS6lPKZntT+4JQghxMTE" +
        "hDU9Pf356urqZZPe5HK5rt7eXhmLxdTS0hIntkeKgCLCCmDGf5csAEo8IsK4jgBd4XBYDQwMyJmZmXPkWxNgjBWklDyfz0v6KB6P" +
        "H42A4QPjBlTxH8h7NyEf3IEZvwRmNUJJAeU81PaWl5eRz+cpCpx8lgjsjpdpmvD7/UdLwV/zkBu3weNvA6dPQxYM8MZGyORn4E9e" +
        "AII92p7P59O/bnR1+vl+TxSBQ0NJKCUgrQAK6Z8gs0sort2GcAr6vpC+qd8pSYJHWds6BXWDcX0M1hxDw8tXkP/+DTh3r+mAmpkb" +
        "aLg4VdN0/QRIeIxDZH6EWP0BvCUOce9nMP9ZTUBkbkDcvQZ5/3fA1worfolCcIBQ/QTcHsYaQzrPvKULsJqAwgNdELCawQPP6OpQ" +
        "pqupMq2lfgJuoyLHdIm1X2Bf+ADFPz7VpWg9exky9yeMyMVdpz7IoH4CWlVU5xwifR2F3z5Ew6vfwgi/AlXcBmt+Gg+/ew32C+/D" +
        "ONur01UO5Z8eFmSUMfAzPWjo+waM25Brv8JZvKLvG/qm9DtVZc4dLwKeDuwWl7ICa30O5qkzOvfMaq5Yfh6OScDz66qbotFyDqDr" +
        "UeHXjOUBAkeaAR4qTU73uSe9crY9AiWqjuNge3u7PiIV4A03mgOWZXkdUfvUBJRSNudc+nw+RSyTyeRjJeC1YSISDAZpL6ChZ5cI" +
        "NDU1Lc7NzfG+vj4ZCoVkrX2ASCql9lcQnahm0guFgpydnbWEEHeIQF0bkTfbd4NIVdNP1Y3IQ7md0DRNOqnWkWEYXAghA4HA836/" +
        "/yMpJZ1Ycs6NfD5/dX19/UvDMAzaejybjuOU7gnldsKSlg8TQkJXV9d5y7IWKFdKKWmaplksFt9LJpMfVxJiGWh/+5sz/S/A1NQU" +
        "enp6eCwWkwsLCy8xxhLBYJB2RS/vT0gpz7u7AwmX7KxwzlcoWpxzkc1m+c7OzleRSOSLXC7HyBaRINsUNe+w1VZfciY7Ojquj4yM" +
        "9Pb39+vy5Ly03+0RHJFwxak3n1QqhbGxsVw2m31qZWXlbzeNB0RasxMqpU61t7eDqmNra4sTAa3efYrzNin6tW1b17xpmtbm5mbV" +
        "eVMzAtFo9K22traJzs5O5jhOiUAlUAnbti3T6TRPpVJfDw0NvZtIJCjkZXf9agR2g6YNnaTywr8X3nebtUR5GAJaC0eZEfSt28xq" +
        "VtZhCHgNqx7U7Iz/ArbZ7aAQuSIlAAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAYAAACM/rhtAAAGFklEQVR4" +
        "Xu1YW0wcVRj+zpmzC8uyLNYsaLG0FFggmLQVlcZLiFpMbBs1rfvgS2NieLBeaNL4zINPapMaJdpWY4xPjUsajA+SqDEbRZtiY0mp" +
        "y00uSmuQYguzLMvuzBzzz87She7QZbv0wfgle5mZc/7zzfdfzgX4H7cHlqE7DwQCLBgMIhAI3J71LJEai34BGABkpq5Elmdpc6Ox" +
        "zOMmBRsbGxsikcg9G80gE4qLiyMDAwO/MMZIQeIm6cv87NmzxzM6OnrC7XYHSkpKFMMgpe8cOOeIRCJQVfVnr9fb1t/f/1tHRwdj" +
        "LS0tIhQKaZWVle81NTW1HzlyxCgtLYWUGcNgQxGNRuXp06eV7u7uX5ubm3cHg0HNVM/n87l9Pt/YyZMnN/n9fjY3N8fzqiCzwlvq" +
        "ti+oKAoKCgpIGK2trU2cPXv24fn5+T5Bfp6ZmXFUV1cXkGtVVZWqqsLj8YCZhnMEkWEU6wwwNMCIAaIoaSz9GV1KSa6FpmkUh7ys" +
        "rEwuLCx46BkRNNsYhmHoevINHQ4Hamtrc2SWAdM/QB/8GErL57Y2BwYGlgXRNI0xxkwy6WWFbi4boLda/8dI9omriF94F8bSNUhD" +
        "h5ZIIKFLSEMzC1z84gfQrw9b9pN90kE8pDQTeFnBm5Cze6UBcAFjuhcJdRwFj38Ice8jUEprwbiA9vsX0MIfwbH9QLLGmaLYh1LK" +
        "xXkCA5gCCBcKnvgMxvUR6H/2IN5/DIhdhbLlGYjtB1H49BkwdwVgUJwqa46dZ4IA9BhkfA7M6QUv3oLFbw5CGgkw4Ub84nFAEXA+" +
        "+FaSFF+b3OoYvD2QGgC0sSAWux9F/MI70Ma7IBMRMOcm043cfR/0ia8gFy5j6ftDiH33IqBFrTTNXHfzp6Clhqh6AUpFK+BwQ5/6" +
        "lmpIcu7nTsilf8BLqgBnCYT/pWTocWeSoE1Jyx/BFIQLTLjMK7HteeiVQWh/fG3WROZww7HjTTCHB0rFk1l5LP8EKYvBoF/+DtrE" +
        "l2ayKJPk1isQ256FEf0LSz++Cmfz22BKoRWH9lmc/+WV6SoD2kQ3RNVzpgtF1QHIxDyYqxz8rvvNFzBm+sxylAwBe+RfQavUFDzW" +
        "uTyqXPwb2tCncNS3gbnKVjxLTof2yL+C6TDdDTBnCZwPdIA5zemVJtas4s+M46xb5oKUOooLwn/ohoVbqJaOjVUwBZqfaUVzi3jL" +
        "hIwK5jwP24ExMLa2s+zGTO9lphM1pHVZNGpV+DsEGpOWeamVjbUvSRL0er3MMAxzYqQGRDIcDudfSRvQmESO1qOWklJRFEGkiSDf" +
        "uXPn4uTk5Gw4HC7at2+fdDqdCi3B1wG7Srt2kUsDbTFcLpccHBw0Ll26JCorK6+MjIxAtLS08FAoFKuqqjrW2dnZSUvv8vJyU/I8" +
        "xGJWewZSUAiB6elp1tXVxVVVDU5MTIQDgYCSMsCllLKmpua1RCLxihCiPLWiXQPJfSsza0ZJhlUnqTcvpTX32ZwWpEAxp2laRFGU" +
        "M3V1dR09PT2qmROrCUgplf3795dEIhGp6/qK5+T31D36VRSFjHpVVe3jnJfSS1qJRjF93ePxPCSEmEu1TY1VVFSk0xYzdU126H9d" +
        "XV381KlTK7JzRe6bkiY3K9eyjT/O+UxjY6OeHg70n3Ounzt3bnQ929dQKGRyCAaDy+czmWJk9T3zmtSprq5+fXZ29m7LXdaWghW6" +
        "3e43OOeFq4I+trCw8L6UMmbdN1Xyer2az+c7cf78+avWpm11Iq24ziaIKZ31mpqaYxUVFUdbW1tvSp7UdnU1MlWC3t5ejIyM/LR5" +
        "8+anQqFQ3DrNskU2czElAm2sd+/du1drb2/XZ2dnV5QhwzAy2uGca6mRydUej0fu2rULhw8f3hGNRt0ASF0z2ewYZkPQhMPh4FNT" +
        "UyISiRixWIzTYU9a3NktT8y5PrW/FkIYY2NjCrmdEsVetxvIxsU0iOH3+18uLCz8pKGhwTyJygVEdGhoiE6xjg8PDx+1TgrWXHtl" +
        "Q3AZ9fX1TePj415N02xdshaoGG/dujUyPDzct2bDHJGbbJmxLmHWAzq/pqzO6ZPW97+DfwHjhp/2aU7x2QAAAABJRU5ErkJggolQ" +
        "TkcNChoKAAAADUlIRFIAAAAwAAAAMAgGAAAAVwL5hwAAB29JREFUeF7tWV1sU9cd/537aScmDlYhswIaHwMCxGsQWcoGmdeH0aWq" +
        "kPqQh1bry6QKWNEepkl9aAViapG6h0kTZVLVB0TRJq1mX9JoJzGNRQK2jiBFOGkVtDRAMrEATeI6uffa9+NU/+N7jeMljh3j0gd+" +
        "kn3ux/n4f5//+V/gMR6jLrBFRkvJZFKqa9YGYWBggANwK03/lSS8DAuEXnpDxHvd3d3bcrlcn2maURrIOV9MS18aGGMkdaiq6kQi" +
        "kb9fvXr1n6WLB8QJ4hOJxMumab6tKIoWi8XgeR5N8KURuxg455AkCdlsFvPz8wiHw++MjIy8QrIlmll/f7+cSqXcrq6upGEY/9i0" +
        "aRMOHz7sUOu67leCAVmWMTs7i9OnT+Py5cuKpmmvpdPpE8lkUmH0NzAw4HR0dPxG1/UXTp065W7dulXJZDKktsZKn7sAI+VX1rLj" +
        "ONA0jSzCO3ToEG7cuHGrt7d3x5kzZ/JEvLAxwzDWdXV1sQ0bNrD79+8LrmdmZoQZNQYMUJsBx4RgpAKampqQy+UQi8XY3r17WTqd" +
        "fsK27TAASwnGcc4dsneyOeL23r17sCwLra2t4lndvsB9QQiJkwW7cO9chNTaAaZRvOAUMQrvgj5EoWWBrGH9+vWCDh+uqqripshA" +
        "qR6JWFLbtm3bEI/HG6MA5OH8/kUo3e8Bsa4l18jn87hy5Uop8QtoLWVgAYgJGkxc16UBzwUkGc5/L4KpzZDbngL3XPD8PCzTgG7M" +
        "QW51wSQZ7tRH4PY8lPanRR96RqZTCRU3LmLiYf0wPYTch31wx96HJMmQQ6vR1Hceavv3xD09p/fUr7AmimtXwpIaeGiQZGHv6jd/" +
        "CsghwMuB52ZhD58Ez94Ea9kMdeePxXPtW28UrnlB+tWg8QwIiy0QQ8TxfAbWh8/Cmx4pMORacCfOI9T3ge/MD/pXg8bnPtwFt7NC" +
        "6vAc2COnBPGseR2Y1iJaurdH3gZFKmKQ+sPLV0N/AxnwY7t7dxBmKgHz3JPwZj4B//w/vinZgmBQq4TBSSPcg3X+GRi/3QT743cL" +
        "DHDnEfmAH8ul1R3Qn35PSJ+t+jqYHhPXkBTApQilCCZYUxt5LfRv/xLctSBFv1Eg3De/pdBAHyikB7RJyfHvFtdXth+CM/Y+uPUZ" +
        "mNJUbJWdRwSx0te+U0Zr5TSj8T5AIDOhZupf4NY9hL5/DvLap8D01aKle27ehXf3owLxon9x162IxjNAviApcD49B5Oiz/8uQ1rb" +
        "g9AP/ozQ/j8g9MwfxT09Nz/oE/2oPw9Sj2XQQBMqBQPPfw6t502oOw4Xoo1jwLr4ErQ9v4C8pgfqkz8TyR31Wy47LUXjGQj2gI4f" +
        "+evyQrLGObyZEcAx/Hu3wJwPtozzBmi8CRVB2eaD1JwpOrTun0Nq8aMNOat4X53tB2i8Bh7IVITJB6LToO6kk2Eg8pXJcmWjHhbE" +
        "JlWbxMtRUQNBKl1ykHjIoESPplyaieXWrsgAncyCdPpRQdf1iqfBUgZ4IPEAk5OTsG27vgNNnTAMQ5wOgyOtr5GiykoZkBVFETUY" +
        "OolRXWh6ehoTExN1klAfiOA1a9aIEg/Br5RItm2LiEAMiItQKJQdHx/3MpkMj0QiME2zgefh2hBogIQ7PDzsKYpi2mQaAFOSySQV" +
        "Tal08bupqannTp486Rw5csSlasRKKnNUiuScLxrdGGNeUCqsFqQB8gOyirNnzzrXrl3TV61a9ZdUKjUnClv+RLSg1NnZ+WvLsl5u" +
        "a2vDxo0bi2qrBeV+VIqVBgSqUVGZZ2xsjJj5t6qqzw0NDX1G4StggFrhGLt27Xppfn7+ecMwWljBc6otjoo5JEnaIEnSRooI/ngR" +
        "Heja87xxz/Nu+nNWuwGI4KJpmtPS0nLBNM13RkdHs8Ec5cQVGakVQVEskUi8JknSG47jUKFMBAkqmimKonie93o6nX4z6FsHinSW" +
        "2yonu6KCL5nUEj+Z+pQvfvToUTEX51wp3QDLrsW4oC+hpOJHH1bo/XLrLhByteYRoDh43759qy9dukRmIOaIRCLy3Nycu3nz5ld1" +
        "XX91MQ3kcrm3xsbG3gr6+pPyRCLBrl+/Pus7eE1WUAsDwh/27NmjT09Pv8sYezYajZaauliYcx5mjIXKUwDfbCzGmBnYr1/753Nz" +
        "cxRlRqPR6A8HBwfHjx07xo4fP15VVblqBoIyfGdn5088z/vVwYMHsX//frFTUnwuxWKlyKWeUbpC0eXEiRP0DeBPo6OjzwOUJFX+" +
        "Fhag5nTaMIy18XjcOXDgAPc8T6EQt0jleinB/F/koR22t7fX3b59Oy5cuBALzKpaB6+ZgVAolM9ms8rw8HC+p6eH045droFqc2TS" +
        "CqUvk5OT3sTEhBYOh6symwV7S7WcBs7a3d29LpPJ/DUWi+3YsmXLgkSrVgQM3LlzB7dv3840Nzf3Dw0N/a0hPuBDOOru3bujMzMz" +
        "u2/dulW1qpeC67q8vb1disfjNwcHBz+tcZNbEWrRWq2o+YS4UmLo62bNiy2GVCqF/v5+asVn01o5foxHjS8AJQJyCKn4pysAAAAA" +
        "SUVORK5CYIKJUE5HDQoaCgAAAA1JSERSAAAAQAAAAEAIBgAAAKppcd4AAAoYSURBVHhe7Vt9bFRZFf/d+z7mA0pLgbJAIaSA0Gl3" +
        "tVbQbkNKFnfXXTbGP2g1RmDVbNz4B6ASE5KVUiJuTFwTQ4z+YTSadaOMmiWGJSyr2MZE1rWBsnSYHdSuIJoW2m2XMp0389695tx5" +
        "r3SGKZ3OdGyr/SUN7Zv77tzzfc49B2ABC1jAAv6PwR5Au9bS0vKgz+cNqqqqZDgcFgBkPocmov8nCM8Bnv0sm1D6W3Gpvr6+SdO0" +
        "xxhjOv0tpZx3TGGMKVocx7lomuaZ7u7uFKCYQNqgMJEoRXwoFKrknL8M4KmxsTF6OR+tmbNgjCEYDIJz3mtZ1udjsdhbE5ngMUCp" +
        "fWNjY5llWeeklFsty3K2b98uN23aNG+ZoGkaBgYGcP78ecTjcd3v9w85jrMzEon0uMIXSr0BaADsRCLxFcbYVl3Xk0ePHjWbm5sV" +
        "B+c72tra0NHRkerr66s0DON7AFo87R93eNXV1f6KiorLo6OjNQcOHMDevXt5f3+/YoCUeTnPOQc6uxAClZWV6OnpwcGDBwXn3DFN" +
        "80OXLl2KtLe3c08DZHV1dWB4eHjF0qVLeXNzsxweHlYqRJsYhjG7miDJD0kg7Y/zRiqVUsIjWmpra7FlyxZcuXLFMAyjGkAkEonc" +
        "21HXdSmEIO4ogj0QB2OxGJLJZN5fPNNgRhnAdcjkMIWjKbf3zHbdunXKARIN9Mzv96vfdV2naKCQzVJGHPNUnjTg7t27ioPbtm1T" +
        "z0vqExRxJGk3XNPfjMH++68g4/+GXvslMM10IzUDJEUzptZMFBjnHL29vercZWVlsG1bfezRNTGkT6lT9FJ5eTnWr18/JedLBdH3" +
        "JsTdP0Pf8CIAYsDUuH37Nnn+KRdOyQAC5QKeZpREA1xJk5RlcgR8aS0gSGokXY6EZUMkBYLJBBiZp7QBbkC8dxXMLAcLrkqbhuv0" +
        "SAPI/vPBfanhZCDCS/cjwSCQvHAI1uknIIffAeM6GNLP9RUN0Ne0gDGefsYNtYbW0ju0hpK+7PPlg7wZUFqQDXOYj3wN0INInH4c" +
        "YuiKcnxgGszGI/A/9jKYsVhphBh6W62hteodRUZh+UpeJlBykNOTAnxFI/yPn0Ty4otggRWg8Gf/LQz7H78FRArayo9C3/wFpfJ8" +
        "5aMwGw6DL/tg2hl6jnOamBsMUHGeKbsngvwf/wVkahSJc21w/nUe4L60L7r5e9jXXoFv58/VGgXyFYqBTkFMmBsmwLT04UnlVWgD" +
        "Ut3H4PzzdSVtZi4BM8vAAlUQozeQ/OOXIR0rTbQyE65MpRAzmH0NkA7E4GUlSSltaMsegRi7DbvvN2CBhwCHEjA3+ZFJMP8yOINv" +
        "w7lxBvr6T0Hc+oubHAmwihCgL5qWEcwiA4goBpm8g8SZpyETQ5B2EsHWbvf5CJivMi3lDEj1TL7/rno69trTQHJEMcr/yT+Ar6Y6" +
        "J3/MIgPSXpvpAZgfOQbpJACRBFtUDWkNgWlk97nSXrd+81Wo982tx5SDhHDAyzdOO1udRQa40HzQa5/LEBlJXlu1HfaNc2DBla4Z" +
        "ULTTADsOvmg19HXPKH9hhJ7P1A9BESH/kDg3nCBldvQj3IKL6zC2fhN80UOQ8f70Z6T2yRGlKca2b4EFlqedH0lfvUuZ49SFUjbm" +
        "BgNUUUpRwIQY7EHijc+oCtD/idMwPrAXMJcAegD6qh3wP/kqtJVNSLzxabWWUuL0u7RH/pL3MPsmQHCrOnGrG4nffRZwxiDH+sEr" +
        "H4b56HfvK38oExT9f1J5gn/nK+DLP1xwMjQ3NECprkDy8kvKxv27zini0+otYPe9ilTkB+nYT8lS5cNqDa1V76hL3umrP2FuaIBK" +
        "Yxl8TS+lq8GKzW5ml06QUtEfQ9x6E/qmzwF0OSJttcb/zDlVDaaToPnMAC8kUtanSlvy5Np4VkjVXzosujbufsYrtkzwadO3/7mj" +
        "AR6yb4RcovjyBjBzkStpF24BlX0jNF3MDRMYJyqrK+fGc7PxhSy6PE0o3oUVv8N/A2QSbpE005hbGjAZZkDSk2F+aEAJkbcG0H16" +
        "ya/FZwB0TpVb5dE/yDsKUH+AblrnA7xzUoMnn5vhnBowoYGgiB8cHMSFCxfmA/3q7MSE69evY/Xq1RlnzqUVGQyQ1DJhTG1Ai0md" +
        "iJMbNmxAIpEoTU+gRCDiqSnqdYUIJEzXjMfTxnEG2LbNdF3XqBU2OjqqukH0MjGjqqpqXhHvgc7v+QQyh6GhIeoLUqOHcudxH0Dc" +
        "4D6f731d1/86OjracOrUKXn48GGNVJ82mM3G6EyABEg0xWIxGQwG76ZSqXdoXxqc8hJo4ogTCoWe1XX9J2NjY8k9e/bou3fv5osX" +
        "L54X3n8ykOS7urrkiRMnkpZl+aSUP4tEIvvcoRBnYgWh3HxdXd0PNU17bmRkBGvXrhVr165VvcEZ6gnmM4HmtoiLA9k62Typ/bVr" +
        "13ggECAa3rJt+6loNPqeWz5mTH55zJB1dXUvcM6fTyaTa/IJJfliqgarl2fMBLO9yRZiApk3Y+zXjuMcikQiQ25ZqRxhrhpSTYtt" +
        "3ry5LBgMNnBON5HFgTGmSSkdy7Ke5ZzvdRzHoWcTd5VSCk3TuBDiks/n+6oQNM3Cx8fZioFt27Genp6b7h7jo4CEXHmAbG1t1cLh" +
        "8B0AXcV8cTZCodDH3LkdFW6zGKCeOY5zq7u7+/xMfq8LYvh9V0c5E6FwOOw268BbW1unPMvAwAC7efPmpJoSDAb1eDxO17b5tG3M" +
        "jRs3+hKJBPf7/ZNqQHl5uaipqclLQ8LhMKl7zoHHwq5RMpGhUg9CXV3d1zVN+7ZNSYc7geqBTETTNM1xnNcjkciTD9zoHjKmPgtB" +
        "sQwY9xemaX7RcZxyN2PM2FcZsxBk4zs0TWuh392mfoYVMMaYEOJdx3F+OtFReaDRV865DAQCwrKsk9FoNJZr3XRQDANUSAuFQhWc" +
        "8zOO42yjLIuGkryprAnSHZ/Z8zKzyUB+gDx3NrwcnxhM2aphGIO2bT8RjUYvtre3s46OjrzMIRsFM6ClpUXv7Oy06+vraUTjO8Fg" +
        "0Dpy5IhWU1OjMsdcoYw8ew7J3+cMyRImY4BlWTh+/LgdjUb9mqa91tvbu8tLaqYjeQ953wdMBk3TykdGRkRbW5vW1NSk03QWaUER" +
        "IKHkPBclZJTW7tu3jx06dEjquh50v6ewO/GZ6AswxhwqIn0+nyo+vOnMUoAYQNpFFSr5i4lj74WiaA2gnCYQCLCuri5n165dzCtB" +
        "ZyKbywXa9+zZs6TuZE73RloLRMEM2LFjh+js7CSv/UvDMPbHYrGl+/fvx5o1azJq8JkEOcc7d+7QkK9Gub1t29+n/VtbW1k4HC7o" +
        "qwp2gi5UHK6trW0wDOMb8Xh8SSKRIO0sdt+coAsbmmkuKysTtm3/6OrVqyez/wfIbKAkxOaJOXNRSSkzBW8vzJX6X/quoou0BSxg" +
        "AQv4DwhoTGf8UUP2AAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAYAAABccqhmAAAkY0lEQVR4Xu2dC3Ac13Wm" +
        "z73dM3gQfIEvkaLoRC8TL3Mt6kGJa4OSaWqlTcWvQLaTsjb2lkta27FjW9KW1muT2mhlS+tQGzuVUqTYzqacFUXIqq1SXEps2iYc" +
        "SSYpcU2awBAQKXJLb4LiCwQJzEx3361z+/aggZkBZgYDoIH+v6omAGIw0z3T5z/nnnvuuUQAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" +
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAKiCq8ByVMpOvDUDUUFE7oWrCxm61t7fb/JWIZDWf" +
        "HIA5QM5GOjo62EamxUFO9YuIjo4O2dnZ6Y79gC6//PKF8+bNk1JK5XneVJ8HAJGE738+sYMHD54de4IsBJ2dnfx7b6pOfqoMT7S3" +
        "t1tdXV2OOXGrpaXlGiK6SSn1QSJaopRqMdEAALFGCG2GR4nojFLqN0KIX7uu+1JfX995/sVUCsFUCACHL9rjt7a2rlBK/Sel1B1C" +
        "iCYpJSnlD3WCrwAACkRAf2Xb8DzvDSHEc67rfq+3t7c7JAR50fRkqKoA8BifvT6H93V1dV9VSt1tWdYKz/P4ohg+eWEUD3kAAEbw" +
        "jFNUQgjJBztMz/MyRPSPjuM83NfX12fyZ+xFq5I0rJYA8PPw4bW0tNxKRN+TUl7Nhu95nsMXg8QfAGWhHaYQwrYsi+3onFLqm6lU" +
        "6vvmWdimJp0bqIYA5Iy/ubl5q5Rymwlh2PCnLZsJwBxlrBDs5GF1KpU6bZzqpERgsgIQ9vyPW5b1ecdxdJhfqsc3wwEAYkkZuTAW" +
        "AieRSCQcx3nJsqxbDx06dGayIjApATDZSbepqelx27bZ+LMcskw0h8ljmyDZ4ThOOW8CAHMK27a1PZioecJrU0plbdtO8CyB53m3" +
        "9fb2ciTAVJQTYGOtCE74dXZ2Ok1NTdsSicTns9ksG39ivCcLLvTixYuUzWb1xS9atIgSiQREAMQKdoCcIzt79ixlMhn9c319vbYJ" +
        "1y2e6GcbY0dr2/Z1RLSDiD4cOOJK3sCKIoCQ5/+QZVk/9zyPX7zoeJ8vjo/BwUF9ge973/vommuuoauuuoouu+wyfeH8ZmA4AOIA" +
        "e3u+19nQ33jjDTp+/DgdOHCA9u/fTwMDA9TQ0KCdJdtEMUKRwLZUKvVApSJQiQDocf/69evnDw0N7ZdSXuG6rmcy/XnwhbC3T6fT" +
        "tGXLFvroRz9KTU1NVFtbq98A/t14FwrAXCaZTJLJ8msh2LVrF+3cuVPby7x588aLBoIKQc+yrBsPHTq0f+vWrfKBBx6YeBwRomwB" +
        "CHn/bbZtb3Uch7P9BYcSfGEXLlygZcuW0de+9jXauHGjVj8eAgQeH14fxBm2hyAiYKfIgnDkyBHavn27jgoWLFhQVAR4mtCyLMt1" +
        "3a7Dhw9vqiQhWK4A6MdfffXVS2zbPiyEaFRKBTMBo2Dj53CmtbWVHnzwQVq+fDmdP68rG3VUAAAYTZAIDIbEjz76KD3zzDO0ePHi" +
        "8SIBV0ppKaVu6enp+VW5Q4GyLJHr+znbaNv2Fy3LWup5HocheSLCBs6en43/4Ycf1hdw7tw5/f8wfgAKw9EwO86hoSE9O3bffffR" +
        "xz/+ce1I+f8LEUwjep73TbZFs3ioZMqOAK688spkIpHo5rE/C8DYsT9fBJ88Z/cfe+wxbfx8QcUuAACQTzAs4Gjgnnvuob179+rk" +
        "YJEZAnbEHAm0dXd395YzFCg5AuAEA3v/2traNinl5eYE8/6eBYATGF//+td12M/jfRg/AOURTBPyFOG9996rHWkwXTgWkwuwuS6A" +
        "f9fe3l6yXZf8wN27d+vHOo7zb/Uifn9hzyg4vOepPs7233TTTXrMz9N+AIDyYXtiZ7py5Uq688479fdFkubC5A94qT11dXWVXBRU" +
        "sgAETyql3GTGHXnDB/5/NviPfexjmNoDoAoE+TR2qqtWrSoYBfAw3ETk1zU3NzeY5fglDe9LFgBTashKs7TQdfGJ8li/ra2N1q5d" +
        "q79Hwg+AyRHOqd188800PDxc1K6EEPOTyWRdOa9YqgDopb7r1q1byLOAhcb/fKJc1LN+/Xo9n4niHgCqQ1A1eO211xYrm2fH7Ekp" +
        "G9LpdBO/KrfiK+XVS3pQgOndV7DePwj/ubyXZwFQ4ANAdWBb4gQgl80vXLhwPPviRiJlJd3KEgBDXoIhCFP45NasWaMjAQgAANUh" +
        "sK/GxkYtAsVmAxghRMkJQKYSASgIRwBcxsjzlmWscQYAlADbFK+arbZ9lRUuTESpa5rHA5EDmMtMxjlWw77GUlUBqAY8fABgLhLk" +
        "yaLk5CIjAMEswp49e3I5hCi9UQBMFi7j5T4YS5cujUyeLDICEMARQJBExFRiXCmWxyqptiVysCPjmpgotr+LnAAE3YP4DeN6AhAz" +
        "eHlJ/hITH+X5xyyDHVqwuCdqRFIA2POz8Xd0dOiZBRAj3DQpd9gf/gWBAH/LbbSsWiKrZta8GYHRP/fcc/Taa69FclFc5AQgDIsA" +
        "T32AOMCeXZLb9w+U+e3DRLVLiZTZWlLYpIbfpcT7/zNZ7/282Q+jajPYU06US+IjLQDIAcQI7isrJbmZC+RePEm6nMUzAiBtUkMn" +
        "9e90Wwzz2KgT1bA/TKQFAMQJP8HHu8gJmdBHrtmUtIn4/3K5gdmZDIwiEAAQQYK9L4MkQNX2wgRjmD0DKQBA1YEAABBjIABgcszS" +
        "uXnijnazsKag2iAHACrEjM+DxBwbU7ECnqihz9W02Z5N5z0FIAIAFaC4Mkdn6TN77iWn7+994w+m7aIM1xYISc7RHeT17/PPO6g3" +
        "iCGIAECZsPH7HjSz779Q9vDfkbDriOw6sq/4pC8CPG0XRcy5Oa/upPTzXyJRv4JqN+8g2djmi0B5zXTmBIgAQBkYzx8Yf+oxEvWX" +
        "ENn1lHnhK+S8+pRv/JOKBITvlQsdk5n/zxn/U5R54cskapcQZc9TetenyTvd7Rt/DCMBCAAokcD4JWX2fYO08dctJ/K4f4MgSjRU" +
        "RwS8jDZMyg6OOc6T/l0ljDL+r+hz1VGMVUcqc47Suz4ZEoHZt9hoMkQ0VgORQ4/5iTJ77qPs4Sd8z6+Nn1G+xzYiwJQ9HDBJOf47" +
        "uex6Iitp8gy6PJDIzZBc8Pv+ywUJvFIoZPx63M8rC10dvSgdCXyKku2Pk7XiRjPEiYdvhACAspCLm/wxPxu/XrFnZgOCbHqlIsDP" +
        "xbY9bzVZ81aPf07msRMynvEHmEjAu/g2qcHXiFbcZBYbxQMIACgN4zXt9342N+bXoXTgTXUgYKYCx4oAe9pSvbYWlGJhOOcGSlwH" +
        "wON5aeu8BOcn8s5Vq42JBDLnqOaDj5F9eUcuwRkXIACgdMxUnw7veThQyLDGioCQIcMqIazWBl54K+yS0edgk3Osc2Ljzw5ScuNf" +
        "mXOM30xACZ8IACFMlp9FgA1HJ+vGFtMEPycXULrr8+Se2Gu8bd5+suMQXhBURqt7HW1Icl7dQelf302U5M2seKgSiioCzx8YfzB9" +
        "iWlAAEqgFBEQktTwKUq0fIHkEp5nn6BSkEN/XZ4blOhyJBA+eIjBv3MmKOHlv1EkGtaQrF9J5A6NrlAsZvxRrV2YYhABgMoYTwR0" +
        "A49+SjTfRcnrHyJh15uxe4Hxe5CN59Cf8wT6kDozz1N0KjOgv2r072xj0EYwxqINXJG14iaq2byDRGI+kXPR5CBMJDDW88fU+Bnk" +
        "AEDlhESA0TmB5ALdvSfRfLc2/iAkzy/iGako1M794tvkvvOv5J3YR97g66TOHydSPM3oJ+rYo4t5K8ladi3Jle0kF15ljHqkPiGH" +
        "Ke+Vja1Us/kpPcWnsgN63p8TfnrMH/WqxWkCAgAmR1gEhNRjfg77xzX+YFZAWOS+84IuzXXf/IWOGrSjlxaRrPE1Qy85EKRO9pPq" +
        "d8g59hMSiQUkV2wg+/KPk/37nzDTkWNmGkxlny8CT9Iwi8DFE1Tzgb8h+4o7ol2yPI1AAMDkYRFQns6kSx57L7tupDhobNhvDJWj" +
        "hOzBR/SiHN0FODGfRM1icy7BYqNQ4JBIkAhyAsoh961fkvvGz8h5tZOS77+f5JJ1+XmGnAi0Ue2mH5E3cMw3fjNFCDAEANXCJNfk" +
        "8huKP6Mxfved5ynz4lfJGzhOoraRhD1vJAFYjKDgyMBRAEcG7lu7afjEHkqs/xYl1n7OiECQPGQB8cVJLr9eH8EUIfBBEhBUj1xR" +
        "UIFpO2P8eiXez/5Ih/uijlt/c0kud/8tY6qP4efzHBI8zScTlPnN1/TqxCAJOOr5wqW/pdQixAgMAUB1KWRgIePnlXi5qrxJrRo0" +
        "6NoCodcm8AIl/j55/X83ycdQQREMvyCIAMDUkgv7Xxxt/FVddaf8aKBuBWW7v68PPWXI+weAcYEAgCmEq++E3tUn8+KX/W29wmsH" +
        "qg2LAEcCv/0Oue+8SMSzCWVVH8YPCACYOjhxJyRlD/4PnfDjpbfV9fxj8duU8b/Zl7810qug3PxCjIAAgKkhCP3795Fz5B/9Djy5" +
        "/gFTiHJJJOeT++4Byvb+3dRGHHMACACYGkxS3z36JCk3Pb0dgzm/YNeR++pTusbAn+wqc5YhJmAWAIxGL7Yp403hcXZejb/S42+9" +
        "oeebP/fr8aczIcelw3Y9eWd6yTvxG7JW3Zw/KxCgk5FlXLCeTSixJ8EsABEAGA0XzujNOEs8ChmDMXYu+PEuniCyeKPPMoysGnD5" +
        "sHLJff2f/Wcr9vK6+WiwCKmEr3PI+BlEAGAEN03OK39PyuEltOzZxzNaoZt08qIabuNlivbNc/lfvRMvjPp5WvE8ElYNeSf3636C" +
        "vgiNwXPIO/VbUroeoQSvrlzdQlwkF4y53tkLBADkbmYeL2cOPEJq6F0imRy/Nx4LRPY8yWU3+D38wrvt6FJc5ffY06W40+z9A5cv" +
        "ErriUGUHSViNIaM1swXOBUr/8k7dt4CrCccVPI4UsoNUc9tPybpk45xpHQYBACEEiZolvjcsxSDsWvO4MP7Un8qcJ2/g/5HQ3X1n" +
        "otW2IrJsUunT5A28SlZtYwGj5Xbm84gjn5Kul5ljXYMgAGA0nATMhcTjeO7cVmDFHsMr+syeATOGaQAy3oYfweampSQDS3nMLANJ" +
        "QDCFROX2isp5RA9EAGA04VmAiSIA3UqrWPLMdPyZcYq0DgsIzwJMdL06MVpCsnAWAQEAIRSp9KmykoD51X3+ZiG8xl/MX0Pe0AmT" +
        "B5juRCDPUji6yYiY/3v+NebtKaB0IlP3HCwl56E7IPOMwdwBAgByXk1YtZT8N/eVNQ0oFwTGFQ6zPV1HIOddSq73m5nzmpzLqGkk" +
        "UcMzACPXmUMmSK7cRDIzYHY0niDn4QyFuhbNjUgAAgBGsGrIbrqrwnckZBB6ERCR4NZgR3eann0VPm2l8EyEmyarsZUEz1aM6hlo" +
        "tiGz66nmg39b2SvMkf4CEAAwmmqUAks/GrBWtpOoWTjJ7cIrRIf7LlmXbvafwIhSHuVOUYbbjc0BkB4Fo6lGKbBp5c27+fJuu1yI" +
        "U/LegFVBEDnDJBveQ9alt/jPqNcsFEAnAcs45kjoHwABAFOD9qyCLO6/r/fcm8YxMy9Eyg6Stebf+eN/vTZhGl9/FgEBAFND0Cp8" +
        "ze1kr95MKn12mqro2PunSTZcSonWP/dDfzMkAflAAMDUIixKXPNNvTAnaOA5pfC2ZNlzlFh3H4m6ZWY9A7x/MSAAYOrQ/f9ckotb" +
        "KHndfyM1fLL4WLwayCSpi++QfeUfk33Vn/ihf7gzMMgDAgCmFjZA5ZJ99X+gRMsX/e2/dNFNlb0yG//wu2St/IDZloxrEXB7TwTe" +
        "IVBdctt7hzCdgLlfP28aqi685ScFq+Kd/ZWLvLmotWID1dzyY7NenwmLTFRKk6MFBABUj6AnQF7rbzZ2f2UebxrKwwG9ZTdPD3Ky" +
        "sKKiGjZ87jXg6KjCvvLTI8avz2Psrc3n4O80DEaAAIDqoKf6pN7s0+vfZ4wtXDc/IgKJtq9QzYeeJLm4yW/GEXQg0i25ivXcM3+v" +
        "H2MMf/iU3hqs5sa/1Lv+6k49ecbPJYi+9/f690IExgABAJOHa+6F7e/79/yXaHj3Z8k7fShnqCMEXtjVY/Xa25+j5PpvklhwhV6Q" +
        "o9JnfDEwYjKqQIeHFm6GVOasXrDEi3x4M9Daf/8vZL/3T41n95uRjBCE/YIyL/1XGvrpreQc6/QfU41tyeYAKAUGk4MNSbLxP0WZ" +
        "F77i9//Pnqf0rk9TzeYdJBtbjUGHbjWdGOQkXYISrV/WeQHe5Ze3++Z+/jpRmD49OlznVX3JRWQ1tpB16Yf0IWqX+uc+qs4/wBi/" +
        "sPSmodnU35KoW06Z5//M38qcC5TMuccZCAConDHGrzf9ZMO26rRHT+/6JNVsfsqIwJhxeeCp2XhlkqzVW/TBP3PRkDp/LNSs0yPZ" +
        "8Hskahfr5x6xcZ7mM119R+H3/Bsx/se08etzSzRooWIgAugKDCqlkPGHt+G260npSOBTlGx/XK8JKJicC7oPB8k5YekoQkcShQja" +
        "chU0fB0O6Oo/5Q5R9v8+mPP8uZCf/w4ikAM5AFA+4xl/LgL3IwHv4tt+d2A9JVe0Of9Ib/5c0s71Q/vcYZJ5OcMvUkdgIg3v1CHK" +
        "9vyNLyThzH8QiRgR4KGLnk2IaU4AAgDKgxN0oTG/DvvHTq/p8F4RZc5RzQcfI/uKT5XRRpsNOyQIuc06zP9PhMkvWCtuoJr2J4i4" +
        "2cfY4QdEIAdyAKB0tOHYOpOux9HFjJ8flx2k5Ma/Ivvyjvwk4IRMsCHJRJgSZP+1vcLnOkYEGJ0TKFhDMHdBBABKwyTcnFd3UPrX" +
        "dxMlF/qeOhxeB5FAYPxBpr3sXvqBty/0tUQ4EvAcbdQsRH4/vzGJSP0z7w3QQJkXv0pO34/8J49RsRAiAFAi/hheNKwhWb+SVHbA" +
        "z8izMDDFjF93Di4DruzLXii44ajg57Lnlf5kZmyvhYioSCTAy4UTug+id+Zw6c89Ryjz0wGxxRi4teImPb/PU3yKx9d2ve8xw2F/" +
        "JXPsZi7fPXmAMr/6jL9jT2hmgF/LWrXJ7+FXTpheTASCpCQvHx46QYmWL+i1CrmoICZgCABKR4uAo+f1eX6fy3DJ5Y1E/X3z9Ji/" +
        "EuMPo7K6PJi39FLD5tDfnyLiqKMSQiKQGw7oLcz9vQO5EGm08Vd5pWKEgQCA8jB1+L4IPEmUmK+NM7nxe5M3fo3Zl1Ak/GXDfATf" +
        "l51LCDFWBJyLuneAb/wPmWrCEmca5hAYAoDyyYlAG9Vu+hF5A8fIvuIOP9tf7pi/IGbOPzcbMPbnCgkPB/SYv2ekd0DRRUhzGwgA" +
        "qAwtAh7J5dfrI5gijDxBr0JeQKThBUTx8/wBEABQObkCIDaiIm23o0i4cKmiXgRzBwgAmByz1YBm63lXGSQBAYgxEAAAYgwEAIAY" +
        "gxwAiBimbVh4jB7euw9UFQgAiBZcS8ALd5hQKbD+P+4XCKoKBABEA+PxZWMb1dz20/xpReXqRqCa6dxodI4DAQARwa+/59be1iUb" +
        "Jzin+NTqTzUQABAxxtvBx+QHQNWAAICIUa0tw0ApYBoQgBgDAQAgxkAAAIgxEAAAYgwEAIAYAwEAIMZAAACIMRAAAGIMBACAGAMB" +
        "ACDGQAAAiDEQAABiDAQAgBgDAQAgxkAAAIgxEAAAYgwEAIAYAwEAIMZAAACIMRAAAGIMBACAGBPprsBKKX0AMBuZDfdupAUgkUiQ" +
        "wC4wYJYS3LtRvocjJwCsmlJKymaz9Oyzz+rvAZjNvPvuu2TbNnmeF7nLiJwAsFrywW/Wa6+9Frk3DIByYeO3LCuSQ4LICYDjOPpg" +
        "EeA3DYDZDjszjmz5vo5aXiAyAsBvDBv8+vXr9RsW5XETAJXA9/iCBQvIdd3I3N+REQCGjX7JkiWReXMAqDZs/FGKAqouAJP13Bwm" +
        "ATBXmax9TPbvx1JVAQjGOZOh2hcIwFyBh8YcQVSTqsyxseHznP3Zs2fpzTff1N9HKcwBYDbDtsQzCefOnaPXX3+9qvZVlgC4riuI" +
        "Cv8Ne+5MJkPHjh3TJwsBAKA6BA72rbfeojNnzowrAJ7nlWXTpT6Y63HFsmXLBojoCBu7GmPhQQHPgQMHIlnwAMBsJRCA7u5uunjx" +
        "YqHiOCWEEK7rDgohjvB1dnZ2llRDX6oAMKKrq4szdKfMGznqBXh8UldXR/v376fjx49TbW0togAAqgBXww4NDdEvfvELSiaTxeyK" +
        "o/Nh13XPFLLPYpQsAO3t7cFj95pEXZ7CcOg/MDBAu3btopqaGkQCAEwSTvrV19fTyy+/TEeOHNFOdmxJsVLKMzZ5qK+v74IZplc3" +
        "Ali+fLl+QiFEF4ckQog88eCTbWhooJ07d+qT5ROPYv0zALOBoDiOc2tPPPHEeDNkPATgS/pXIvJCznpCSo4AOjs79UqGurq6/a7r" +
        "nuAxB1G+ynC4wie8fft2bfxRrYEGIOqwQ120aBE9/vjjRb2/ccrS8zxlWdY/88+Bsy6FkgWAjb2jo8Pav3//OSHEP0kphVIqb1KS" +
        "jZ49PycDH330UR2yBIt7AAATE9TTNDY2suPVB0fWhWoAOPxnW/Q8r9fzvP0cpHd2dpZcLFCOAFBzc7MeBkgpv+t5XtoMA/LGGnyi" +
        "XPP8zDPP0COPPKIFgZMXUSuDBCBqBOsEli5dSj/5yU/ou9/9rk6oj4OeARBCPJxKpTIdHR1l2bQeOJQDRwGsME1NTf/Ltu07Hcdx" +
        "hBAFKwo5/Oek4I033kj33HMPrVq1ii5cuJBb7Rcs/QUgrgRdr4LxPkfM6XRaj/nZ87Pxm2n3vLeIvb9lWez9j2YymbajR49mzbC8" +
        "pAQgU3YpsIkCWHH+wvO8jwkh6s2L5olJEAns3buX7rrrLvrMZz5DW7Zs0eMa/h3nCqK4RBKA6SBY8s7RMVfPsnN88cUXtfFzEp3D" +
        "fmacojrOy7ENf+Po0aNp45zL6jpSdgTABFHA2rVrv5hIJP7acZysECJR7E3jSICNnZXt0ksvpU2bNullv2vWrKHFixePN7cJwJyF" +
        "82Vc3ssVflzkw/P8bPgMD5vHq/tXSjm2bduu63amUqk7Apss982qSACY9vZ2mwuDmpqank4kEp/IZrPjikAQ7rMQcFEDqx5HAqtX" +
        "r8Z0IYgdbA9s4Fzbz+W9XOHHNhGE/ONNn3Py3bIsy/O840R0bSqVOltu6B9QsQBwtpGPtra2ha7r/otlWddNFAnoPxJCTxUGK5tY" +
        "ENAABMQNU0ujQ38+2Cb4/yaqm2Hjl1JaSqkzrutu6evre9kU/pQV+ldDABjOOHptbW2Lx4gAj0smFBckAUHcKaf1PYf9lmXZnued" +
        "EULc2tPT81KloX+1BGCsCDxpWdatZrrPFUKgqR8Ak8fjxXe2bXPYz0mCP2HjD4bhk3n6Cb10iehIgB/b1NS0TQjxDSklK5U+cVMv" +
        "UK3XAiAuaPvh8T5fsOd5OzzP+1Jvb++pyXr+akYAuefaunWreOCBB7ympqYbpJR/IYT4sDlxHb74KQBdQhwcAACfYO4+cJoWV/iZ" +
        "KtpupdRDqVTqSfPYnMOdLFX3ymFlam1t/bBS6l6l1M08dgmPd7iIYbInH3PKqviaBvB5Tg629lH7YiilDiml/qcQ4sdc5Rda5Vdy" +
        "oc9EVF0AQgqlnT//09zc3CyE2KKU+oBS6lohxEJzTHR+oAgTZYunGyR0J4fneReJiI+DvKpPSvmz7u7uvYENEREPA8qe55+IqbZA" +
        "PmkWgZxibdiwoe706dPzLMtq5umMiU4QjOCnU3gNlppPRD8WQsw3nZmm+nMcj+Ckvi6E+C1/pp7nVf1GjQFHh4aGBo4dO3YufK2h" +
        "6r6qef0w03XjSF6j3NXVxReBm2OScPa3v7//hJSyMQICwKvRpOu6Gw4fPsweC0yOsK2Mcp5TwXQJQCHRkR0dHVNxTXOW/v5+wWu9" +
        "Dx48uNiyrFeklIsjJACbW1tbd/f09FgtLS0Q+TIxPfzYQU6Jpy/GTAgAqBzdhIULrxzHeTVKAqCUuqWnp+dX1ZqeAtND1DLJAIBp" +
        "BAIAQIyBAAAQYyAAAMQYCAAAMQYCAECMgQAAEGMgAADEGAgAADEGAgBAjIEAABBjyt4YJMZEYd2EPgfXdaNwLqPgpcrc6YkXLJXS" +
        "EHYamNZFNbMVRADjI3hxCx+hvuvBiq2Z+KqXh7quy1tARQrT8k3xXhERea8sXjYdETGKLJHzJBFiVAcWFoFXXnmFG3Fw95YZfd+k" +
        "lAszmQw331gUleXASqk/lFI+X1tbK4eHh2ekPZiUUnv9urq69J49e4ZC99KUdNOZC8zojRxVgnbLzc3NSaXUbVLKjxDRDUqplePs" +
        "0zYd6OXA3BtOCLEgSt5NKTVIRByZBOc4k5wXQrwspeRt7H/6u9/9rn8q+unNBSAA+egbuKWl5VYi+kshRIvpzBqpz3uGhSgPv9lz" +
        "dAh6FHqe16+UejCVSn3fnF0UBCoyROtTm3l0D8Pm5uZvSSm38em4/g6NUdzbIGqfXZSSbjwy0jka3p+Ct91yXXen53lf6O3tPW1u" +
        "syid74yBWQBDaLPTbYlEYmsmk+GdjZiijUuj5vVmmBkTpALRkNl+Qm+trRzHcRKJxB2O4zQS0RYzHEDbsiiNIWeSoI1VU1PTZsuy" +
        "fuZ5Hmeyi2aQeaMWvumy2cgl42MJfx58cKv0YkMjpVTGtu2k67rbUqnUA2hd5jNjqh0h9HuwYcOG2oGBgQNSyqtd1/XMdmajCDz+" +
        "4OAg2bZNixcvzu3qCmYG/kzOnTunt9eeN2+e/lyK7JkQTNtyZLeup6fn8NatWyXvZDUzZx4NYj8E6OjokJ2dne7g4OAtlmWx8Rfc" +
        "1JTHkezxOSXwkY98hG655RZavXp1LhrAcGD6CbbY7u/vp5deeok769L58+epvr6+kAjwhgqubdsJx3H+IxHds3v37qptsTVbib0A" +
        "BLiu+0e2zbuX6d038jw/G39DQwPdf//9tHHjRnIchzIZ3q0JzDSNjY20bt06uvnmm+mhhx6iw4cPFxQBjupMdPAH69evv98ULcWa" +
        "uA8BwuH/QSHEVWbPwlEVkiwI6XSavvOd73CykE6ePKkjAnj9aMCRAEdmCxcu1J/N3XffTWfOnKFEIlEoJ8ACn1VKvT+VSqXiPgxA" +
        "KTCRGhgYqFNKrTC38yhR5OQSj/lvv/127fn5BuNxZiAA4Q0d8f3I5pbT+V7wZ8HGzrmASy65hD73uc/p6KyIQLMAJC3LWsWfdyqV" +
        "irUThADwrouWxQkizvznwd6FDZ7H/Bz2880Gogl/ThcuXOCELi1fvlwP24pFaWamJ/bgbh4hzxPwzcM3EWf7L7vssvG8CogA/Hmx" +
        "SPNQ4D3vec9En1esPX8ABKAE+MaC55898GeFz6s0IAAAxBgIAAAxBgIAQIyBAJRAMKUFZg+o0SgNCMAIectDgylAnl8+ceKEnmaK" +
        "2jp8EPoAldJ1GzwV+Pbbb0/0eWE5sFkWGXtMk82Cy345mzw0NET79u2jmpqaYgtNQATgMt/a2lrq7e2lN954g5LJZFHB9jyv6DLv" +
        "OIEIwG/6wet6uaVVHnxT8eKSp59+mo4dO0bz58/XtQGIBKIFlwJzNSB//cEPfqBPrsgwQC8KEkKcj9YVzAwohiC/YWRzc/P/kVL+" +
        "oVkKPMo7cBTAy02bmprowQcf1OWmHGbyzQYhmHk47K+rq9PCvH37dnr22We1UPvNnEbBZcDC87w36+vrr96/f//FiPQwnDFiLwCh" +
        "BqCftSzrh47jFF0OzCKwbNkyXWvO5aZccYaCk5mH12pw2P/DH/6Quru79arNQj0BuDmQbduW67o/TqVSd6IpiN/1JtZ0dXWxmxDJ" +
        "ZPKf0un0GW65XajVdjAU4FVm3/72t2nFihW0Zs2aXD8AMDNwmM8JPx7zczRWzPjNkIDDfw4CfjQzZxs9Yh8BMIEnaG5u/qJlWX/t" +
        "OE5WCJEo9HEFU4IcbvKKs6ApBZgZ+P3nsT8n/Mbr3qyUynIzENd1O1Op1B3w/j4QAEOoL+DTiUTiE9lsNmNEoOB7hNqA6MAiMF4u" +
        "JmT8x4no2lQqdTa0e1GsgQCMoN+Ltra2Ra7rPmlZ1q0myeeY/oBR2fMOlIbHzV34s7MsizsBHXEc54/7+vpeNtPfse4FGAABGE1u" +
        "04impqZtUsr7pZTJULdZ3DSzA93PnRO0HBl4nrfD87wv9fb2noLx59/woPB7otauXdtqWdafEtFtSqn3SilRPDILMMOB14jol0KI" +
        "/93d3f1zc9qxbwI6FkQARRiTJLJaWlquJqJLij0eRIrB2traHjPPz7DhB23BASgZabaYBrMQs607orZxQARQGjoB2NHRIbj3fEdH" +
        "R2l/BaaV4LPhr7zHo/H6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMJP8" +
        "f4hrcac+GvFLAAAAAElFTkSuQmCC";

    // ---------- Translations ----------
    // Picked from the Windows display language, or from --lang <code>.
    // {0} is replaced with the number of monitors.
    class Strings
    {
        public string Hint, SelectHint, All, Selected, EnterKey, ModeToWhite, ModeToBlack;
        public string[] Fonts = { "Segoe UI" };
        public bool Rtl;

        static Strings S(string hint, string selectHint, string all, string selected)
        {
            Strings s = new Strings();
            s.Hint = hint; s.SelectHint = selectHint; s.All = all; s.Selected = selected;
            return s;
        }

        public static Strings For(CultureInfo ci)
        {
            Strings s = ForBase(ci);
            // "Ctrl+1-N = tick"  ->  "Ctrl+1-N / right-click = tick"
            s.SelectHint = s.SelectHint.Replace("+1-{0} = ", "+1-{0} / " + RightClick(ci) + " = ");

            // Space switches black / white; Enter blacks out the ticked monitors
            string[] k = KeyWords(ci); // enter key, space key, "white screen", "black screen"
            s.EnterKey    = k[0];
            s.ModeToWhite = k[1] + " = " + k[2];
            s.ModeToBlack = k[1] + " = " + k[3];
            return s;
        }

        static string[] KeyWords(CultureInfo ci)
        {
            string lang = ci.TwoLetterISOLanguageName.ToLowerInvariant();
            string name = ci.Name;
            switch (lang)
            {
                case "es": return new string[] { "Intro", "Espacio", "pantalla blanca", "pantalla negra" };
                case "pt": return new string[] { "Enter", "Espa\u00E7o", "tela branca", "tela preta" };
                case "fr": return new string[] { "Entr\u00E9e", "Espace", "\u00E9cran blanc", "\u00E9cran noir" };
                case "de": return new string[] { "Enter", "Leertaste", "wei\u00DFer Bildschirm", "schwarzer Bildschirm" };
                case "it": return new string[] { "Invio", "Spazio", "schermo bianco", "schermo nero" };
                case "nl": return new string[] { "Enter", "Spatie", "wit scherm", "zwart scherm" };
                case "pl": return new string[] { "Enter", "Spacja", "bia\u0142y ekran", "czarny ekran" };
                case "cs": return new string[] { "Enter", "Mezern\u00EDk", "b\u00EDl\u00E1 obrazovka", "\u010Dern\u00E1 obrazovka" };
                case "sk": return new string[] { "Enter", "Medzern\u00EDk", "biela obrazovka", "\u010Dierna obrazovka" };
                case "hu": return new string[] { "Enter", "Sz\u00F3k\u00F6z", "feh\u00E9r k\u00E9perny\u0151", "fekete k\u00E9perny\u0151" };
                case "ro": return new string[] { "Enter", "Spa\u021Biu", "ecran alb", "ecran negru" };
                case "sv": return new string[] { "Enter", "Mellanslag", "vit sk\u00E4rm", "svart sk\u00E4rm" };
                case "da": return new string[] { "Enter", "Mellemrum", "hvid sk\u00E6rm", "sort sk\u00E6rm" };
                case "nb":
                case "nn":
                case "no": return new string[] { "Enter", "Mellomrom", "hvit skjerm", "svart skjerm" };
                case "fi": return new string[] { "Enter", "V\u00E4lily\u00F6nti", "valkoinen n\u00E4ytt\u00F6", "musta n\u00E4ytt\u00F6" };
                case "tr": return new string[] { "Enter", "Bo\u015Fluk", "beyaz ekran", "siyah ekran" };
                case "el": return new string[] { "Enter", "\u0394\u03B9\u03AC\u03C3\u03C4\u03B7\u03BC\u03B1", "\u03BB\u03B5\u03C5\u03BA\u03AE \u03BF\u03B8\u03CC\u03BD\u03B7", "\u03BC\u03B1\u03CD\u03C1\u03B7 \u03BF\u03B8\u03CC\u03BD\u03B7" };
                case "ru": return new string[] { "Enter", "\u041F\u0440\u043E\u0431\u0435\u043B", "\u0431\u0435\u043B\u044B\u0439 \u044D\u043A\u0440\u0430\u043D", "\u0447\u0451\u0440\u043D\u044B\u0439 \u044D\u043A\u0440\u0430\u043D" };
                case "uk": return new string[] { "Enter", "\u041F\u0440\u043E\u0431\u0456\u043B", "\u0431\u0456\u043B\u0438\u0439 \u0435\u043A\u0440\u0430\u043D", "\u0447\u043E\u0440\u043D\u0438\u0439 \u0435\u043A\u0440\u0430\u043D" };
                case "bg": return new string[] { "Enter", "\u0418\u043D\u0442\u0435\u0440\u0432\u0430\u043B", "\u0431\u044F\u043B \u0435\u043A\u0440\u0430\u043D", "\u0447\u0435\u0440\u0435\u043D \u0435\u043A\u0440\u0430\u043D" };
                case "vi": return new string[] { "Enter", "D\u1EA5u c\u00E1ch", "m\u00E0n h\u00ECnh tr\u1EAFng", "m\u00E0n h\u00ECnh \u0111en" };
                case "id": return new string[] { "Enter", "Spasi", "layar putih", "layar hitam" };
                case "ms": return new string[] { "Enter", "Space", "skrin putih", "skrin hitam" };
                case "zh":
                    return (name.Contains("Hant") || name.EndsWith("TW") || name.EndsWith("HK") || name.EndsWith("MO"))
                        ? new string[] { "Enter", "\u7A7A\u767D\u9375", "\u767D\u5C4F", "\u9ED1\u5C4F" }
                        : new string[] { "Enter", "\u7A7A\u683C", "\u767D\u5C4F", "\u9ED1\u5C4F" };
                case "ja": return new string[] { "Enter", "\u30B9\u30DA\u30FC\u30B9", "\u767D\u3044\u753B\u9762", "\u9ED2\u3044\u753B\u9762" };
                case "ko": return new string[] { "Enter", "\uC2A4\uD398\uC774\uC2A4", "\uD770 \uD654\uBA74", "\uAC80\uC740 \uD654\uBA74" };
                case "th": return new string[] { "Enter", "\u0E40\u0E27\u0E49\u0E19\u0E27\u0E23\u0E23\u0E04", "\u0E08\u0E2D\u0E2A\u0E35\u0E02\u0E32\u0E27", "\u0E08\u0E2D\u0E2A\u0E35\u0E14\u0E33" };
                case "hi": return new string[] { "Enter", "\u0938\u094D\u092A\u0947\u0938", "\u0938\u092B\u093C\u0947\u0926 \u0938\u094D\u0915\u094D\u0930\u0940\u0928", "\u0915\u093E\u0932\u0940 \u0938\u094D\u0915\u094D\u0930\u0940\u0928" };
                case "ar": return new string[] { "Enter", "\u0645\u0633\u0627\u0641\u0629", "\u0634\u0627\u0634\u0629 \u0628\u064A\u0636\u0627\u0621", "\u0634\u0627\u0634\u0629 \u0633\u0648\u062F\u0627\u0621" };
                case "fa": return new string[] { "Enter", "\u0641\u0627\u0635\u0644\u0647", "\u0635\u0641\u062D\u0647 \u0633\u0641\u06CC\u062F", "\u0635\u0641\u062D\u0647 \u0633\u06CC\u0627\u0647" };
                case "he": return new string[] { "Enter", "\u05E8\u05D5\u05D5\u05D7", "\u05DE\u05E1\u05DA \u05DC\u05D1\u05DF", "\u05DE\u05E1\u05DA \u05E9\u05D7\u05D5\u05E8" };
                default:   return new string[] { "Enter", "Space", "white screen", "black screen" };
            }
        }

        static string RightClick(CultureInfo ci)
        {
            string lang = ci.TwoLetterISOLanguageName.ToLowerInvariant();
            string name = ci.Name;
            switch (lang)
            {
                case "es": return "clic derecho";
                case "pt": return "clique direito";
                case "fr": return "clic droit";
                case "de": return "Rechtsklick";
                case "it": return "clic destro";
                case "nl": return "rechtsklik";
                case "pl": return "prawy klik";
                case "cs": return "prav\u00E9 tla\u010D\u00EDtko";
                case "sk": return "prav\u00E9 tla\u010Didlo";
                case "hu": return "jobb klikk";
                case "ro": return "clic dreapta";
                case "sv": return "h\u00F6gerklick";
                case "da": return "h\u00F8jreklik";
                case "nb":
                case "nn":
                case "no": return "h\u00F8yreklikk";
                case "fi": return "hiiren oikea";
                case "tr": return "sa\u011F t\u0131k";
                case "el": return "\u03B4\u03B5\u03BE\u03AF \u03BA\u03BB\u03B9\u03BA";
                case "ru": return "\u041F\u041A\u041C";
                case "uk": return "\u041F\u041A\u041C";
                case "bg": return "\u0434\u0435\u0441\u0435\u043D \u043A\u043B\u0438\u043A";
                case "vi": return "chu\u1ED9t ph\u1EA3i";
                case "id":
                case "ms": return "klik kanan";
                case "zh":
                    return (name.Contains("Hant") || name.EndsWith("TW") || name.EndsWith("HK") || name.EndsWith("MO"))
                        ? "\u53F3\u9375" : "\u53F3\u952E";
                case "ja": return "\u53F3\u30AF\u30EA\u30C3\u30AF";
                case "ko": return "\uC6B0\uD074\uB9AD";
                case "th": return "\u0E04\u0E25\u0E34\u0E01\u0E02\u0E27\u0E32";
                case "hi": return "\u0930\u093E\u0907\u091F-\u0915\u094D\u0932\u093F\u0915";
                case "ar": return "\u0632\u0631 \u0627\u0644\u0641\u0623\u0631\u0629 \u0627\u0644\u0623\u064A\u0645\u0646";
                case "fa": return "\u06A9\u0644\u06CC\u06A9 \u0631\u0627\u0633\u062A";
                case "he": return "\u05E7\u05DC\u05D9\u05E7 \u05D9\u05DE\u05E0\u05D9";
                default:   return "right-click";
            }
        }

        static Strings ForBase(CultureInfo ci)
        {
            string lang = ci.TwoLetterISOLanguageName.ToLowerInvariant();
            string name = ci.Name;
            Strings s;
            switch (lang)
            {
                case "es": return S("1-{0} = apagar pantalla   0 = todas   Esc = cancelar",
                                    "Ctrl+1-{0} = marcar   Intro = apagar las marcadas",
                                    "Todas las pantallas", "Apagar las marcadas");
                case "pt": return S("1-{0} = escurecer   0 = todos   Esc = cancelar",
                                    "Ctrl+1-{0} = marcar   Enter = escurecer marcados",
                                    "Todos os monitores", "Escurecer marcados");
                case "fr": return S("1-{0} = \u00E9cran noir   0 = tous   \u00C9chap = annuler",
                                    "Ctrl+1-{0} = cocher   Entr\u00E9e = noircir la s\u00E9lection",
                                    "Tous les \u00E9crans", "Noircir la s\u00E9lection");
                case "de": return S("1-{0} = abdunkeln   0 = alle   Esc = abbrechen",
                                    "Strg+1-{0} = ausw\u00E4hlen   Enter = Auswahl abdunkeln",
                                    "Alle Bildschirme", "Auswahl abdunkeln");
                case "it": return S("1-{0} = oscura   0 = tutti   Esc = annulla",
                                    "Ctrl+1-{0} = seleziona   Invio = oscura selezionati",
                                    "Tutti i monitor", "Oscura selezionati");
                case "nl": return S("1-{0} = verduisteren   0 = alle   Esc = annuleren",
                                    "Ctrl+1-{0} = selecteren   Enter = selectie verduisteren",
                                    "Alle schermen", "Selectie verduisteren");
                case "pl": return S("1-{0} = wyga\u015B   0 = wszystkie   Esc = anuluj",
                                    "Ctrl+1-{0} = zaznacz   Enter = wyga\u015B zaznaczone",
                                    "Wszystkie monitory", "Wyga\u015B zaznaczone");
                case "cs": return S("1-{0} = zatemnit   0 = v\u0161e   Esc = zru\u0161it",
                                    "Ctrl+1-{0} = vybrat   Enter = zatemnit vybran\u00E9",
                                    "V\u0161echny monitory", "Zatemnit vybran\u00E9");
                case "sk": return S("1-{0} = zatemni\u0165   0 = v\u0161etky   Esc = zru\u0161i\u0165",
                                    "Ctrl+1-{0} = vybra\u0165   Enter = zatemni\u0165 vybran\u00E9",
                                    "V\u0161etky monitory", "Zatemni\u0165 vybran\u00E9");
                case "hu": return S("1-{0} = els\u00F6t\u00E9t\u00EDt\u00E9s   0 = mind   Esc = m\u00E9gse",
                                    "Ctrl+1-{0} = kijel\u00F6l\u00E9s   Enter = kijel\u00F6ltek els\u00F6t\u00E9t\u00EDt\u00E9se",
                                    "\u00D6sszes monitor", "Kijel\u00F6ltek els\u00F6t\u00E9t\u00EDt\u00E9se");
                case "ro": return S("1-{0} = \u00EEntunec\u0103   0 = toate   Esc = anuleaz\u0103",
                                    "Ctrl+1-{0} = selecteaz\u0103   Enter = \u00EEntunec\u0103 selec\u021Bia",
                                    "Toate monitoarele", "\u00CEntunec\u0103 selec\u021Bia");
                case "sv": return S("1-{0} = sl\u00E4ck   0 = alla   Esc = avbryt",
                                    "Ctrl+1-{0} = markera   Enter = sl\u00E4ck markerade",
                                    "Alla sk\u00E4rmar", "Sl\u00E4ck markerade");
                case "da": return S("1-{0} = sluk   0 = alle   Esc = annuller",
                                    "Ctrl+1-{0} = v\u00E6lg   Enter = sluk valgte",
                                    "Alle sk\u00E6rme", "Sluk valgte");
                case "nb":
                case "nn":
                case "no": return S("1-{0} = sl\u00E5 av   0 = alle   Esc = avbryt",
                                    "Ctrl+1-{0} = velg   Enter = sl\u00E5 av valgte",
                                    "Alle skjermer", "Sl\u00E5 av valgte");
                case "fi": return S("1-{0} = pimenn\u00E4   0 = kaikki   Esc = peruuta",
                                    "Ctrl+1-{0} = valitse   Enter = pimenn\u00E4 valitut",
                                    "Kaikki n\u00E4yt\u00F6t", "Pimenn\u00E4 valitut");
                case "tr": return S("1-{0} = karart   0 = t\u00FCm\u00FC   Esc = iptal",
                                    "Ctrl+1-{0} = se\u00E7   Enter = se\u00E7ilenleri karart",
                                    "T\u00FCm ekranlar", "Se\u00E7ilenleri karart");
                case "el": return S("1-{0} = \u03C3\u03BA\u03BF\u03C4\u03B5\u03AF\u03BD\u03B9\u03B1\u03C3\u03BC\u03B1   0 = \u03CC\u03BB\u03B5\u03C2   Esc = \u03B1\u03BA\u03CD\u03C1\u03C9\u03C3\u03B7",
                                    "Ctrl+1-{0} = \u03B5\u03C0\u03B9\u03BB\u03BF\u03B3\u03AE   Enter = \u03C3\u03BA\u03BF\u03C4\u03B5\u03AF\u03BD\u03B9\u03B1\u03C3\u03BC\u03B1 \u03B5\u03C0\u03B9\u03BB\u03B5\u03B3\u03BC\u03AD\u03BD\u03C9\u03BD",
                                    "\u038C\u03BB\u03B5\u03C2 \u03BF\u03B9 \u03BF\u03B8\u03CC\u03BD\u03B5\u03C2", "\u03A3\u03BA\u03BF\u03C4\u03B5\u03AF\u03BD\u03B9\u03B1\u03C3\u03BC\u03B1 \u03B5\u03C0\u03B9\u03BB\u03B5\u03B3\u03BC\u03AD\u03BD\u03C9\u03BD");
                case "ru": return S("1-{0} = \u0437\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u044C   0 = \u0432\u0441\u0435   Esc = \u043E\u0442\u043C\u0435\u043D\u0430",
                                    "Ctrl+1-{0} = \u043E\u0442\u043C\u0435\u0442\u0438\u0442\u044C   Enter = \u0437\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u044C \u043E\u0442\u043C\u0435\u0447\u0435\u043D\u043D\u044B\u0435",
                                    "\u0412\u0441\u0435 \u043C\u043E\u043D\u0438\u0442\u043E\u0440\u044B", "\u0417\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u044C \u043E\u0442\u043C\u0435\u0447\u0435\u043D\u043D\u044B\u0435");
                case "uk": return S("1-{0} = \u0437\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u0438   0 = \u0443\u0441\u0456   Esc = \u0441\u043A\u0430\u0441\u0443\u0432\u0430\u0442\u0438",
                                    "Ctrl+1-{0} = \u043F\u043E\u0437\u043D\u0430\u0447\u0438\u0442\u0438   Enter = \u0437\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u0438 \u043F\u043E\u0437\u043D\u0430\u0447\u0435\u043D\u0456",
                                    "\u0423\u0441\u0456 \u043C\u043E\u043D\u0456\u0442\u043E\u0440\u0438", "\u0417\u0430\u0442\u0435\u043C\u043D\u0438\u0442\u0438 \u043F\u043E\u0437\u043D\u0430\u0447\u0435\u043D\u0456");
                case "bg": return S("1-{0} = \u0437\u0430\u0442\u044A\u043C\u043D\u0438   0 = \u0432\u0441\u0438\u0447\u043A\u0438   Esc = \u043E\u0442\u043A\u0430\u0437",
                                    "Ctrl+1-{0} = \u0438\u0437\u0431\u0435\u0440\u0438   Enter = \u0437\u0430\u0442\u044A\u043C\u043D\u0438 \u0438\u0437\u0431\u0440\u0430\u043D\u0438\u0442\u0435",
                                    "\u0412\u0441\u0438\u0447\u043A\u0438 \u043C\u043E\u043D\u0438\u0442\u043E\u0440\u0438", "\u0417\u0430\u0442\u044A\u043C\u043D\u0438 \u0438\u0437\u0431\u0440\u0430\u043D\u0438\u0442\u0435");
                case "vi": return S("1-{0} = t\u1EAFt m\u00E0n h\u00ECnh   0 = t\u1EA5t c\u1EA3   Esc = h\u1EE7y",
                                    "Ctrl+1-{0} = ch\u1ECDn   Enter = t\u1EAFt m\u00E0n h\u00ECnh \u0111\u00E3 ch\u1ECDn",
                                    "T\u1EA5t c\u1EA3 m\u00E0n h\u00ECnh", "T\u1EAFt m\u00E0n h\u00ECnh \u0111\u00E3 ch\u1ECDn");
                case "id": return S("1-{0} = gelapkan   0 = semua   Esc = batal",
                                    "Ctrl+1-{0} = pilih   Enter = gelapkan yang dipilih",
                                    "Semua layar", "Gelapkan yang dipilih");
                case "ms": return S("1-{0} = gelapkan   0 = semua   Esc = batal",
                                    "Ctrl+1-{0} = pilih   Enter = gelapkan yang dipilih",
                                    "Semua skrin", "Gelapkan yang dipilih");
                case "zh":
                {
                    bool traditional = name.Contains("Hant") || name.EndsWith("TW") || name.EndsWith("HK") || name.EndsWith("MO");
                    if (traditional)
                    {
                        s = S("1-{0} = \u9ED1\u5C4F   0 = \u5168\u90E8   Esc = \u53D6\u6D88",
                              "Ctrl+1-{0} = \u9078\u64C7   Enter = \u9ED1\u5C4F\u6240\u9078",
                              "\u5168\u90E8\u986F\u793A\u5668", "\u9ED1\u5C4F\u6240\u9078\u986F\u793A\u5668");
                        s.Fonts = new string[] { "Microsoft JhengHei UI", "Microsoft JhengHei", "PMingLiU" };
                    }
                    else
                    {
                        s = S("1-{0} = \u9ED1\u5C4F   0 = \u5168\u90E8   Esc = \u53D6\u6D88",
                              "Ctrl+1-{0} = \u9009\u62E9   Enter = \u9ED1\u5C4F\u6240\u9009",
                              "\u5168\u90E8\u663E\u793A\u5668", "\u9ED1\u5C4F\u6240\u9009\u663E\u793A\u5668");
                        s.Fonts = new string[] { "Microsoft YaHei UI", "Microsoft YaHei", "SimSun" };
                    }
                    return s;
                }
                case "ja":
                    s = S("1-{0} = \u753B\u9762\u3092\u6697\u304F   0 = \u3059\u3079\u3066   Esc = \u30AD\u30E3\u30F3\u30BB\u30EB",
                          "Ctrl+1-{0} = \u9078\u629E   Enter = \u9078\u629E\u3057\u305F\u753B\u9762\u3092\u6697\u304F",
                          "\u3059\u3079\u3066\u306E\u30E2\u30CB\u30BF\u30FC", "\u9078\u629E\u3057\u305F\u753B\u9762\u3092\u6697\u304F");
                    s.Fonts = new string[] { "Yu Gothic UI", "Meiryo UI", "MS UI Gothic" };
                    return s;
                case "ko":
                    s = S("1-{0} = \uD654\uBA74 \uB044\uAE30   0 = \uBAA8\uB450   Esc = \uCDE8\uC18C",
                          "Ctrl+1-{0} = \uC120\uD0DD   Enter = \uC120\uD0DD\uD55C \uD654\uBA74 \uB044\uAE30",
                          "\uBAA8\uB4E0 \uBAA8\uB2C8\uD130", "\uC120\uD0DD\uD55C \uD654\uBA74 \uB044\uAE30");
                    s.Fonts = new string[] { "Malgun Gothic", "Gulim" };
                    return s;
                case "th":
                    s = S("1-{0} = \u0E1B\u0E34\u0E14\u0E2B\u0E19\u0E49\u0E32\u0E08\u0E2D   0 = \u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14   Esc = \u0E22\u0E01\u0E40\u0E25\u0E34\u0E01",
                          "Ctrl+1-{0} = \u0E40\u0E25\u0E37\u0E2D\u0E01   Enter = \u0E1B\u0E34\u0E14\u0E08\u0E2D\u0E17\u0E35\u0E48\u0E40\u0E25\u0E37\u0E2D\u0E01",
                          "\u0E08\u0E2D\u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14", "\u0E1B\u0E34\u0E14\u0E08\u0E2D\u0E17\u0E35\u0E48\u0E40\u0E25\u0E37\u0E2D\u0E01");
                    s.Fonts = new string[] { "Leelawadee UI", "Tahoma" };
                    return s;
                case "hi":
                    s = S("1-{0} = \u0938\u094D\u0915\u094D\u0930\u0940\u0928 \u0915\u093E\u0932\u0940   0 = \u0938\u092D\u0940   Esc = \u0930\u0926\u094D\u0926 \u0915\u0930\u0947\u0902",
                          "Ctrl+1-{0} = \u091A\u0941\u0928\u0947\u0902   Enter = \u091A\u0941\u0928\u0947 \u0939\u0941\u090F \u0915\u093E\u0932\u0947 \u0915\u0930\u0947\u0902",
                          "\u0938\u092D\u0940 \u092E\u0949\u0928\u093F\u091F\u0930", "\u091A\u0941\u0928\u0947 \u0939\u0941\u090F \u0915\u093E\u0932\u0947 \u0915\u0930\u0947\u0902");
                    s.Fonts = new string[] { "Nirmala UI", "Mangal" };
                    return s;
                case "ar":
                    s = S("1-{0} = \u0625\u0637\u0641\u0627\u0621 \u0627\u0644\u0634\u0627\u0634\u0629   0 = \u0627\u0644\u0643\u0644   Esc = \u0625\u0644\u063A\u0627\u0621",
                          "Ctrl+1-{0} = \u062A\u062D\u062F\u064A\u062F   Enter = \u0625\u0637\u0641\u0627\u0621 \u0627\u0644\u0645\u062D\u062F\u062F",
                          "\u0643\u0644 \u0627\u0644\u0634\u0627\u0634\u0627\u062A", "\u0625\u0637\u0641\u0627\u0621 \u0627\u0644\u0634\u0627\u0634\u0627\u062A \u0627\u0644\u0645\u062D\u062F\u062F\u0629");
                    s.Rtl = true;
                    return s;
                case "fa":
                    s = S("1-{0} = \u062E\u0627\u0645\u0648\u0634 \u06A9\u0631\u062F\u0646   0 = \u0647\u0645\u0647   Esc = \u0644\u063A\u0648",
                          "Ctrl+1-{0} = \u0627\u0646\u062A\u062E\u0627\u0628   Enter = \u062E\u0627\u0645\u0648\u0634 \u06A9\u0631\u062F\u0646 \u0627\u0646\u062A\u062E\u0627\u0628\u200C\u0634\u062F\u0647\u200C\u0647\u0627",
                          "\u0647\u0645\u0647 \u0646\u0645\u0627\u06CC\u0634\u06AF\u0631\u0647\u0627", "\u062E\u0627\u0645\u0648\u0634 \u06A9\u0631\u062F\u0646 \u0627\u0646\u062A\u062E\u0627\u0628\u200C\u0634\u062F\u0647\u200C\u0647\u0627");
                    s.Rtl = true;
                    return s;
                case "he":
                    s = S("1-{0} = \u05D4\u05D7\u05E9\u05DB\u05D4   0 = \u05D4\u05DB\u05D5\u05DC   Esc = \u05D1\u05D9\u05D8\u05D5\u05DC",
                          "Ctrl+1-{0} = \u05D1\u05D7\u05D9\u05E8\u05D4   Enter = \u05D4\u05D7\u05E9\u05DB\u05EA \u05D4\u05E0\u05D1\u05D7\u05E8\u05D9\u05DD",
                          "\u05DB\u05DC \u05D4\u05DE\u05E1\u05DB\u05D9\u05DD", "\u05D4\u05D7\u05E9\u05DB\u05EA \u05D4\u05DE\u05E1\u05DB\u05D9\u05DD \u05D4\u05E0\u05D1\u05D7\u05E8\u05D9\u05DD");
                    s.Rtl = true;
                    return s;
                default:
                    return S("1-{0} = black out   0 = all   Esc = cancel",
                             "Ctrl+1-{0} = tick   Enter = black out ticked",
                             "All monitors", "Black out ticked");
            }
        }
    }
}
