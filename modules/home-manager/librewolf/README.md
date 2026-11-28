# LibreWolf

Config for LibreWolf with Sidebery (vertical tabs), Tridactyl (keyboard control) and Catppuccin Mocha styling.

On NixOS the `librewolf` home-manager module (`default.nix` here) installs LibreWolf and links these files live. Windows has no Nix, so follow the steps below.

## Windows setup

### 1. Get the dotfiles

```powershell
winget install Git.Git
git clone https://github.com/AlexTheGuitarGuy/.dotfiles.git $HOME\.dotfiles
```

Already cloned? Run `git -C $HOME\.dotfiles pull` instead.

### 2. Install LibreWolf

```powershell
winget install LibreWolf.LibreWolf
```

Start LibreWolf once and close it, so it creates its profile. The script in the next step needs that profile.

### 3. Apply the config

```powershell
powershell -ExecutionPolicy Bypass -File $HOME\.dotfiles\modules\home-manager\librewolf\windows.ps1
```

It copies:

- `librewolf.overrides.cfg` to `%USERPROFILE%\.librewolf\` (stay logged in, sync on, session restore, title bar, cookie banners, faster loading), with the Linux font prefs turned into resets so sites keep the Windows default fonts
- `tridactylrc` and the Catppuccin theme to `%USERPROFILE%\.config\tridactyl\`
- the CSS (hidden tab bar, `about:` pages, Sidebery styling) into every profile's `chrome` folder, with the mauve accent swapped for blue as on Linux
- a `user.js` into every profile that exempts `google.com` and `roadarium.com` from fingerprinting protection, as on Linux

It should print "copied chrome and user.js to ...". The script copies instead of linking, so after a dotfiles change run `git pull` and the script again.

### 4. Sign in to sync

Start LibreWolf, open the menu, choose Sign in and use the Mozilla account (password plus the 2FA code from Proton Pass). Within a few minutes these arrive:

- bookmarks, including the "Search shortcuts" folder
- history
- add-ons from addons.mozilla.org and the Catppuccin theme
- Dark Reader settings (through its own sync)

### 5. Install what sync can't

1. No new tab Tridactyl: open https://tridactyl.cmcaine.co.uk/betas/nonewtab/tridactyl_no_new_tab_beta-latest.xpi and click Add. If sync also installed the regular Tridactyl, remove that one in `about:addons`. Then open Tridactyl in `about:addons` and set Allow automatic updates to Off: the beta updates from the author's server instead of addons.mozilla.org, and with the helper below it can run commands on the machine. To update, read the changes on the Tridactyl GitHub first, then install the new `.xpi` from the link above.
2. Tridactyl helper: type `:nativeinstall`, run the PowerShell command it shows, then check with `:native` and load the config with `:source`. LibreWolf on Windows finds the helper through Firefox's registry key, so nothing else is needed. The command uses `%TEMP%`, so run it from cmd or the Run dialog, not from PowerShell.

### 6. Per-extension settings

| Extension | What to do |
|---|---|
| Sidebery | Settings, Sync: turn on and pick the profile synced from Linux (settings and keybindings). |
| uBlock Origin | Filter lists, Annoyances: tick the Cookie Notices lists, then Apply changes. Or Settings, Restore from cloud storage if a backup was made on Linux. |
| Violentmonkey | Settings, Sync with the same provider as on Linux, or export the scripts on Linux and import them here. |
| Proton Pass | Sign in, then Settings, theme: Dark (otherwise its in-page dialogs are light). |
| 1Password | Sign in. If the QR code shows stripes, click the canvas icon in the address bar, allow it and reload. |
| SponsorBlock, UnTrap | Import their settings if they were customized. |

### 7. Windows specifics

- Default browser: Settings, Apps, Default apps, LibreWolf, Set default.
- Updates: LibreWolf does not update itself on Windows. Run `winget upgrade LibreWolf.LibreWolf` now and then, or install LibreWolf WinUpdater.
- Tab shortcuts: Ctrl+1 to 9 already switch tabs on Windows.
- Sidebery sidebar: Alt+Q instead of Ctrl+E. On Windows Ctrl+E is the browser's own web search key and wins over add-on shortcuts. Sidebery's Windows default F1 is taken by Windows, and Alt+E and Alt+Shift+E open the Edit menu. Set it in `about:addons`, gear, Manage Extension Shortcuts.
- Add-on sync brings only some add-ons. Install the missing ones from addons.mozilla.org. Leave Vicinae and BroTab installed although they only work on Linux: add-on sync carries removals and disabling to the other devices.
- Ctrl+Alt+D (duplicate tab): Windows treats Ctrl+Alt as AltGr. If the keyboard layout uses AltGr+D for a character, use Tridactyl's `yd` instead.
- Fonts: the script resets the Linux-only Liberation font settings, so sites use the normal Windows fonts. The browser UI keeps JetBrains Mono from `userChrome.css`.

### 8. Check

Restart LibreWolf once (Ctrl+Q, then start it) and check:

- Sidebery styling with the blue outline
- new tabs show the normal LibreWolf page
- Tridactyl's `:` command line uses the Catppuccin colors
- tabs come back after a restart
- search shortcuts work, for example `:yt test`
- `about:support` shows the Mozilla account as signed in

## Things that break under fingerprint protection

| Problem | Fix |
|---|---|
| QR codes or maps look striped | Click the canvas icon in the address bar, allow, reload |
| Wrong timezone or odd layout on a site | Add the site's base domain to `dotfiles.librewolf.fingerprintingExemptions` (personal sites here, work sites in the work overlay); it becomes `privacy.fingerprintingProtection.granularOverrides`. Subdomains and paths can't be told apart (`meet.google.com` and `google.com/maps` are both `google.com`); `localhost` and IPs can't be listed |
| Sites ignore dark mode | Sites see the real dark preference (`-CSSPrefersColorScheme`); Dark Reader for sites without a dark theme |
| A site breaks because something is blocked | Shield icon next to the address bar, turn off tracking protection for that site |
