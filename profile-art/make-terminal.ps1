# Generates terminal-typing.svg: a compact Kali-style terminal running neofetch for Abel,
# with leaf art, colored info rows that fade in, and commands that type themselves.
. (Join-Path $PSScriptRoot 'theme.ps1'); $T = $Theme
. (Join-Path $PSScriptRoot 'lsd-molecule.ps1')
$W = 1000
$blue = '#3b8eff'; $white = $T.Text
$user = 'Abel'; $hostName = 'GoldenGems'
$esc = { param($s) [System.Security.SecurityElement]::Escape($s) }
$sb = New-Object System.Text.StringBuilder
# leaf art (left column), green gradient
$art = @(
  '         |         ',
  '    \    |    /    ',
  ' \   \\  |  //   / ',
  '  \_  \\ | //  _/  ',
  '    \__\\|//__/    ',
  '  ____\\\|///____  ',
  '       //|\\       ',
  '         |         '
)
# latest app versions, read from each project's newest GitHub release (fallbacks if offline)
function Get-AppVersion([string]$repo, [string]$fallback) {
  try {
    $h = @{ 'User-Agent' = 'profile-art' }; if ($env:GITHUB_TOKEN) { $h.Authorization = "bearer $($env:GITHUB_TOKEN)" }
    $rel = Invoke-RestMethod "https://api.github.com/repos/Dathaze20/$repo/releases/latest" -Headers $h -ErrorAction Stop
    $asset = $rel.assets | Where-Object name -eq 'version.json'
    if ($asset) { return (Invoke-RestMethod $asset.browser_download_url -Headers @{ 'User-Agent' = 'profile-art' }).versionName }
    $m = [regex]::Match("$($rel.name) $($rel.tag_name)", '\d+\.\d+(\.\d+)?'); if ($m.Success) { return $m.Value }
  } catch { }
  $fallback
}
$vPocket = Get-AppVersion 'PocketPad' '2.8.0'; $vMusic = Get-AppVersion 'Music-Player-Tagger' '1.9.14'; $vWall = Get-AppVersion 'Android-home-screen-widget' '1.0.13'
$rows = @(
  @('', "$user@$hostName", 'w'),
  @('OS', 'Android developer, from a Galaxy A17', 'k1'),
  @('Apps', "PocketPad $vPocket &#183; My Music $vMusic", 'k2'),
  @('cont', "Page Wallpaper $vWall", ''),
  @('Shell', 'Claude Code + ChatGPT', 'k3'),
  @('Stack', 'Kotlin &#183; Compose &#183; TypeScript &#183; Python', 'k4'),
  @('Writing', 'Golden Gems on Medium', 'k1'),
  @('Ships', 'signed builds &#183; CI tests &#183; in-app updates', 'k2'),
  @('Mode', 'player one, ready', 'k3')
)
$lh = 22; $top = 66
$blocksY = $top + $rows.Count * $lh
$py = $blocksY + 44; $ty = $py + 22; $H = $ty + 20
[void]$sb.AppendLine(@"
<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="$H" viewBox="0 0 $W $H" role="img" aria-label="Terminal: neofetch for Abel at GoldenGems. Android developer working from a Galaxy A17; apps PocketPad, My Music, Page Wallpaper; Claude Code and ChatGPT; writer of Golden Gems.">
<style>
  text { font-family: 'Cascadia Mono','JetBrains Mono',Consolas,'Courier New',monospace; font-size: 17px; fill: $white; }
  .b { fill: $blue; } .bb { fill: $blue; font-weight: 700; } .w { fill: $white; font-weight: 700; } .d { fill: $($T.Dim); }
  .k1 { fill: $($T.Red); font-weight: 700; } .k2 { fill: $($T.Cyan); font-weight: 700; } .k3 { fill: $($T.Purple); font-weight: 700; } .k4 { fill: $($T.Gold2); font-weight: 700; }
  .title { font-family: 'Segoe UI','Inter',Arial,sans-serif; font-size: 13px; fill: $($T.Dim); letter-spacing: 1px; }
  .art { font-size: 17px; font-weight: 700; fill: url(#leaf); }
  .row { }
  
  .sway { transform-box: fill-box; transform-origin: 50% 100%; animation: sway 4s ease-in-out infinite alternate; } @keyframes sway { from { transform: rotate(-2deg); } to { transform: rotate(2deg); } }
  .cmd { fill: $($T.Cyan); }
  .atom { font-size: 13px; font-weight: 700; } .formula { font-size: 11px; fill: $($T.Dim); letter-spacing: 1px; }
  .lsd { stroke-width: 2.4; } .psy { animation: psy 8s linear infinite; } @keyframes psy { to { filter: hue-rotate(360deg); } } .breath { transform-box: fill-box; transform-origin: center; animation: breath 4s ease-in-out infinite alternate; } @keyframes breath { to { transform: scale(1.04); } }
  .cur { fill: $white; animation: blink 1s steps(1) infinite; } @keyframes blink { 50% { opacity: 0; } }
</style>
<defs>
  <linearGradient id="neon" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$($T.Red)"/><stop offset=".5" stop-color="$($T.Purple)"/><stop offset="1" stop-color="$($T.Cyan)"/></linearGradient>
  <linearGradient id="lsdG" gradientUnits="userSpaceOnUse" x1="840" y1="40" x2="975" y2="200" spreadMethod="reflect"><stop offset="0" stop-color="#ff3cac"/><stop offset=".25" stop-color="#ffd23f"/><stop offset=".5" stop-color="#3dff9a"/><stop offset=".75" stop-color="#00e5ff"/><stop offset="1" stop-color="#b967ff"/></linearGradient><filter id="lsdglow" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="1.4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <linearGradient id="win" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#111831"/><stop offset="1" stop-color="$($T.Bg)"/></linearGradient>
  <filter id="leafglow" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="1.6" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter><linearGradient id="leaf" x1="0" y1="0" x2="0" y2="1" gradientUnits="objectBoundingBox"><stop offset="0" stop-color="#8dffb0"/><stop offset=".4" stop-color="#2fd36e"/><stop offset="1" stop-color="#0c7a3c"/></linearGradient>
</defs>
<rect x=".5" y=".5" width="$($W-1)" height="$($H-1)" rx="14" fill="url(#win)" stroke="url(#neon)" stroke-opacity=".75"/>
<rect x="1" y="1" width="$($W-2)" height="34" rx="13" fill="#ffffff" opacity=".045"/>
<circle cx="24" cy="18" r="6" fill="#ff5f57"/><circle cx="44" cy="18" r="6" fill="#febc2e"/><circle cx="64" cy="18" r="6" fill="#28c840"/>
<text class="title" x="500" y="22" text-anchor="middle">$user&#12927;${hostName}: ~ &#8212; neofetch</text>
"@)
# leaf: 7 broad serrated leaflets with midribs and side veins, fanned from one point, plus a stem
$cx = 150; $cy = $top + 122
$inv = [Globalization.CultureInfo]::InvariantCulture
function Get-Leaflet([double]$L, [double]$Wd) {
  $N = 14; $right = @(); $left = @()
  for ($i = 0; $i -le $N; $i++) {
    $t0 = $i / $N; $w0 = $Wd * [math]::Pow([math]::Sin([math]::PI * [math]::Pow([math]::Min(1.0, $t0), 0.72)), 1.1)
    $right += ('{0:0.0},{1:0.0}' -f $w0, (-$L * $t0)); $left = @(('{0:0.0},{1:0.0}' -f (-$w0), (-$L * $t0))) + $left
    if ($i -lt $N) { $t1 = ($i + 0.75) / $N; $w1 = $Wd * [math]::Pow([math]::Sin([math]::PI * [math]::Pow([math]::Min(1.0, $t1), 0.72)), 1.1) + 2.8
      $right += ('{0:0.0},{1:0.0}' -f $w1, (-$L * $t1)); $left = @(('{0:0.0},{1:0.0}' -f (-$w1), (-$L * $t1))) + $left }
  }
  'M0,0 L' + (($right + @("0,$(-$L)") + $left) -join ' L') + ' Z'
}
$leaflets = @(@(-128,26), @(128,26), @(-98,54), @(98,54), @(-64,88), @(64,88), @(-32,114), @(32,114), @(0,132))
[void]$sb.AppendLine("<g class=`"sway`"><g transform=`"translate($cx,$cy)`" filter=`"url(#leafglow)`">")
[void]$sb.AppendLine("<path d=`"M0 0 Q 3 26 -2 46`" stroke=`"#1c9e57`" stroke-width=`"5`" fill=`"none`" stroke-linecap=`"round`"/>")
foreach ($lf in $leaflets) {
  $a = $lf[0]; $L = $lf[1]; $wd = [math]::Round($L * 0.13, 1)
  $d = Get-Leaflet $L $wd
  $veins = ''
  for ($v = 1; $v -le 5; $v++) { $vy = -[math]::Round($L * $v / 6.5, 1); $vx = [math]::Round($wd * 0.75, 1); $veins += "M0 $vy L$vx $([math]::Round($vy - $L*0.07,1)) M0 $vy L-$vx $([math]::Round($vy - $L*0.07,1)) " }
  [void]$sb.AppendLine("<g transform=`"rotate($a)`"><path d=`"$d`" fill=`"url(#leaf)`" stroke=`"#0b6b37`" stroke-width=`"1.2`" stroke-linejoin=`"round`"/><path d=`"M0 0 L0 -$([math]::Round($L*0.93))`" stroke=`"#c9ffd9`" stroke-width=`"1.4`" opacity=`".85`"/><path d=`"$veins`" stroke=`"#0b6b37`" stroke-width=`".9`" opacity=`".75`" fill=`"none`"/></g>")
}
[void]$sb.AppendLine('</g></g>')
$y = $top; $i = 0
foreach ($r in $rows) {
  $delay = [math]::Round(0.25 * $i, 2)
  $rx = 300; if ($r[0] -eq 'cont') { $line = "<tspan>$($r[1])</tspan>"; $rx = 361 } elseif ($r[0]) { $line = "<tspan class=`"$($r[2])`">$($r[0])</tspan><tspan>: $($r[1])</tspan>" } else { $line = "<tspan class=`"$($r[2])`">$($r[1])</tspan>" }
  [void]$sb.AppendLine("<g class=`"row`" style=`"animation-delay:${delay}s`"><text x=`"$rx`" y=`"$y`">$line</text></g>")
  $y += $lh; $i++
}
$blocks = '#1b1f2e', $T.Red, '#3dff9a', $T.Gold2, $blue, $T.Purple, $T.Cyan, $white
$bx = 300
foreach ($c in $blocks) { [void]$sb.AppendLine("<g class=`"row`" style=`"animation-delay:2.1s`"><rect x=`"$bx`" y=`"$($blocksY-8)`" width=`"34`" height=`"16`" rx=`"3`" fill=`"$c`"/></g>"); $bx += 38 }
[void]$sb.AppendLine("<text x=`"24`" y=`"$py`"><tspan class=`"b`">&#9484;&#9472;&#9472;(</tspan><tspan class=`"bb`">$user&#12927;$hostName</tspan><tspan class=`"b`">)-[</tspan><tspan class=`"w`">~/projects</tspan><tspan class=`"b`">]</tspan></text>")
[void]$sb.AppendLine("<text x=`"24`" y=`"$ty`"><tspan class=`"b`">&#9492;&#9472;</tspan><tspan class=`"bb`">$</tspan></text>")
$lines = $T.Commands; $per = 4; $total = $per * $lines.Count; $cw = 10.2; $x0 = 24 + 4 * $cw
$f = { param($v) [math]::Round($v, 3) }
for ($i = 0; $i -lt $lines.Count; $i++) {
  $t = $lines[$i]; $n = $t.Length; $wpx = [math]::Round($n * $cw, 1)
  $s = 100.0 / $total; $a = $i * $per * $s; $typed = $a + 2.0 * $s; $hold = $a + 3.5 * $s; $gone = $a + 3.8 * $s
  $pre = if ($a -gt 0) { "$(& $f ($a-0.01))%{transform:translateX(0);opacity:0}" } else { '' }
  $kf = "@keyframes t$i{0%{width:0}$(& $f $a)%{width:0;animation-timing-function:steps($n,end)}$(& $f $typed)%{width:${wpx}px}$(& $f $hold)%{width:${wpx}px;animation-timing-function:steps($n,end)}$(& $f $gone)%{width:0}100%{width:0}}"
  $kc = "@keyframes c$i{0%{transform:translateX(0);opacity:0}$pre$(& $f $a)%{transform:translateX(0);opacity:1;animation-timing-function:steps($n,end)}$(& $f $typed)%{transform:translateX(${wpx}px)}$(& $f $hold)%{transform:translateX(${wpx}px);opacity:1;animation-timing-function:steps($n,end)}$(& $f $gone)%{transform:translateX(0);opacity:1}$(& $f ($gone+0.01))%{opacity:0}100%{opacity:0}}"
  [void]$sb.AppendLine("<style>$kf $kc .r$i{animation:t$i ${total}s infinite} .q$i{animation:c$i ${total}s infinite}</style>")
  [void]$sb.AppendLine("<clipPath id=`"m$i`"><rect class=`"r$i`" x=`"$x0`" y=`"$($ty-18)`" height=`"26`" width=`"$(if ($i -eq 0) { $wpx } else { 0 })`"/></clipPath>")
  [void]$sb.AppendLine("<text class=`"cmd`" x=`"$x0`" y=`"$ty`" clip-path=`"url(#m$i)`">$(& $esc $t)</text>")
  [void]$sb.AppendLine("<g class=`"q$i`"><rect class=`"cur`" x=`"$($x0+1)`" y=`"$($ty-14)`" width=`"9`" height=`"17`"/></g>")
}
[void]$sb.AppendLine('<g class="psy"><g class="breath">' + (Get-LsdSvg 895 150 19 $T) + '</g></g>')
[void]$sb.AppendLine('</svg>')
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'terminal-typing.svg'), $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
"terminal-typing.svg written, height $H"
