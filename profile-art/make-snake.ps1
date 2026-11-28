# Generates snake.svg: a glowing red-to-purple snake gliding over the blue contribution grid.
# It never eats anything, so every square of real activity stays visible.
# Reads real activity from the public contribution calendar.
param([string]$User = 'Dathaze20', [string]$Out = 'snake.svg')
. (Join-Path $PSScriptRoot 'theme.ps1'); $T = $Theme
$rows = 7; $s = 17; $g = 4; $dur = 45
# real activity from the public contribution calendar (no token needed)
$levels = $null
try {
  $h = (Invoke-WebRequest -UseBasicParsing "https://github.com/users/$User/contributions" -Headers @{ 'User-Agent' = 'profile-art' } -ErrorAction Stop).Content
  $cells = [regex]::Matches($h, 'id="contribution-day-component-(\d+)-(\d+)"[^>]*?data-level="(\d)"')
  if ($cells.Count -gt 0) {
    $nCols = ($cells | ForEach-Object { [int]$_.Groups[2].Value } | Measure-Object -Maximum).Maximum + 1
    $grid = @(1..$nCols | ForEach-Object { ,@(-1,-1,-1,-1,-1,-1,-1) })
    foreach ($c in $cells) { $grid[[int]$c.Groups[2].Value][[int]$c.Groups[1].Value] = [int]$c.Groups[3].Value }
    $levels = $grid
  }
} catch { Write-Warning "Could not read contributions: $($_.Exception.Message)" }
if (-not $levels) { throw 'No contribution data; keeping the previous snake.svg' }
$cols =$levels.Count; $W = $cols * $s + 28; $H = $rows * $s + 28
$dots = '#121a2e','#0b4a63','#0a7fa3','#00b8d9','#00e5ff'
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$W`" height=`"$H`" viewBox=`"0 0 $W $H`" role=`"img`" aria-label=`"A neon snake gliding over $User's GitHub contribution graph`"><defs><filter id=`"glow`" x=`"-100%`" y=`"-100%`" width=`"300%`" height=`"300%`"><feGaussianBlur stdDeviation=`"2.5`" result=`"b`"/><feMerge><feMergeNode in=`"b`"/><feMergeNode in=`"SourceGraphic`"/></feMerge></filter></defs><rect width=`"$W`" height=`"$H`" rx=`"14`" fill=`"$($T.Bg)`"/>")
for ($c = 0; $c -lt $cols; $c++) { $col = $levels[$c]; for ($r = 0; $r -lt $col.Count; $r++) { if ($col[$r] -lt 0) { continue }
  [void]$sb.Append("<rect x=`"$(14+$c*$s)`" y=`"$(14+$r*$s)`" width=`"$($s-$g)`" height=`"$($s-$g)`" rx=`"3`" fill=`"$($dots[$col[$r]])`"/>")
} }
$pts = @(); for ($c = 0; $c -lt $cols; $c++) { $x = 14 + $c * $s + 6.5; $top = 20.5; $bot = 20.5 + ($rows-1)*$s; if ($c % 2 -eq 0) { $pts += "$x,$top"; $pts += "$x,$bot" } else { $pts += "$x,$bot"; $pts += "$x,$top" } }
$path = 'M' + ($pts -join ' L')
$segColors = $T.Red, $T.Red, '#e83a8c', '#d046c0', $T.Purple, $T.Purple
[void]$sb.Append("<g filter=`"url(#glow)`">")
for ($k = $segColors.Count - 1; $k -ge 0; $k--) {
  $size = 13 - $k
  [void]$sb.Append("<rect x=`"$(-$size/2)`" y=`"$(-$size/2)`" width=`"$size`" height=`"$size`" rx=`"4`" fill=`"$($segColors[$k])`"><animateMotion dur=`"${dur}s`" repeatCount=`"indefinite`" begin=`"$(-1.2+0.2*$k)s`" path=`"$path`"/></rect>")
}
[void]$sb.AppendLine('</g></svg>')
[IO.File]::WriteAllText((Join-Path $PSScriptRoot $Out), $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
"$Out written ($cols weeks of real activity)"
