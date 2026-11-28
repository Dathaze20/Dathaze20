# Replaces the block between <!-- MEDIUM:START --> and <!-- MEDIUM:END --> in README.md
# with the freshly built article cards (medium-cards.md).
param([string]$Readme = (Join-Path $PSScriptRoot '..\README.md'))
$cards = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'medium-cards.md')).Trim()
$text = [IO.File]::ReadAllText($Readme)
$start = '<!-- MEDIUM:START -->'; $end = '<!-- MEDIUM:END -->'
$a = $text.IndexOf($start); $b = $text.IndexOf($end)
if ($a -lt 0 -or $b -lt $a) { throw 'README markers not found' }
$new = $text.Substring(0, $a + $start.Length) + "`n" + $cards + "`n" + $text.Substring($b)
[IO.File]::WriteAllText($Readme, $new, (New-Object System.Text.UTF8Encoding $false))
'README article cards updated'
