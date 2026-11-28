# Generates neon section headings (header-*.svg) with the exact same words as the README headings.
# GitHub strips colour from normal text, so coloured headings have to be images.
. (Join-Path $PSScriptRoot 'theme.ps1'); $T = $Theme
$heads = [ordered]@{
  'featured' = @('Featured projects', '01')
  'more'     = @('More projects', '02')
  'writing'  = @('Latest from Golden Gems', '03')
  'how'      = @('How I work', '04')
  'tools'    = @('Tools', '05')
}
$i = 0
foreach ($k in $heads.Keys) {
  $text = $heads[$k][0]; $num = $heads[$k][1]
  $W = $(if ($text.Length -gt 18) { 760 } else { 620 }); $H = 74; $delay = [math]::Round(0.7 * $i, 1)
  $svg = @"
<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="$H" viewBox="0 0 $W $H" role="img" aria-label="$text">
<style>
  .t { font-family: 'Segoe UI','Inter','Helvetica Neue',Arial,sans-serif; font-weight: 800; font-size: 38px; letter-spacing: 1px; }
  .n { font-family: 'Cascadia Mono',Consolas,'Courier New',monospace; font-size: 17px; fill: $($T.Cyan); letter-spacing: 2px; }
  .sweep { animation: sweep 6s ease-in-out infinite; animation-delay: ${delay}s; } @keyframes sweep { 0%,55% { transform: translateX(-200px); } 100% { transform: translateX(700px); } }
</style>
<defs>
  <linearGradient id="neon" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$($T.Red)"/><stop offset=".45" stop-color="$($T.Purple)"/><stop offset="1" stop-color="$($T.Cyan)"/></linearGradient>
  <linearGradient id="fadeline" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="$($T.Red)"/><stop offset=".5" stop-color="$($T.Purple)" stop-opacity=".7"/><stop offset="1" stop-color="$($T.Cyan)" stop-opacity="0"/></linearGradient>
  <linearGradient id="sheen" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset=".5" stop-color="#fff" stop-opacity=".5"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
  <clipPath id="c"><text class="t" x="78" y="47">$text</text></clipPath>
</defs>
<rect width="$W" height="$H" rx="12" fill="$($T.Bg)"/>
<text class="n" x="20" y="45">$num/</text>
<text class="t" x="78" y="47" fill="url(#neon)">$text</text>
<g clip-path="url(#c)"><rect class="sweep" x="0" y="0" width="120" height="$H" fill="url(#sheen)"/></g>
<rect x="20" y="62" width="520" height="2" rx="1" fill="url(#fadeline)"/>
</svg>
"@
  [IO.File]::WriteAllText((Join-Path $PSScriptRoot "header-$k.svg"), $svg, (New-Object System.Text.UTF8Encoding $false))
  $i++
}
"headers written: $($heads.Keys -join ', ')"
