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
AAABAAgAEBAAAAAAIAA+AgAAhgAAABQUAAAAACAAsAIAAMQCAAAYGAAAAAAgAG8D
AAB0BQAAICAAAAAAIAAqBAAA4wgAACgoAAAAACAAnwUAAA0NAAAwMAAAAAAgAGsG
AACsEgAAQEAAAAAAIABbCAAAFxkAAAAAAAAAACAAMB4AAHIhAACJUE5HDQoaCgAA
AA1JSERSAAAAEAAAABAIBgAAAB/z/2EAAAIFSURBVHhepVO/ixpBFH7zwzVroXED
V6ydIBaBoHAgNopFUthYSRCCfbAKKba+v8AydSqLYLNgZRXstBPt5ApBC9fdQvQ8
9XYmvElGzJnmyMBj4P345nvft0sAgBBCJCEEXnqEEFRP4Z14IcAjADzi4E2j0fhR
KpXeHY9HZEKfAyE7KaVKSyllNBqF6XQadLvdT5wxdttsNkuDwQBGoxEwxpDaGQMH
wzAEzrkGgEQiAY7jvJ5MJh8xe5JSin6/jwD/FCKVSsFisTiDEkLCVqtFTdN8QLpE
Sknj8ThhjBHDMNTNOVd3Pp8nxWIRgUkkElG5ZDKJwlOcO++LtJHq8/B9H3K5HNi2
fe65XPFKMH1wdxRvPp+D67pQq9UgnU6r8qXlShndTClVoRXXzcPhUIWuPwfAvcPd
bieFEOSCHu6tGaItWFegm80mRLcwOOf8yfM81m63ldKY1Kz0AKWU6ldRo1gsxrBv
vV5LfOVVpVK5KxQKt0IIwTl/IIQc9vv9TRAEZQSzLOunaZorAGCn0yluGAYdj8ee
67pfr3xnjH3IZDJvhRBpSulnBBBCfKOU3vu+H3ie9/3qky+Xy1xKyWzbfuM4jkRq
s9nsr1itVrLT6UjLst6j//V63VCGXNiGHwevVqt32Ww2dzgcsKRcIoQ8GYYBy+Uy
6PV6X7bb7frP3O8f5H/OL/FcBEZdvyqrAAAAAElFTkSuQmCCiVBORw0KGgoAAAAN
SUhEUgAAABQAAAAUCAYAAACNiR0NAAACd0lEQVR4Xq1Uv4saQRR+M+NyivgbFItU
CrkuFklAWy0kpFXBOgTsBWuLtDYiwpkiYREE06T1/1AuAYkHIiYoKHEJrs5OeOOO
Uc9L5MgHw+7Mzvv2zffeNwR2oLlcjtjvj0a32+WPDn4IMqtgMPgyFou9c7vdlHNO
KKUX/ciyLKCUWpvNho1Go4+TyeQDEnqKxWK/XC4/MQzjr0SEEEmCTwUhBCYErVYL
Go1GEr+Ems3m13g87svlcoIxRjDoHNbrNbhcLkkqhacUOOfQbreF0+l0pNPpVw4A
EJxzvlqt2GKxEAA7Gc4hkUiAaZowGAyOPhuGIeyst0osqRsuMsbkUw21jscqFAow
Ho/lGg61V+3BZDDDIz1QExwKSIzzcDgMkUhEkhwe+XCvlOFf5cQAJB0OhzCdTqFS
qUAsFgOfz3dUHIWLCBGbzQZqtZokzmaz4Pf772WH2B9Z6Xegx5EUuD6bzWR7KGia
ttdaQREKzABbAMelwBiVvdiJKZAQK8yi0ShPJpP3+pDs+kFJY9mBuwJQKgsUjUaF
aZoOxpiGhGav1zNSqVRQ1/WzTjioKj11iSpavV4XlNI72cRer/cFevnq6kp6mTHG
CSG/7Ka/BoCntgxfGGO3dvNr2+3WiV4mhFij0ehmOp1+esgVGgA8B4BtKBR663a7
3yChYRjv5/P5jV3MIQD8ONF773J5H2YyGTqZTHi/3/9cKpVeK9EBQJmb4hE9Hg90
Op3vuq5fLxaLn/l8XvLifbgXGyeBQMCqVqtHwtsWRO2kfspJhBCxXC7xRxgr45H0
9Mg4x/IHAOCZw+HAoh7tQSJc45zfAcA3m+OPV/83fgNHyDciSPqBMgAAAABJRU5E
rkJggolQTkcNChoKAAAADUlIRFIAAAAYAAAAGAgGAAAA4Hc9+AAAAzZJREFUeF69
VTFIW0EY/u/dSy4JJtEOglEhdHET0UEcJFC7KipkqJDFQQjdOojg4FgoHdxrOwnF
CC4dxCGFQAa1i0pwUCgFEQkq5KlJ817y7sp/vIsvajRR6AfHu3v33/ff/93/3xG4
BY3H467hy7C+vm4jA3FoNADghKjhyyCEqBHUGAOBwFCpVAoDAM4+15Nk9vl83DTN
DDoiQgjS29v7YWho6PPo6ChYlgWahgG1DiSklML+/j5sb29/7+npmSXhcLgjGo3+
WVlZCUUiker19bX2lAMlpVsKBI49Hg8wxkQymaTpdPqtbhgG8Xq9Znt7OyQSCbqz
s0NwF7Ytz+hB4Bw2r9dbm1drBgcHYWNjQ/j9fl4ul3Xd8YxSQalUgmKx+KQ2wWAQ
+vv7YXd3954tcmCEtm2jzqJObF3X5aT6Yt/dcJc4npmZAb/fL/vqn3utTE8nI+sc
YBSNGgJlYYzBwMAAXFxc1BG517nRUrrgrqrVKhQKBRgfH5ekOL572M9yIHPacbC2
tgZ9fX2wuLgIIyMjgAnSyElLEXDOpZO9vT1YWFiA4+NjKRnWTqNbQGZRK1CR5PN5
SKVSdWn6EGoOcCEWmGqP6Ypw22FkOFYcbkgHhBCOBjc3N9IYWzNwF6NagxxOlEgi
9EgkQizLCpTLZXt5eZmfn58TtRs3OOeUOEILIYSmaXWljlNIHAqFsDaEZVkexpiH
zM3NeTY3N79OT08npqamGl527siUPHehLrtsNgurq6s5n883Jq/lWCymHx0dJW3b
fuVkivxPKa1omoZ9wRibpZS+dgrut2ma35xrXVQqFY8jtXoI7M7Ozi+5XC7f9L3f
1dWVZoy9QSLTNH+enZ2NNXFOtSeMxGIxigtOT09pd3e3fXl5+WliYmI2HA7blUqF
cs79QghpQwixKaV/8RWklGpbW1vZg4ODd9FotIzzbW1tIpPJ4BndPm0KS0tLsviG
h4d/nZyciGKxKAzDEFdXV/Kr+jhWbXJyEok6nByoU+VeoR0eHkoDwzA+zs/Pvw8G
g7xarWoqgxQwk3Rd54ZhaLlc7gcAFDC5MKompPs/0FKpFEXdH2toE4/H5dk8hH9/
K8uXnVd1SQAAAABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAAAgAAAAIAgGAAAA
c3p69AAAA/FJREFUeF7NV01IG1EQnn27m6AJtFEQxVVRGi9iFaWCIFrwED150ZPV
S2kv0pP15CkXqdBee7H00OKh6kUQPEn1koOikIsYaQ45+IdaS4yGze6+V+aRl65R
sxt/oB+sGzdvZ775Zua9CcB/BnloaEgGgMe+pJvivvHhI4L7u+JU07QXBwcH/kd0
CoFAwBobG4uEw2ET/SMBeW5uDiYmJj5rmva2rq4OTBO/e3goigKnp6ewu7sbKSsr
G9jc3PzNFaiurn7V3Nz8fWpqyqypqSGEEJA4t4eFZVlweXlpTU9Pq4uLi1/29vbe
KOgilUo19vT00GAwyCKRCDk8POSeGWOuGSBhvPCd/PdEMD6fD7q7u1l/fz9dWlp6
hsY5AUmSMoZhEK/XSxcWFmBmZsa142LQ0tICq6urkMlkCPrEd0nWQE5vj8cDmAJx
x89OlyzLPMqmpibwer3X1quqyp+VlJRwd1lFuE+ugB0oH6U0dzkBDWNuh4eHwTAM
2N7e5g7QhoD43/5MQChwJ6BzNIqd09fXBxsbG0XVjT0Fd4IoLpQeU5YnsSvcSwEB
Xdd55L29vfwRpgTVcQN3q26ByGk0GoWjoyPo6OjgtVBaWsq/E8VXCNeKsBhg1Bjp
yckJzM7OwsjICAwMDEBnZyckEgnecltbW49HAIGRYi2sr69DPB6H1tZW8Pv9EIvF
YGdnh6/BNr0N91JAAJVAErjPr6ysFCPiwxBACBKi+MR+4oRrCmAk9p2vWNjPAUEG
76Je8iEI5E6dTCbD84r3h4LolnQ6nVMLRcM/nABjzKOqKtV1nQ0ODkJXV5d94b1h
Pw1xu/Z4PBR95gj4/f7dtbU1EgqFaFtbG3U5D1zZQxhjTJKkgud3dh6gy8vLqmVZ
v5DAnSci0X72AnQaYm6diARumgkVRcFI+dEpyzKxLIsGAoEWn8/3kVKKEaNisq7r
34+Pj7/JsixbGGoWpmnmPiNumgkF0ElBCQUaGxufq6oapciAMaooimIYxvtYLPap
iILh/vIHP/xdAPPz89De3k4aGhpoNBrtlCQpXF5eTiilIu9PKaXPsy2HuUc7CUJI
AtUihFjJZJKk0+lZTdO+plIpCW0hObSNqolgC02e6IzW1tb+HB8ffxkKheDi4iLX
01h09miRhJgJcSrCbXlycjKVTCZrEonEn2warynsuBUzxkqqqqqgsrKSnp+f84mZ
V29exQk+eMfZAI9oRVHUs7OzgieuowL19fWvKyoqPgSDQck0zRyB24DdgX2+v79P
4vH4j9HR0XfhcBgl/zej2eB2+H+SHWBRQjfviHVnTkXpxhivBacez6sHsf06dpYb
AmLDugsc2/ovOSfRA3D06KoAAAAASUVORK5CYIKJUE5HDQoaCgAAAA1JSERSAAAA
KAAAACgIBgAAAIz+uG0AAAVmSURBVHhe7VjNTxtHFH/74WCwzSIq0/IhR5FJHEQQ
JNBCLvhQ4GDlkig+RTlVHIhKQeIPQMo1kVpVHELUe6Q4qrgg5bqHtCQpQpECGPNh
BxEOplbBu3ZXeL1TvcFjOWQNu2D3UPUnrVeenXnvN++9efNmAP7H+cCZDOfD4TAX
iUQgHA6fT7pFMF34BgADAIjZUCTLW5RZbRR5fGbBzs7ODlVVv6o2AzO43W71/fv3
f3AchxZEbgR/6DM0NOTZ2Nh44nK5wvX19YJhoKX/PfA8D6qqgqIov0uSNPru3buV
6elpjgsGg6Isy7rP5/upt7d3YnJy0pAkCXRdB44zC9HqAAlqmkaePXsmzM3NLfX3
9w9EIhGdWs/r9bq8Xu/W7Oxs4+XLlzlN0/iamprqMCmDw8ND9kUfHR0VFxYWvkmn
029F9PPe3p7D7/fXuN1ugRCCs4C5uTkQBAHy+fy5iKJlTgoXpuP27dtw79491Mc3
NTWRTCbjQcVIEEEMwzDQrWi5eDwOr1+/Phcxu+jp6aG6MQ51Xec4jqOWYQQR2AiE
ENoRZyaKIo1FO8DxTA6+u7u7YWVlBXK5nKkYpgN1srGF8XQBlBIsAjuia7GjXRcz
cg6HA6ampmBzcxOWlpZou5mrmQ7UaYaKJ2ZG8M6dOxAIBGB+fp4qL0fgNFSUILNS
Q0MDDA4OQjKZLOtaq6g4QURzczONqdraWmhsbKTEz5pTK0qQIZvNUsu53W4YGRkp
Bj+mHHzskK0oQVwEqPzjx4+wu7tLM8DNmzepu3Gx4Xd87MRjRQkWchUl9vz5c5qq
Lly4APfv34fx8XG4fv063LhxA9ra2iy7veIEmRWj0Sg8evQItre3advAwACMjY1B
V1cXZDIZq2vEPA+eFyzhrq6uwsOHD+HixYvgdDqp29PptC3xpom6EkCSbB9OJBJF
kdhmJy9WjSCC7RxICoHE7NaZVSXIYJdUKUwJYqpgOYvNvlo4LTeWEqS7NZLD4hFn
XVJEVg1MB77ZPl7gQflQgpIkcYZhCDibg4MDuHv3Lk2wpQOqBaYDc+P+/j7dHjFc
BUEQMZ8iQb6np+fvDx8+pKLRaF0oFCLXrl0T+vr67HAqd3gxr6FMoGka1oZkbW3N
WF5eFn0+3+76+jqIwWCQl2VZu3Tp0uOZmZkZRVGgqamJ7qVW98xyWxetgC0Ax2P9
mEwmuRcvXvCKokQSicRqOBwWmAAezyLt7e3f53K5MVEUvyTkqKI9AUfnVo7DHFJf
OL6WAq2XJoTg+ZX2PVEYxxFd11VBEH4NBALTL1++VGgsHh9ECBFu3bpVr6oqyefz
n3wXBEFgbfgWBAGFSoqivOV5vgEnWQhwjOl9j8fztSiKB6wv01VXV5fPZrPF/ygH
vwUCgcOnT59my6YZatKjw8pfFjxDwfP8XmdnZ77Um4U0lX/z5s2GnRwoyzLlEIlE
ivczZm483kb/o3X8fv94KpX6ouAu2s5xnNPlcv3A87yzdFKGYWiZTOZnQohWaKdW
kiRJ93q9TxYXF/8s3AUdd/0n/0+LM4QAAPn29vbHra2tU8PDw58tnnIHKyy3juPV
q1ewvr7+W0tLy7eyLONp/cQ7FitbHS4EvDMZCIVC+sTERD6VSmE4FnUbhmEqh+f5
4pkVXe3xeAjWhA8ePOjOZrMuAEDrnriArBCkcDgc/M7OjqiqqoFXI8dK93JWoFUC
q15EUTS2trbw9kLDhWIlzq24GJUYV65c+c7pdP7S0dFx5v0Zia6treHtwY+xWGyq
kCdPdLEVgkVcvXq1Nx6PS7quW94hPkkZoojFqxqLxd5asZ5dVPJ4YMswdoD317g6
zvSUjP3v4B92M3sSfHgVNQAAAABJRU5ErkJggolQTkcNChoKAAAADUlIRFIAAAAw
AAAAMAgGAAAAVwL5hwAABjJJREFUeF7tWU9oE1kY/2Yymfxp2tC0rJQWbK1lVRpI
bVFRS8SDsMuieEhhoQte1NYte6gHDy6KuFvwuLguyB6khT0suSy6h0KXskFlYa1S
mnpIoVtbLcUW26ZJZ/Jn5s3yPfOyMZukM00nevAHk5kkM9/7fu99/943AB/xEWWB
K/A07/f7+bKkmoRQKKQBgFpK/AepeB7emfTcL6g86erq+jSZTH4my7IbH9Q0rdAq
VQwcx+Gsg9VqVVwu1/iTJ0/+yh2cKUeV93q952VZ/lEQBNHj8QAhBAVUTNlC0DQN
eJ6HWCwGm5ub4HA47j5//vxrnFvUmQsEApZgMKj6fD6/JEl/7tmzB/r7+xU8K4ry
QRCwWCwQjUbh3r178PjxY0EUxavhcHjI7/cLHH6EQiFl3759v9hsti/v3LmjtrW1
CcjYarW+19lnUFUVBEFAiyB9fX0wMzMz393dfWB4eDiFylMbkySpyefzcc3Nzdyb
N2/os2trax8EAZvNRgnU1tZyx44d48LhcH06nXYAQEJgGmqapqC9I9vq6mp4+PAh
IFu0P/SFnQSOg7a9FVBpNOMLFy7A4OAgvc5AtVqtVECWAMB/EQkHSKfTsLGxsdUY
FYEsy/m+mI0sReM+ksADHYhdl3tmaG1tpf61lTx2D1pBMZRMXLjMO3EwOJ1OGBgY
oARYhNMjvxQqknmZzff29oLP54Px8fGs4uXCdAIsCOzduxdOnDgBU1NTNFDodeSt
YDoBhqNHj5qSFE0nwMJlfX09JJNJaGxsBFEUKa+dKFNMJ8CUlCSJmk5dXR0cPnyY
EmMRrhxUjMCzZ89oYkokEtDT0wO7d++mkQiJlLMSphNgDosEIpEIuFwuqvDly5ep
U2NoZWaGFYBR5GZi04AK42wPDw/DpUuXoKmpiX4/d+4cnDlzBrD2wqwfCoVolELo
KTXySwnTwPYVi4uLcPPmTTh16hQcPHiQzjiu0PLyMoyOjsLCwoLh8FqRFWAziiuB
PnD//n148OABVFVV0ciEdReLSnpnnqFiBHJJIBFclXg8Tn/HZMdKCqOoKAFGgs0y
iz7llOsVJ5ALo+ZSCKaHUbNRdAVwedE2S9XiZoONXyrR5RLQmCOxuI22WY59lotU
KkVF4JmRyJhddj+aS8CCqR7rE4wOXq8XRkZGDMflnQQruTHxYaLDsJvplPDpdJpu
K5EAvbDb7bG5uTmysbGhsXR/8uTJndRn28BcgZkbJ3d6epoIgiCn3yYPDhu5VLDT
6fz19evX/O3bt0ksFlOdTqeqKIpqFIqiEJRd6MD/tiFPFUURuxDqyMhI6unTp3x1
dfXvwWAw7vf7LbmtRb69vf2nRCJxfteuXdDS0kLTvFGUSkhsE28UOPMrKyswOzuL
PaK/rVbrF5OTk9i8yjZukQh1jI6Ojq82NzfPSpJUw731HL3NUSqD5/lmnudbMCJk
nqfRAa8JIXOEkBcZmVs3ht6CBhdRFJWampoxWZbvRiKRGJORr1yWiFEwh/N6vVd5
nv9OURRslNEggU0zQRAEQsi34XD4+x3YD2f1zE9kGvZKseGLJUqRw4L35BO8du0a
laVpmlCiVUKfY/cicmI8+iP+v9W470yyXvNgyD58/Pjx2kePHqEZUBkul8sSj8fV
1tbWKzab7UqhFUgmk7dmZ2dvsXuZiXi9Xm5qamo98y7AkBUYIUD94ciRI7bV1dWf
OY773O1255o6HVjTNAfHcfb8OidjNgmO42Rmv5nev4Z5J5VKRdxud+/ExMTc9evX
uRs3buhqyOomwNrw7e3t3xBCfrh48SLdmOBmPb/cKLTPLfYbdigwugwNDcH6+vpv
kUjkLACgCesKgYarUUmSPmloaFBOnz6tEUKEIp2FYhPzv8iDobq7u1vdv38/jI2N
eZhZ6Q0ihgnY7fZULBYTpqenU4cOHdKwc1yg4NOlAK4Kli+vXr0iL1++FB0Ohy6z
yYVuE2LO2tXV1RSNRkc9Hs+Btra2sl5DMQJLS0u4H45WVVUFJicn/zDFBzKgjtrZ
2eleW1vrnJ+f1zXTpaCqqtbY2Mg3NDS8mJiY+MdgktsWjKyaURjeYG1XGXy7aXiw
QggGgxAIBPBMX5saZfwR7xv/Av0Otdvc9wrIAAAAAElFTkSuQmCCiVBORw0KGgoA
AAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAIIklEQVR4Xu1aXWhU2xVe++xz5k9j
ftSAmvgQojGTIA1yL0qIoxZaLj4pTp78uVIKfVJvKxWl1xjEhwu+XKVQoVgsfekd
KgjixfZBkgcfvIYkFz2ZjhULomCuxkTjZE5y9jnl284eJuOYTOYnmdT5YMjM5Mw+
Z337W2uvtfciqqCCCir4hMHmsJ2HQqG5/r9sUF9f70YiEYeI3FweGkb/XxieBVrm
d5mG4rNkqb29fQfnfA9jTMdn13WXHSmMMWmLEGLQ4/F8PzAwMEMkSYAaJNKNksYH
g8E6TdP+RkRfTE1N4ce5qKZswRijQCBAmqY9tCzraCwW+yGdBEWAlP22bduqLMv6
l+u6n1mWJbq6utxNmzYtWxI45zQ6Okp37tyheDyu+3y+MSHEz03THE5OviPlTUSc
iOxEIvEVY+wzXdenz5075+ns7JQMLnd0d3dTb2/vzJMnT+oMw/iWiEJK/amA19DQ
4KupqflxcnKy6fjx43T48GHtxYsXkgC4gevmFEDLClAAnruuro6Gh4fpxIkTjqZp
wuPx/GxoaMjs6enRlALchoYG//j4+Nra2lqts7PTHR8fh9/IQTDAclTC5OQkzczM
EGxpbW2lLVu20IMHDwzDMBqIyDRN832EB3Rddx3HATtkGIZkDsYnEgm6cuUKWZYl
SVgOSlDPuW/fPmpqaiIEc3zn8/nIcRzYitXgvd0ZmmUwUBkJBYCAixcvlpW0c0VH
R4ec+Xg8Ln+i7Epf0jMJ+ABgrra2lt6+fbuoCgD509PT8i9eCwGux0wrJc+FeQkA
EARt214UAlSswf1APEh49+7dQuxPEZCLuy6M2hJD+S4efP/+/RQOhyX5pQzAZUOA
MhJB+NixYzKA3bx5U8agT4YAzDxmfefOnXT//n16/vy5NB7+XCqUhQJU0GppaaE9
e/bIgPv48WNp80ID4EJRFgQo7N69O/V+sYqwJSdASdzr9dLGjRtl1FcV3GJgyQlQ
0HVdkgAgfW1vb0+5RilRNgQg0EH28Hmk3Y2NjbR58+ZUSl4qLDkBiPyQPJY7VJ9Q
gkrHDx48KDczQAzqkszlsBjL45ITAKgE6O7duzJ9BaCC9evXE0rz6urqVEmOa5Xh
uWR686EsCFAquHfvHspVWrlypXQJFDHNzc105swZ6urqopqampQ6AKTKhaogp1qg
1FAEQOpXr16lU6dO0Zo1a2QNgNeqVavo6NGjNDY2Rk+fPpXBEkq5desWDQ0NFRQs
y0IBgCLh5cuXdP78eRocHCS/3y/lj/QY5Kxdu5a2b99Oq1evpuvXr8trgEIyxbJQ
gIIi4c2bN3Tp0iVZy2/dupXWrVsnpf769WsaGRmRrqKuLTQOlBUB6UoAYCxe2VCs
3amyI0CRAKg6QM2yCniQfKEzr1CWBChk+naxjE5H2QTBpUKFgKVivlzwyROQUxBU
W9PFWnpKDbV65JImZyUgPdriPdLRQrKtxYZ6VrWVn55oZWIWAS6OTBhLMYj0c8WK
FXTt2jU52HKBUmowGJQFlVKCOixVjRNAigDbtpmu6xyzjUNF5ODYmUHREQqFcpJT
uQFngkoFsAXFFPYbhBBoB0gRgHNvzev1vtF1/T+Tk5MdN27ccE+fPs1fvXolVTAx
MVFutuUEtXdQX19PsCkWi7mBQODdzMzMvzEAGqdU9wMYEcFg8Etd1/8yNTU1fejQ
If3AgQMaanNVeCxHYOb7+/vdy5cvT1uW5XVd96+maR5JNoWI9PYPuSS2tbX9iXP+
a8x6Y2Ojg725Ih5P5dKBBkUW3I2hjvch+0ePHmkorRljP9i2/UU0Gn2dvMeszi9F
htvW1vYHTdN+Mz09vQEMFgtqr+9jy5NSWi7L13xQgRCBD+7NGPuHEOKkaZpjyfYY
SXK2BiDZLdbS0lIVCAQ6NE1LBYx8wRjjrusKy7K+1DTtsBBC4Lv08VzXdTjnmuM4
Q16v97eOg24WrShnYrZtx4aHh58l75dqBZy1CqTBDYfDPBKJvCWi/nyNzoZgMLg9
eRAil9sMAuR3QoifBgYG7hTzvkmA8A+6RbMmQpFIBM2BeEINh5XzYXR0lD179uyj
SgkEAno8HkcisWK+sYjI09zc7E0kEprP5/uoAqqrq52mpqacFBKJRCD3rA2PxeiB
myWpudDW1vZ7zvk3NpKOZAeqAlyEc86FEP80TfOXORAFzOr6zAeFEpCKFx6P51dC
iOrkef6scaUzOw58fBfnPIT3yYef5QWMMeY4zn+FENfSA5UCMjhN01y/3+9YlvVd
NBqNZbtuISiEALmkBYPBGk3TvhdCfI4sq6qqSubi6T6uoju+n6+mwO8QuTOBMVTT
FrJVwzBe2bb9i2g0OtjT08N6e3tzcodM5E1AKBTS+/r67Pb29t8R0cVAIGCdPXuW
oy1NnfBmApE9y8x/EAzhCR8jACdGFy5csKPRqI9zfuvhw4d7VVKzkJlXyKkcnguc
8+qJiQmnu7ub79ixQ8e+PlRQADApWZ8LCRnS2iNHjrCTJ0+6uq4HkvfJO3EqmADG
mEARidMaFB5InEqxeQmAAKgLByWIF+lt7/miYAKQ0/j9ftbf3y/27t3L0FabWYcX
E7D79u3bkDvc6f1JagHIm4Bdu3Y5fX19iNp/NwzjWCwWq0V314YNG0q2d4DgiP4h
0zQ5cnvbtv8I28PhMItEInnRkHcQTEKuw62trR2GYXwdj8dXJRIJqLPQcbMCGzbo
aa6qqnJs2/7zyMjId8XIBQpFSYzNEWWzqYuUGYu3WuZK/Rf3KrhIq6CCCir4H8fN
yvQ206IaAAAAAElFTkSuQmCCiVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAYAAABc
cqhmAAAd90lEQVR4Xu2dC2xc1ZnHz7l3xrHjvBzygDQJLY+QGdtNl1ARyC4mARJB
Ka9iVO2KiC2Kym4r0S1QCbXdJC2iUEFooVXbVICQyhbFaboVrNhtwxazFAjEkDT2
xCbGqSDQJjwcOw9j+957Vv+Te8z4MeM7L8+N7/8nTezY47n3zp3v/33nO9/5jhCE
EEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEII
IYQQQgghhBBCCCGEEEIIIYSQIiCL8Br5Us5jExI2VNhOqJjA2O2GhoYYvgohrGK+
OCGTgCEbaWxshI1MiIMs9UFkY2Oj1dTU5I68QWedddbM6upqy7Is5Xleqc+DkFCC
zz9ObM+ePUdGniCEoKmpCb/3SnXypTI82dDQYDc3Nzv+idu1tbXnCyEuVkpdIoQ4
TSlV60cDhEQaKbUZdgohupVSL0spX3Bd97WOjo6j+EUphaAUAoDwRXv8urq6+Uqp
f1FK3SSlTFiWJZQ6OdQxXwkhwoiA/grb8DzvoJTyWdd1H25vb29NE4JR0XQhFFUA
MMaH10d4X1VV9W9Kqdts257veR4uCuDkpa94zAMQ8gme7xSVlNLCAw7T87wBIcST
juPc39HR0eHnz+BFi5I0LJYA4HXw8Gpra9cKIR62LGsJDN/zPAcXw8QfITmhHaaU
MmbbNuyoRyn13VQq9Yj/KrCpgnMDxRCAIeNPJpMbLMva6IcwMPwJy2YSMkkZKQRb
MaxOpVIf+U61IBEoVADSPf8W27bXO46jw/ygHt8fDhASSXLIhUEInHg8Hncc5zXb
ttfu3bu3u1ARKEgA/Oykm0gktsRiMRj/IEKW8eYwMbYxyQ7HcXJ5EwiZVMRiMW0P
ftQ87rUppQZjsVgcswSe513Z3t6OSADklROAseYFEn5NTU1OIpHYGI/H1w8ODsL4
49lezFzoiRMnxODgoL74WbNmiXg8ThEgkQIOEDmyI0eOiIGBAf3/qVOnaptw3cyJ
ftgYHG0sFvu8EOIpIcQVxhHn8wbmFQGkef7LbNv+g+d5OHjG8T4uDo9jx47pC/zs
Zz8rzj//fHHuueeKRYsW6QvHm8HhAIkC8Pb4rMPQDx48KA4cOCB2794tWlpaRG9v
r5g2bZp2lrCJTKRFAhtTqdSmfEUgHwHQ4/7ly5dP7+vra7Es62zXdT0/0z8KXAi8
fX9/v1izZo247rrrRCKREJWVlfoNwO+yXSghk5mKigrhZ/m1EOzYsUNs3bpV20t1
dXW2aMBUCHq2bV+0d+/elg0bNlibNm0afxyRRs4CkOb9N8ZisQ2O4yDbP+ZQAhd2
/PhxMXfuXPHNb35TrFy5UqsfhgDG49PrkygDezARAZwiBGH//v1i8+bNOiqYMWNG
RhHANKFt27brus379u27NJ+EYK4CoJ+/ZMmS02Kx2D4p5WyllJkJGAaMH+FMXV2d
uOeee8S8efPE0aO6slFHBYSQ4ZhEoBkSP/TQQ2L79u2ipqYmWyTgWpZlK6VWt7W1
/THXoUBOloj6fmQbY7HY12zbnuN5HsKQUSICA4fnh/Hff//9+gJ6enr0z2n8hIwN
omE4zr6+Pj079q1vfUvccMMN2pHi52NhphE9z/subNFfPBSYnCOAc845pyIej7di
7A8BGDn2x0Xg5JHd//nPf66NHxeU6QIIIaMxwwJEA3feeafYuXOnTg5mmCGAI0Yk
UN/a2tqey1AgcASABAO8f2VlZb1lWWf5Jzjq7yEASGDccccdOuzHeJ/GT0humGlC
TBHedddd2pGa6cKR+LmAGOoC8LuGhobAdh34ic8//7x+ruM4f68X8Z9c2DMMhPeY
6kO2/+KLL9Zjfkz7EUJyB/YEZ3rGGWeIdevW6e8zJM2lnz/AUnvR3NwcuCgosACY
F7Us61J/3DFq+ICfw+Cvv/56Tu0RUgRMPg1OdcGCBWNGARiG+xH555PJ5DR/OX6g
4X1gAfBLDaE0c8a6Lpwoxvr19fVi6dKl+nsm/AgpjPSc2qpVq8THH3+c0a6klNMr
KiqqcjliUAHQS32XLVs2E7OAY43/caIo6lm+fLmez2RxDyHFwVQNXnDBBZnK5uGY
PcuypvX39ydwVLTiC3L0QE8y+L37xqz3N+E/ynsxC8ACH0KKA2wJCUCUzc+cOTOb
faGRSE5Jt5wEwGdUgsGEKTi5xYsX60iAAkBIcTD2NXv2bC0CmWYDgJQycAIQ5KQW
2UAEgDJGzFvmsMZ5FIX8LSFhJ1/HCLvAqtlC7WskRRMAEHRNczYwi5Dvm0RI2EEh
T75Orhj2VVIBKBRcINZH5/sGERJ24MHD1P+iqBFAvpjwpru7W1xzzTW6gMh0DCJk
MmDW96M8vqGhIWt9/0QSCgEwmAgAC4kImYyELUEeKgEAJgfACIBMJkwEELb8VugE
wDRIAMwFkMlC+uc6TORTB0AImSRQAAiJMBQAQiIMBYCQCEMBICTCUAAIiTAUAEIi
DAWAlAW2iA8HFAAyYaAKzrSJQ8coPMw+eKQ8hK4SkExOTCms6RyVTCZ152hsjvns
s8+y9LtMUABISTGGD2+Pfe6wEg59I8877zyxZ88esWXLltCWyUYBCgApGcb4sTHM
2rVrxWWXXSZOO+00LQbvvPOOeOSRR7gtfJmhAJCiY1a8wdAR6t90003i05/+tG5p
jX3uMO5/6qmn9LJvIxKkPFAASFFJX8Z99dVXi+uuu06/vtkZevr06eLFF18Ur7/+
Oo0/BFAASNEw3hxtr9avXy/OP/98vVUcEn8YBkAcsGHM008/XbRjksLgNCApCunG
/41vfEMn+hDum6k/NMOsqqoSL7/8sjh8+DC9f0igAJCCMTvZwvPD+JcsWaKbu6bv
Cg2BQD/7F154oeDjkeJBASAFYRJ+1dXV4vbbb9fGP3JXaCQDsV1cZ2enePvtt4cE
g5QfCgApCJP0u/XWW0UikcjY7RbRwEsvvaTzAWHrixdlKAAkb8y4/6qrrtIbVyLs
R1PXkcD4MeXX0dGhf8Vej+GBAkDywhg/toK/4YYbRoX9BoT/2DIOof8HH3zAkt+Q
QQEgOWPCfnj7L3/5y1m9uqn97+rq0t+bxUAkHFAASM4YAbj88svFZz7zGT23n8mw
zXMx9UfCBwWA5IQxaJTzXnHFFbq8N5tXN1OEf/vb37JGCqQ8UABIThgBuOSSS8Sc
OXOy7lUPIA6IEHp6enI6DpkYKAAkJ5DUw+62K1as0MafzfubMf+JEyf0DAHgDEC4
oACQwBhjx1r+hQsXiv7+/kBz+umdgEi4oACQnMEiH4gBvfmpDwWABMIk86ZMmaLn
/scL/9OBUGDoQMIHBYAEwpTvzp8/X3f1cRwnUPgP40fOAAuFSPigAJBAGAE466yz
9MIeLO8dD/wNnocmIBANwHUA4YICQAJhxvto7ZVLOG9mAigA4YQCQAJhBGDWrFk5
regzAnD66acHOg6ZWCgAZFxM2I6xPML5XCIAMwxYvHixPk4uf0tKDwWABAKeHKv6
ampq9Lg+6Fgez8OMAdYMzJw5M6fogZQeCgAJTD7TeRAAzBhg6ID8AQgqHqT0UADI
hHHRRRfpY7GAKDxQAEhg8i3pRdUgVg3W1dXpBURsCxYeKAAkMAjlsbAnnxAef4sE
4oUXXshhQIigAJBxMR4bi38+/PBD3Qko1zDeRAGrVq3SHYQZBYQDCgAJhPH6+UYA
ZjZg7ty5YvXq1WwPFhIoACQQRgD+8pe/5L0SEFEAugN/4QtfEIsWLdLTiewRWF4o
ACQQJuSHAAwODuZluGZFIQqKbr755qHXyCenQIoDBYAEwgjAwYMHdXuvfPIAAB4f
wwg0FUE7cVQGMgooHxQAEghT048Q/q233tJePNdEoAEbhWDX4CuvvFJcfPHFeiiQ
vo8gmTgoACQwJlR//fXXi2KwKBG+5ZZbdIUgRaA8UABIYMxCntbWVvH+++8XFAWY
RUKIIrCj8JlnnkkRKAMUABIYMwxA+P7GG2/oxiCFrO7D2B8JRXQLuuuuu3SpsJkZ
YGJwYqAAkLzYsWOHzgcUOnaHCGAogKQidhi++uqrtahwG7GJgQJAcsJk7Q8dOiRe
fvll7b2DtAfLBkQAr4FKw8bGRnH77beLefPmDUUXnCUoHRQAkjOmjPd3v/ud6O7u
LigXYEDIj0dvb6/43Oc+J77zne/osmFEGGaYASEoxtAg30VNkxEKAMkZIwAw1t/+
9rc6CigkF5AODB5DCzQfWbdunRYCTBWafIOZeoQYGEHIJgpGWNKfn09fg8lKbLJe
GCktZijwwgsv6KKelStXiqNHjxacEwBmSAAhQMnw+vXr9ZBj165d4pVXXhHvvffe
mIIzUghg6EYw0msWsB4BOxshkWn2OowqFACSNyYSePLJJ/VcPhp/osqv0MQgMJ4b
eQEcB63IvvjFL4rLLrtM7zS8b98+0dnZqVcnfvDBB3oD0rGiEKw8xDJk9CFAX0L0
JMC5/vSnPx06Tr4FTZMBCgDJG5Oph9H/4he/EHfccYceDsBoi5W4M0KAfgKIMPC6
8N7oMYjj41hm81EMSdLBLkbYyATDiaqqKi1MqGD82c9+Jtra2vRrFWvocqpCASAF
YYYCb7/9tnjwwQeHRAAdgIoRCRiMEABMG8LwzXABogMvP/J4EAjUGWCGAREC8ggQ
Ksxe4LmFzl5MBpgEJAUDEYBBGRGAR4bHLZWBmSy+iTJwHIgCjpv+gAhBAPB8iMTj
jz9O4x8BBYAUBVPLb0TgyJEjYtq0aSUTgXRGZvpNxh/CBK+PIqNHH31U/OlPf6Ln
pwCQUmHKeCEC3/ve98Tu3bvFjBkz9OEmcqxtpvlwbMwe3HfffTT+DDACIEXF5ASQ
kPvxj38smpqahkJw/K6UQmAMH0k/hPwvvviiuPfee0VXV9fQ1CIZDpOApOjAyM2c
/DPPPKOXD994441i2bJl+ucYmxdr0Y+Z68frwvCR5UfXom3btulVi4DZ/sxQAEhJ
SK/YQ+HOww8/LJLJpFi7dq1YsmSJDs+RuMPDPNeIRqbKvpFFPXgexveY7sM0IYYe
zz33nC4WMgLDqr/sUABISUmPBlKplH5gHn/FihW6KGfBggXac8NQYcQwXHyfvv+g
qTfATAO8OYwe3+P56EvQ3t4uXn31Vf01fd1AKYcbkwUKACk56dEAvkdfQYTo27dv
141Azj77bHHOOefoSkJEBmYMb8TDtBTHFB+GD6gExLgelYAI9/Ezgwn3afzBoACQ
CcMYpZm2w/8PHDigH+gvAONF/QCKeswuxGYMj0IelPxiXh/DhnRMPUCpk4yTEQoA
mXDSF+mklwzDgLEACA94+UykVwVyjF8YFABSVkaG6pkSgekLdtIFhBQGBYCEirGW
75LSwUIgQiIMBYCQCEMBICTCUAAIiTAUAEIiDAWAkAhDASAkwlAACIkwFABCIgwF
gJAIQwEgJMJQAAiJMBQAQiIMBYCQCEMBICTCUAAIiTAUAEIiDAWAkAhDASAkwlAA
CIkwFABCIgwFgJAIQwEgJMJQAAiJMBQAQiIMBYCQCEMBICTCUAAIiTAUAEIiDAWA
kAhDASAkwlAACIkwsbBdu2VZ+iGlFEqpsJ0eIXmBzzTA5zpMhEoAYPDHjx8XnueF
6T0ipGDMZ9pxnFCJQCgEAKrouq6orq4WTzzxhH6TCJlMmIg2mUyKEydODEUE5SYU
AgDg/ePxuGhoaAiVQhJSTPr6+kIVBRRdAAoZ40AEjh49yrE/mbSY/Fa+FGJfY1FU
AYABFxq+m2QJIWQ4yCNgqFxMijINaML3I0eOiHfffVeH8szgE1IcYEuxWEz09PSI
d955p6j2lZMAuK6LOYwx/wahycDAgOjq6tInSwEgpDgYB/vee++J7u7urALgeV5O
Nh30yZiQl3Pnzu0VQuz3M5rDJulxkgjfd+/ezWk8QoqIEYDW1tZMMwhKSild1z0m
pdyPQzc1NQUqogkqAEA2Nzdjfu5D/9qGHQDjk6qqKtHS0iIOHDggKisrGQUQUgTg
WDF78Nxzz4mKiopMdoXo/GPXdbvHss9MBBaAhoYG89ydfiZylMIg9O/t7RU7duwQ
U6ZMYSRASIEg6Td16lSxa9cusX//fu1kRxbKKaU83yb3dnR0HPeH6cWNAObNm6df
UErZjJBESjlKPHCy06ZNE1u3btUnixNnVR8h+QE7s21b59Z++ctfZpsCxBAAB/k/
IYSX5qzHJXAE0NTUpOtzq6qqWlzXPYQxB+p3Rh4B4QpOePPmzdr4cQFMCBKSO3Co
s2bNElu2bMno/X2nbHmep2zb/m/83zjrIAQWABh7Y2Oj3dLS0iOlfMayLKmUGjUp
CaOH50cy8KGHHtIhC7SCkQAhwTD1NLNnz4bj1Q9E1mPVACD8hy16ntfueV4LgvSm
pqbAxQK5CADqmLXHtyzrAc/z+v1hwKgoACc6Y8YMsX37dvHDH/5QCwKSF/g5owFC
MgMbgcOcM2eO+M1vfiMeeOABnVDPgp4BkFLen0qlBhobG3Oy6ZzXJiIKgMIkEokn
YrHYOsdxHCnlmBWFCP+RFLzooovEnXfeKRYsWKBX+5kVUbjQYpc2EnIqAYdoHrAX
RMz9/f16zA/PD+PPtDQe3t+2bXj/zoGBgfrOzs5Bf1geKAEIci4F9qMAKM73Pc+7
Xko51T/oKDExkcDOnTvFV7/6VXHzzTeLNWvW6HENfodcAcSAUQGJIjBsGD2iY1TP
wjm+9NJL2viRREfYr8femftiIC8HG/52Z2dnv++cc1pLn3MEAEwUsHTp0q/F4/Gf
OI4zKKWMZ7qJJpMJZfvUpz4lLr30UrF8+XKxePFiUVNTk21uk5BJC/JiKO9FhR+K
fDDPD8MHGDZnq/tXSjmxWCzmum5TKpW6ydhkrm9WXgIAGhoaYigMSiQS2+Lx+JcG
BwezioAJ9+H1UdQA1UMksHDhQk4XkshhemCgth/lvegRAJswIX+2pDmS77Zt257n
HRBCXJBKpY7kGvob8hYAZBvxqK+vn+m67v/Ytv358SIB/UdS6qlCs7IJgoDvmQsg
UcKvpdGhPx6wCfxsvNkyGL9lWbZSqtt13TUdHR27/MKfnEL/YggAQMbRq6+vrxkh
AhiXjCsuTAKSqGMSgEFA2G/bdszzvG4p5dq2trbX8g39iyUAI0Xg17Ztr/Wn+1wp
pR3kwgghWfGUUioWiyHsR5Lgn2D8ZhheyHs3rpcOiI4E8NxEIrFRSvlty7KgVPrE
/XqBYh2LkKig7QfjfVyw53lPeZ739fb29g8L9fzFjACGXmvDhg1y06ZNXiKRuNCy
rO9LKa/wT1yHLydTALqE2DwIIScxc/fGadqo8POraFuVUvemUqlf+88dcriFUnSv
nK5MdXV1Vyil7lJKrcLYJX28gyKGQk8+4uRU8TUB8H4WBqx9KC+GZKBSaq9S6kdS
yl+hyi9tlV/gQp/xKLoApCmUdv74J5lMJqWUa5RS/6CUukBKOdN/jHd+JAPjZYsn
GiZ0C8PzvBNCCDz2YFWfZVm/b21t3WlsSAiBYUDO8/zjUWoLxElDBIYUa8WKFVUf
ffRRtW3bSUxnjHeC5BNOplOwBktNF0L8Sko5Hf8JMuNSQsxJ3SGlfAP31PO8on9Q
I0BnX19fb1dXV0/6taZV9xXN66dTagEYigiwRrm5uRkXwQ9HgSD7e/jw4UOWZc0O
gQBgNZrluu6Kffv2wWORwki3lWHOsxRMlACMJTpWY2NjKa5p0nL48GGJtd579uyp
sW37TcuyakIkAJfX1dU939bWZtfW1lLkc8Tv4QcHWRJPn4lyCADJH92EBYVXjuO8
FSYBUEqtbmtr+2OxpqfIxBC2TDIhZAKhABASYSgAhEQYCgAhEYYCQEiEoQAQEmEo
AIREGAoAIRGGAkBIhKEAEBJhKACERJicNwaJMGFYN6HPwXXdMJzLMLBUGcuSsWCp
zMuTDRO6qOZUhRFAdiQWt+CR1nfdrNgqx1e9PNR1XWwBFSr8lm8Ke0WE5L2ysWw6
JGIUWkLnSULEsA4sEIE333wTjTjQvaWs75tlWTMHBgbQfGNWWJYDK6WusSzrxcrK
Suvjjz8uS3swy7K016+qqup/5ZVX+tI+SyXppjMZKOsHOayYdsvJZLJCKXWlZVnX
CiEuVEqdUeZ9DPVyYPSGk1LOCJN3U0odE0IgMjHnWE6OSil3WZaFbez/689//vPh
UvTTmwxQAEajP8C1tbVrhRAPSilr/c6sobrfZRaiUYRtZyfTo9DzvMNKqXtSqdQj
/kmHQaBCAwVgOLqHYTKZ/HfLsjbiV+7JHRrDuLdB2O5dmJJuGBnpHA32p8C2W67r
bvU871/b29s/8m95mM63bHAWwCdts9ON8Xh8w8DAAHY2Ahkbl4bN65WZsgnSGNGQ
v/2E3lpbOY7jxOPxmxzHmS2EWOMPB9i2LExjyHJi2lglEonLbdv+ved5yGRnzCBj
oxZ86AYHQ5eMjyS4H3j4vfTHfA+UUgOxWKzCdd2NqVRqE1uXnaRsqh0i9HuwYsWK
yt7e3t2WZS1xXdfztzMbhvH4x44dE7FYTNTU1Azt6krKA+5JT0+P3l67urpa35cM
eyaYaVtEdsva2tr2bdiwwcJOVuU583AQ+SFAY2Oj1dTU5B47dmy1bdsw/jE3NcU4
Eh4fKYFrr71WrF69WixcuHAoGuBwYOIxW2wfPnxYvPbaa+isK44ePSqmTp06lghg
QwU3FovFHce5VQhx5/PPP1+0LbZOVSIvAAbXdW+MxbB7md59Y5Tnh/FPmzZN3H33
3WLlypXCcRwxMIDdmki5mT17tli2bJlYtWqVuPfee8W+ffvGFAFEdX50cPXy5cvv
9ouWIk3UhwDp4f8eKeW5/p6FwyokIQj9/f3ivvvuQ7JQvP/++zoioNcPB4gEEJnN
nDlT35vbbrtNdHd3i3g8PlaCEAI/qJT6u1QqlYr6MIClwEKo3t7eKqXUfP/jPEwU
kVzCmP+qq67Snh8fMIwzjQCkb+jI7z/Z3HIi3wvcCxg7cgGnn366+MpXvqKjswwC
DQGosG17Ae53KpWKtBOkAGDXRdtGggiZ/1HAu8DgMeZH2I8PGwknuE/Hjx9HQlfM
mzdPD9syRWn+TE/k4af5E0Z5Anx48CFCtn/RokXZvAoJAbhfEGkMBc4888zx7lek
Pb+BAhAAfLDo+U8dcK94v4JBASAkwlAACIkwFABCIgwFIABmSoucOrBGIxgUgE8Y
tYrETAFifvnQoUN6mils6/BJ2g1UStdtYCrwr3/963j3i8uB/WWRkcdvsjnmsl9k
k/v6+sSrr74qpkyZkmmhCQkBKPOtrKwU7e3t4uDBg6KioiKjYHuel3GZd5RgBHCy
6QfW9aKl1SjwocLikm3btomuri4xffp0XRvASCBcoBQY1YD4+uijj+qTyzAM0IuC
pJRHw3UF5YHFEOJkw8hkMvmflmVd4y8FHuYdEAVguWkikRD33HOPLjdFmIkPG4Wg
/CDsr6qq0sK8efNm8fTTT2uhPtnMaRgoA5ae5707derUJS0tLSdC0sOwbEReANIa
gP6zbduPOY6TcTkwRGDu3Lm61hzlpqg4Y8FJ+cFaDYT9jz32mGhtbdWrNsfqCYDm
QLFYzHZd91epVGodm4Kc7HoTaZqbm+EmZEVFxTP9/f3daLk9VqttMxTAKrMf/OAH
Yv78+WLx4sVD/QBIeUCYj4QfxvyIxjIZvz8kQPiPIODx8pxt+Ih8BACMJ0gmk1+z
bfsnjuMMSinjY90uMyWIcBMrzkxTClIe8P5j7I+EX7buzUqpQTQDcV23KZVK3UTv
fxIKgE9aX8Bt8Xj8S4ODgwO+CIz5HrE2IDxABLLlYtKM/4AQ4oJUKnUkbfeiSEMB
+AT9XtTX189yXffXtm2v9ZN8jt8fMCx73pFgeGjugntn2zY6Ae13HOcfOzo6dvnT
35HuBWigAAxnaNOIRCKx0bKsuy3LqkjrNssPzamB7ueOBC0iA8/znvI87+vt7e0f
0vhHf+DJ2O+JWrp0aZ1t27cIIa5USp1nWRaLR04B/OHA20KI/5VS/kdra+sf/NOO
fBPQkTACyMCIJJFdW1u7RAhxeqbnk1BxrLKyss2f5wcwfNMWnJDAWP4W0+QUxN/W
nVFbFhgBBEMnABsbGyV6zzc2Ngb7KzKhmHuDr9jj0ff6hBBCCCGEEEIIIYQQQggh
hBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQQgghhBBCCCGEEEIIIYQQUk7+H2OW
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
    const int GRACE_MS = 400; // keys pressed right after the blackout appears don't close it

    static Screen[] screens;
    static bool[] selected;
    static DateTime[] lastToggle;
    static ApplicationContext ctx;
    static Control invoker;
    static Icon appIcon;
    static Strings text;

    static readonly List<Form>        idForms    = new List<Form>();        // every window shown while choosing
    static readonly List<Form>        boxes      = new List<Form>();        // number box per screen
    static readonly List<CheckSquare> checks     = new List<CheckSquare>(); // checkbox per screen
    static readonly List<OverlayButton> selButtons = new List<OverlayButton>(); // "Black out ticked" per screen
    static readonly List<Form>        blackForms = new List<Form>();

    static readonly Color BoxColor         = Color.FromArgb(20, 20, 20);
    static readonly Color BoxSelectedColor = Color.FromArgb(22, 45, 78);
    static readonly Color HoverColor       = Color.FromArgb(55, 55, 55);
    static readonly Color Accent           = Color.FromArgb(0, 120, 215);
    static readonly Color AccentDark       = Color.FromArgb(0, 90, 170);

    // ---------- Win32 ----------
    const int WH_KEYBOARD_LL = 13;
    const int WM_KEYDOWN = 0x0100, WM_KEYUP = 0x0101, WM_SYSKEYDOWN = 0x0104, WM_SYSKEYUP = 0x0105;
    const int WM_HOTKEY = 0x0312;
    const int VK_RETURN = 0x0D, VK_CONTROL = 0x11, VK_ESCAPE = 0x1B;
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

            screens = Screen.AllScreens;
            appIcon = LoadIcon();
            ctx = new ApplicationContext();
            invoker = new Control();
            IntPtr forceHandle = invoker.Handle; // create the handle so BeginInvoke works
            hotkeys = new HotkeyWindow();

            hook = SetWindowsHookEx(WH_KEYBOARD_LL, hookProc, GetModuleHandle(null), 0);
            ShowIds();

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
        return vk == VK_ESCAPE || vk == VK_RETURN || Digit(vk) >= 0;
    }

    // Handles keys while choosing. Returns true if the key was used.
    //   1-9 = black out that monitor     0 = all     Esc = cancel
    //   Ctrl+1-9 = tick/untick monitor   Enter = black out ticked monitors
    static bool SelectByKey(int vk, bool ctrl)
    {
        if (phase != 1) return false;
        int choice;
        if (vk == VK_ESCAPE)
        {
            choice = CHOICE_CANCEL;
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
        boxes[i].BackColor = selected[i] ? BoxSelectedColor : BoxColor;

        bool any = AnySelected();
        foreach (OverlayButton b in selButtons) b.Enabled = any;
    }

    static void Choose(int choice)
    {
        UnregisterChoiceHotkeys();
        foreach (Form f in idForms.ToArray()) f.Close();
        idForms.Clear();
        selButtons.Clear();
        boxes.Clear();
        checks.Clear();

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
        if (appIcon != null) f.Icon = appIcon;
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

    // A clickable dark box with text, used for the buttons under each number box
    class OverlayButton
    {
        public readonly Form Win;
        readonly Label lbl;
        readonly Color back, hover;
        static readonly Color DisabledBack = Color.FromArgb(28, 28, 28);
        static readonly Color DisabledFore = Color.FromArgb(95, 95, 95);
        bool enabled = true;

        public OverlayButton(string title, string label, Font font, Color back, Color hover, MethodInvoker onClick)
        {
            this.back = back;
            this.hover = hover;
            Size ts = TextRenderer.MeasureText(label, font);

            Win = NewOverlay();
            Win.Text      = title;
            Win.BackColor = back;
            Win.Size      = new Size(ts.Width + 48, ts.Height + 28);

            lbl = new Label();
            lbl.Text        = label;
            lbl.Dock        = DockStyle.Fill;
            lbl.TextAlign   = ContentAlignment.MiddleCenter;
            lbl.ForeColor   = Color.White;
            lbl.Font        = font;
            lbl.Cursor      = Cursors.Hand;
            lbl.RightToLeft = text.Rtl ? RightToLeft.Yes : RightToLeft.No;
            lbl.MouseClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Left && enabled) onClick(); };
            lbl.MouseEnter += delegate { if (enabled) Win.BackColor = this.hover; };
            lbl.MouseLeave += delegate { if (enabled) Win.BackColor = this.back; };
            Win.Controls.Add(lbl);

            // Closing it any other way (e.g. Alt+F4) cancels
            Win.FormClosed += delegate { if (phase == 1) Pick(CHOICE_CANCEL); };
        }

        // Disabled = dimmed and not clickable (e.g. "Black out ticked" with nothing ticked)
        public bool Enabled
        {
            get { return enabled; }
            set
            {
                enabled = value;
                lbl.ForeColor = enabled ? Color.White : DisabledFore;
                lbl.Cursor    = enabled ? Cursors.Hand : Cursors.Default;
                bool over = Win.Visible && Win.Bounds.Contains(Cursor.Position);
                Win.BackColor = !enabled ? DisabledBack : (over ? hover : back);
            }
        }
    }

    // ---------- Phase 1: ID number + checkbox on every screen ----------
    static void ShowIds()
    {
        selected   = new bool[screens.Length];
        lastToggle = new DateTime[screens.Length];
        bool rtl = text.Rtl;

        string hint = string.Format(text.Hint, screens.Length) + "\n" + string.Format(text.SelectHint, screens.Length);

        Font numFont = PickFont(new string[] { "Segoe UI", "Tahoma", "Arial" }, 140, FontStyle.Bold);
        Font tipFont = PickFont(text.Fonts, 14);
        Font btnFont = PickFont(text.Fonts, 20);

        Size hintSize = TextRenderer.MeasureText(hint, tipFont);
        int boxW = Math.Max(360, hintSize.Width + 40);
        int tipH = hintSize.Height + 16;
        int boxH = 280 + tipH;

        string allLabel = text.All + "   (0)";
        string selLabel = text.Selected + "   (Enter)";
        const int gap = 10;

        for (int i = 0; i < screens.Length; i++)
        {
            int index = i;
            Rectangle b = screens[i].Bounds;

            Form f = NewOverlay();
            f.Text      = "MonitorID";
            f.BackColor = BoxColor;
            f.Size      = new Size(boxW, boxH);
            f.Location  = new Point(b.X + (b.Width - boxW) / 2, b.Y + (b.Height - boxH) / 2);

            Label num = new Label();
            num.Text      = (i + 1).ToString();
            num.Dock      = DockStyle.Fill;
            num.TextAlign = ContentAlignment.MiddleCenter;
            num.ForeColor = Color.White;
            num.Font      = numFont;
            num.Cursor    = Cursors.Hand;
            num.MouseClick += delegate(object s, MouseEventArgs e) { if (e.Button == MouseButtons.Left) Pick(index); };

            Label tip = new Label();
            tip.Text        = hint;
            tip.Dock        = DockStyle.Bottom;
            tip.Height      = tipH;
            tip.TextAlign   = ContentAlignment.MiddleCenter;
            tip.ForeColor   = Color.Gray;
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
            checks.Add(chk);

            // Buttons directly under the number box:  [ All monitors (0) ]  [ Black out ticked (Enter) ]
            OverlayButton all = new OverlayButton("AllMonitors", allLabel, btnFont, BoxColor, HoverColor,
                                                  delegate { Pick(CHOICE_ALL); });
            OverlayButton sel = new OverlayButton("BlackOutTicked", selLabel, btnFont, AccentDark, Accent,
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
            selButtons.Add(sel);
        }

        foreach (Form f in idForms) f.Show();
        BringToFront(boxes[0]);
        phase = 1;
        RegisterChoiceHotkeys();
    }

    // ---------- Phase 2: black out the chosen screen(s) ----------
    static void ShowBlack(List<Screen> targets)
    {
        foreach (Screen s in targets)
        {
            Form f = NewOverlay();
            f.Text      = "Screen Blackout";
            f.BackColor = Color.Black;
            f.Location  = s.Bounds.Location;
            f.Size      = s.Bounds.Size;
            f.Cursor    = Cursors.Default;
            // One taskbar button for the whole blackout (on the first black screen)
            f.ShowInTaskbar = (blackForms.Count == 0);
            // Never let it be minimized (e.g. by Win+D); keep the screen black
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

    // ---------- Checkbox drawn to match the dark boxes ----------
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
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(5, 5, Width - 11, Height - 11);

            using (GraphicsPath p = Rounded(r, 7))
            {
                if (isChecked)
                    using (Brush br = new SolidBrush(Accent)) g.FillPath(br, p);
                else if (hover)
                    using (Brush br = new SolidBrush(Color.FromArgb(50, 255, 255, 255))) g.FillPath(br, p);

                using (Pen pen = new Pen(isChecked ? Accent : Color.FromArgb(190, 190, 190), 2.5f))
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
    // Icon embedded in the exe at build time (decoded from the .bat file)
    static Icon LoadIcon()
    {
        try
        {
            Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.ico");
            if (s != null) return new Icon(s);
        }
        catch { }
        return null;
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

    // ---------- Translations ----------
    // Picked from the Windows display language, or from --lang <code>.
    // {0} is replaced with the number of monitors.
    class Strings
    {
        public string Hint, SelectHint, All, Selected;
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
            return s;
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
