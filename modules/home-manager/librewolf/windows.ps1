$src = Join-Path $PSScriptRoot "config"
$lw = Join-Path $env:USERPROFILE ".librewolf"
$tri = Join-Path $env:USERPROFILE ".config\tridactyl"
$triThemes = Join-Path $tri "themes"
$utf8 = New-Object System.Text.UTF8Encoding $false

# Linux recolors the CSS from the Mocha mauve accent to the host accent (dotfiles.theme.accent,
# blue in hosts/dell-g5). Same swap here; change these if the host accent changes.
function Copy-Recolored($from, $to) {
    $css = [IO.File]::ReadAllText((Join-Path $src $from))
    $css = $css.Replace("cba6f7", "89b4fa").Replace("CBA6F7", "89B4FA").Replace("203, 166, 247", "137, 180, 250")
    [IO.File]::WriteAllText($to, $css, $utf8)
}

# Same as dotfiles.librewolf.fingerprintingExemptions on Linux (personal list only).
$userJs = 'user_pref("privacy.fingerprintingProtection.granularOverrides", ''[{"firstPartyDomain":"google.com","overrides":"-AllTargets"},{"firstPartyDomain":"roadarium.com","overrides":"-AllTargets"}]'');'

New-Item -ItemType Directory -Force -Path $lw, $tri, $triThemes | Out-Null
# The Liberation fonts in the overrides are a Linux fix and are not installed on Windows, so sites
# end up in a fallback font. Reset those prefs to the Windows defaults instead.
$cfg = (Get-Content (Join-Path $src "librewolf.overrides.cfg")) -replace '^pref\("(font\.[^"]+)",.*$', 'clearPref("$1");'
[IO.File]::WriteAllText((Join-Path $lw "librewolf.overrides.cfg"), (($cfg -join "`n") + "`n"), $utf8)
Copy-Item (Join-Path $src "tridactylrc") $tri -Force
Copy-Recolored "tridactyl.css" (Join-Path $triThemes "catppuccin.css")

Get-ChildItem (Join-Path $env:APPDATA "librewolf\Profiles") -Directory | ForEach-Object {
    $chrome = Join-Path $_.FullName "chrome"
    New-Item -ItemType Directory -Force -Path $chrome | Out-Null
    Copy-Recolored "userChrome.css" (Join-Path $chrome "userChrome.css")
    Copy-Recolored "userContent.css" (Join-Path $chrome "userContent.css")
    [IO.File]::WriteAllText((Join-Path $_.FullName "user.js"), "$userJs`n", $utf8)
    Write-Host "copied chrome and user.js to $($_.FullName)"
}
