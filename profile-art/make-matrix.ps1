# Generates matrix-banner.svg: neon code rain, an energy orb that powers up and fires a beam
# that reveals the name, gold Golden Gems mark, HUD with LIVE + date. Pure SVG + CSS (no scripts).
# The date is stamped when this runs; on GitHub a daily scheduled Action re-runs it.
param([string]$Date = '')
if (-not $Date) { $tz = try { [TimeZoneInfo]::FindSystemTimeZoneById('America/New_York') } catch { [TimeZoneInfo]::FindSystemTimeZoneById('Eastern Standard Time') }
  $Date = [TimeZoneInfo]::ConvertTime([DateTime]::UtcNow, $tz).ToString('ddd dd MMM yyyy', [Globalization.CultureInfo]::InvariantCulture).ToUpper() }
. (Join-Path $PSScriptRoot 'theme.ps1'); $T = $Theme
. (Join-Path $PSScriptRoot 'figure.ps1')
$rng = New-Object System.Random 2027
$W = 1000; $H = 300; $colW = 20; $fs = 15; $L = 7   # loop seconds
$glyphs = ('0123456789ABCDEF' + [string]::Join('', (0x30A2..0x30F3 | ForEach-Object { [char]$_ }))).ToCharArray()
$rainColors = @($T.Cyan, $T.Cyan, $T.Purple, $T.Red)
$ox = 214; $oy = 152          # orb centre
$nx = 545                     # name centre
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine(@"
<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="$H" viewBox="0 0 $W $H" role="img" aria-label="Abel Arroyo, Golden Gems. Android developer, writer, gamer.">
<style>
  .m { font-family: 'JetBrains Mono','Cascadia Code',Consolas,'Courier New',monospace; }
  .rain text { font-size: ${fs}px; }
  .col { animation-name: fall; animation-timing-function: linear; animation-iteration-count: infinite; }
  @keyframes fall { from { transform: translateY(-${H}px); } to { transform: translateY(${H}px); } }
  .name { font-family: 'Segoe UI','Inter','Helvetica Neue',Arial,sans-serif; font-weight: 800; font-size: 60px; letter-spacing: 5px; }
  .g1 { fill: $($T.Red);  animation: gx1 ${L}s infinite steps(1); }
  .g2 { fill: $($T.Cyan); animation: gx2 ${L}s infinite steps(1); }
  @keyframes gx1 { 0%,70%,100% { transform: translate(0,0); opacity: 0; } 71% { transform: translate(-6px,0); clip-path: inset(10% 0 55% 0); opacity: .9; } 73% { transform: translate(5px,0); clip-path: inset(60% 0 10% 0); opacity: .9; } 75% { opacity: 0; } }
  @keyframes gx2 { 0%,70%,100% { transform: translate(0,0); opacity: 0; } 72% { transform: translate(6px,0); clip-path: inset(50% 0 20% 0); opacity: .9; } 74% { transform: translate(-5px,0); clip-path: inset(5% 0 70% 0); opacity: .9; } 76% { opacity: 0; } }
  /* power-up timeline */
  .orb   { transform-box: fill-box; transform-origin: center; animation: orb ${L}s infinite; }
  @keyframes orb { 0% { transform: scale(.2); opacity: .4; } 34% { transform: scale(1.15); opacity: 1; } 38% { transform: scale(1.35); } 44% { transform: scale(.75); opacity: .9; } 90% { transform: scale(.6); opacity: .8; } 100% { transform: scale(.2); opacity: .4; } }
  .aura  { transform-box: fill-box; transform-origin: center; animation: aura ${L}s infinite; }
  @keyframes aura { 0% { transform: scale(.3); opacity: 0; } 30% { transform: scale(1); opacity: .9; } 36% { transform: scale(1.5); opacity: 1; } 46% { transform: scale(.9); opacity: .5; } 100% { transform: scale(.3); opacity: 0; } }
  .pulse { transform-box: fill-box; transform-origin: center; animation: pulse .35s ease-in-out infinite alternate; }
  @keyframes pulse { to { transform: scale(1.12); } }
  .ring  { transform-box: fill-box; transform-origin: center; animation: ring 1.1s ease-out infinite; }
  @keyframes ring { 0% { transform: scale(1.6); opacity: 0; } 30% { opacity: .8; } 100% { transform: scale(.2); opacity: 0; } }
  .pt    { animation: suck ${L}s infinite; }
  @keyframes suck { 0% { transform: translate(var(--dx),var(--dy)); opacity: 0; } 5% { opacity: 1; } 33% { transform: translate(0,0); opacity: 1; } 34%,100% { transform: translate(0,0); opacity: 0; } }
  .bolt  { animation: bolt ${L}s infinite steps(1); }
  @keyframes bolt { 0%,14% { opacity: 0; } 15% { opacity: 1; } 17% { opacity: 0; } 24% { opacity: 1; } 26% { opacity: 0; } 30% { opacity: 1; } 32%,100% { opacity: 0; } }
  .beam  { transform-box: fill-box; transform-origin: left center; animation: beam ${L}s infinite; }
  @keyframes beam { 0%,35% { transform: scale(0,1); opacity: 1; } 42% { transform: scale(1,1.25); opacity: 1; } 48% { transform: scale(1,1); opacity: .95; } 62% { transform: scale(1,.12); opacity: .7; } 70%,100% { transform: scale(1,.05); opacity: 0; } }
  .reveal { transform-box: fill-box; transform-origin: left center; animation: reveal ${L}s infinite; }
  @keyframes reveal { 0%,36% { transform: scaleX(0); } 43%,100% { transform: scaleX(1); } }
  .namegrp { animation: namefade ${L}s infinite; } @keyframes namefade { 0%,92% { opacity: 1; } 97%,100% { opacity: 0; } }
  .shake { animation: shake ${L}s infinite steps(1); }
  @keyframes shake { 0%,35%,45%,100% { transform: translate(0,0); } 36% { transform: translate(3px,-2px); } 38% { transform: translate(-3px,2px); } 40% { transform: translate(2px,1px); } 42% { transform: translate(-2px,-1px); } }
  .flash { animation: flash ${L}s infinite; } @keyframes flash { 0%,35% { opacity: 0; } 37% { opacity: .35; } 45%,100% { opacity: 0; } }
  .fig { animation: breathe 3s ease-in-out infinite alternate; } @keyframes breathe { to { transform: translateY(-2px); } }
  .figaura { transform-box: fill-box; transform-origin: center; animation: figaura ${L}s infinite; }
  @keyframes figaura { 0% { opacity: .2; transform: scale(.85); } 34% { opacity: 1; transform: scale(1.08); } 46% { opacity: .5; transform: scale(1); } 100% { opacity: .2; transform: scale(.85); } }
  .eyes { animation: eyes ${L}s infinite; } @keyframes eyes { 0% { opacity: .55; } 30% { opacity: 1; } 38% { opacity: 1; fill: #ffffff; } 48% { opacity: .85; } 100% { opacity: .55; } }  .sub { font-size: 14px; letter-spacing: 5px; fill: $($T.Dim); }
  .brand { font-family: 'Segoe UI','Inter',Arial,sans-serif; font-weight: 700; font-size: 18px; letter-spacing: 7px; }
  .hud { font-size: 11px; letter-spacing: 2px; }
  .live { animation: blink 1.2s steps(1) infinite; } @keyframes blink { 50% { opacity: .15; } }
  .shine { animation: shine 5s ease-in-out infinite; } @keyframes shine { 0%,60% { transform: translateX(-260px); } 100% { transform: translateX(260px); } }
  .orb,.aura,.bolt,.beam,.reveal,.namegrp,.shake,.flash,.figaura,.eyes,.g1,.g2 { animation-delay: -3.2s; }
</style>
<defs>
  <radialGradient id="bg" cx="50%" cy="45%" r="75%"><stop offset="0" stop-color="$($T.BgGlow)"/><stop offset="1" stop-color="$($T.Bg)"/></radialGradient>
  <radialGradient id="core"><stop offset="0" stop-color="#ffffff"/><stop offset=".35" stop-color="#d8fbff"/><stop offset=".7" stop-color="$($T.Cyan)"/><stop offset="1" stop-color="$($T.Cyan)" stop-opacity="0"/></radialGradient>
  <radialGradient id="auraG"><stop offset="0" stop-color="$($T.Cyan)" stop-opacity=".9"/><stop offset=".5" stop-color="$($T.Purple)" stop-opacity=".45"/><stop offset="1" stop-color="$($T.Purple)" stop-opacity="0"/></radialGradient>
  <linearGradient id="beamG" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="$($T.Cyan)" stop-opacity="0"/><stop offset=".3" stop-color="$($T.Cyan)"/><stop offset=".5" stop-color="#ffffff"/><stop offset=".7" stop-color="$($T.Cyan)"/><stop offset="1" stop-color="$($T.Cyan)" stop-opacity="0"/></linearGradient>
  <linearGradient id="beamFade" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff"/><stop offset=".85" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
  <mask id="beamMask"><rect x="$ox" y="$($oy-30)" width="680" height="60" fill="url(#beamFade)"/></mask>
  <linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="$($T.Gold1)"/><stop offset=".55" stop-color="$($T.Gold2)"/><stop offset="1" stop-color="$($T.Gold3)"/></linearGradient>
  <linearGradient id="neon" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$($T.Red)"/><stop offset=".5" stop-color="$($T.Purple)"/><stop offset="1" stop-color="$($T.Cyan)"/></linearGradient>
  <linearGradient id="glass" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff" stop-opacity=".09"/><stop offset="1" stop-color="#ffffff" stop-opacity=".02"/></linearGradient>
  <linearGradient id="sheen" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".5" stop-color="#fff" stop-opacity=".55"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
  <linearGradient id="cloak" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1a2142"/><stop offset="1" stop-color="#05060b"/></linearGradient>
  <linearGradient id="rim" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$($T.Purple)"/><stop offset="1" stop-color="$($T.Cyan)"/></linearGradient>
  <linearGradient id="maskG" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#c3c9dc"/></linearGradient>
  <radialGradient id="figAura"><stop offset="0" stop-color="$($T.Purple)" stop-opacity=".55"/><stop offset="1" stop-color="$($T.Purple)" stop-opacity="0"/></radialGradient>  <pattern id="scan" width="4" height="4" patternUnits="userSpaceOnUse"><rect width="4" height="1" fill="#ffffff" opacity=".035"/></pattern>
  <filter id="glow" x="-20%" y="-60%" width="140%" height="220%"><feGaussianBlur stdDeviation="4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <filter id="bigglow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="7" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <clipPath id="brandclip"><text class="brand" x="500" y="92" text-anchor="middle">$($T.Brand)</text></clipPath>
  <clipPath id="nameclip"><rect class="reveal" x="250" y="100" width="560" height="120"/></clipPath>
</defs>
<rect width="$W" height="$H" rx="14" fill="url(#bg)"/>
<g class="rain m" opacity=".5">
"@)
for ($c = 0; $c -lt $W / $colW; $c++) {
  $len = $rng.Next(8, 20); $dur = [math]::Round(3 + $rng.NextDouble() * 6, 2); $delay = [math]::Round(-$rng.NextDouble() * $dur, 2)
  $x = $c * $colW + 4; $color = $rainColors[$rng.Next($rainColors.Count)]
  [void]$sb.Append("<g class=`"col`" style=`"animation-duration:${dur}s;animation-delay:${delay}s`">")
  for ($i = 0; $i -lt $len; $i++) {
    $ch = [System.Security.SecurityElement]::Escape([string]$glyphs[$rng.Next($glyphs.Length)])
    $isHead = ($i -eq $len - 1)
    $op = if ($isHead) { 1 } else { [math]::Round(0.08 + 0.6 * $i / $len, 2) }
    $fill = if ($isHead) { '#ffffff' } else { $color }
    [void]$sb.Append("<text x=`"$x`" y=`"$($i * ($fs + 3))`" fill=`"$fill`" opacity=`"$op`">$ch</text>")
  }
  [void]$sb.AppendLine("</g>")
}
[void]$sb.AppendLine(@"
</g>
<rect width="$W" height="$H" fill="url(#scan)"/>
<rect class="flash" width="$W" height="$H" rx="14" fill="$($T.Cyan)"/>
<g class="shake">
<rect x="180" y="52" width="640" height="196" rx="18" fill="$($T.Bg)" opacity=".72"/>
<rect x="180" y="52" width="640" height="196" rx="18" fill="url(#glass)" stroke="url(#neon)" stroke-opacity=".7"/>
$(Get-FigureSvg $T $L)
<!-- Golden Gems mark -->
<g transform="translate(352,76)"><path d="M8 0 L16 0 L22 7 L12 20 L2 7 Z" fill="url(#gold)"/><path d="M2 7 L22 7 M8 0 L12 20 M16 0 L12 20" stroke="#7a4b00" stroke-width=".8" fill="none" opacity=".6"/></g>
<text class="brand" x="500" y="92" text-anchor="middle" fill="url(#gold)">$($T.Brand)</text>
<g clip-path="url(#brandclip)"><rect class="shine" x="380" y="70" width="80" height="30" fill="url(#sheen)"/></g>
<g transform="translate(626,76)"><path d="M8 0 L16 0 L22 7 L12 20 L2 7 Z" fill="url(#gold)"/><path d="M2 7 L22 7 M8 0 L12 20 M16 0 L12 20" stroke="#7a4b00" stroke-width=".8" fill="none" opacity=".6"/></g>
<!-- energy beam -->
<g mask="url(#beamMask)" filter="url(#bigglow)"><rect class="beam" x="$ox" y="$($oy-14)" width="665" height="28" rx="14" fill="url(#beamG)"/></g>
<!-- name, revealed by the beam -->
<g class="namegrp" clip-path="url(#nameclip)">
  <g filter="url(#glow)">
    <text class="name g1" x="$nx" y="$($oy+20)" text-anchor="middle">$($T.Name)</text>
    <text class="name g2" x="$nx" y="$($oy+20)" text-anchor="middle">$($T.Name)</text>
    <text class="name" x="$nx" y="$($oy+20)" text-anchor="middle" fill="$($T.Text)">$($T.Name)</text>
  </g>
</g>
<text class="sub m" x="$nx" y="224" text-anchor="middle">$($T.Subtitle)</text>
<!-- power-up orb -->
<g transform="translate($ox,$oy)"><g class="orbmove">
  <g class="aura"><circle r="46" fill="url(#auraG)"/></g>
  <circle class="ring" r="30" fill="none" stroke="$($T.Cyan)" stroke-width="2"/>
  <circle class="ring" r="30" fill="none" stroke="$($T.Purple)" stroke-width="2" style="animation-delay:.55s"/>
"@)
for ($p = 0; $p -lt 12; $p++) {
  $ang = $p * 30 * [math]::PI / 180; $rad = 58 + ($p % 3) * 10
  $dx = [math]::Round([math]::Cos($ang) * $rad, 1); $dy = [math]::Round([math]::Sin($ang) * $rad, 1)
  $col = if ($p % 2) { $T.Cyan } else { '#ffffff' }
  [void]$sb.AppendLine("  <circle class=`"pt`" r=`"2`" fill=`"$col`" style=`"--dx:${dx}px;--dy:${dy}px;animation-delay:-$([math]::Round(($p%4)*0.18,2))s`"/>")
}
[void]$sb.AppendLine(@"
  <g class="bolt" stroke="#e8fdff" stroke-width="2" fill="none" filter="url(#glow)">
    <path d="M-34 -30 L-18 -12 L-26 -8 L-8 6"/><path d="M30 -34 L16 -14 L26 -10 L8 4"/><path d="M-30 34 L-14 14 L-22 10 L-4 -2"/>
  </g>
  <g class="orb" filter="url(#bigglow)"><circle class="pulse" r="18" fill="url(#core)"/></g></g>
</g>
</g>
<!-- HUD -->
<g class="m hud">
  <path d="M18 18 h22 M18 18 v22 M982 18 h-22 M982 18 v22 M18 282 h22 M18 282 v-22 M982 282 h-22 M982 282 v-22" stroke="$($T.Cyan)" stroke-width="2" opacity=".8"/>
  <text x="250" y="34" fill="$($T.Cyan)">SESSION://2027 &#8212; ENCRYPTED</text>
  <circle class="live" cx="770" cy="30" r="4" fill="$($T.Red)"/><text x="780" y="34" fill="$($T.Red)">LIVE</text>
  <text x="950" y="34" fill="$($T.Text)" text-anchor="end">$Date</text>
  <text x="250" y="274" fill="$($T.Dim)">ANDROID &#183; KOTLIN &#183; COMPOSE</text>
  <text x="950" y="274" fill="$($T.Dim)" text-anchor="end">HELLO, FRIEND.</text>
</g>
</svg>
"@)
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'matrix-banner.svg'), $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
"matrix-banner.svg: $((Get-Item (Join-Path $PSScriptRoot 'matrix-banner.svg')).Length) bytes, date $Date"
