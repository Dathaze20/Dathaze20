# Builds the "Latest from Golden Gems" picture cards from the Medium RSS feed.
# Each card = the article's cover image + title + date, all linking to the article.
# Output: medium-cards.md (the block that goes between the README markers).
param([string]$Feed = 'https://medium.com/feed/@dathaze20', [int]$Count = 6, [string]$Out = 'medium-cards.md', [string]$ImgPrefix = 'profile-art/medium/')
$imgDir = Join-Path $PSScriptRoot 'medium'; New-Item -ItemType Directory -Force $imgDir | Out-Null
$n = 0
# shrink a downloaded cover to a ~600px JPEG so the profile loads fast
function Convert-Cover([string]$src, [string]$dst) {
  $im = Get-Command magick -ErrorAction SilentlyContinue; if (-not $im) { $im = Get-Command convert -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch 'System32' } | Select-Object -First 1 }
  if ($im) { & $im.Source $src -resize '600x>' -strip -quality 80 $dst; return }
  Add-Type -AssemblyName System.Drawing
  $img = [Drawing.Image]::FromFile($src); $w = [math]::Min(600, $img.Width); $h = [int]($img.Height * $w / $img.Width)
  $bmp = New-Object Drawing.Bitmap $w, $h; $g = [Drawing.Graphics]::FromImage($bmp); $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($img, 0, 0, $w, $h)
  $enc = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'; $p = New-Object Drawing.Imaging.EncoderParameters 1
  $p.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality), 80L
  $bmp.Save($dst, $enc, $p); $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}$x = [xml](Invoke-WebRequest -UseBasicParsing $Feed).Content
$inv = [Globalization.CultureInfo]::InvariantCulture
$cards = foreach ($it in ($x.rss.channel.item | Select-Object -First $Count)) {
  $title = $it.title.'#cdata-section'; if (-not $title) { $title = $it.title }
  $desc = $it.description.'#cdata-section'; if (-not $desc) { $desc = [string]$it.description }
  $img = [regex]::Match($desc, 'https://cdn-images-1\.medium\.com/max/\d+/[^"''\s<)]+').Value
  $n++
  if ($img) { $src = $img -replace '/max/\d+/', '/max/700/'; $ext = [IO.Path]::GetExtension(($src -split '\?')[0]); if (-not $ext) { $ext = '.jpg' }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) "cover$n$ext"; Invoke-WebRequest -UseBasicParsing $src -OutFile $tmp; Get-ChildItem $imgDir -Filter "$n.*" | Remove-Item -Force; $file = "$n.jpg"; Convert-Cover $tmp (Join-Path $imgDir $file); Remove-Item $tmp -Force; $img = "$ImgPrefix$file" }
  [pscustomobject]@{
    Title = [System.Security.SecurityElement]::Escape($title)
    Link  = ($it.link -split '\?')[0]
    Date  = ([datetime]$it.pubDate).ToString('MMM d, yyyy', $inv)
    Img   = $img
  }
}
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('<table>')
for ($i = 0; $i -lt $cards.Count; $i += 2) {
  [void]$sb.AppendLine('<tr>')
  foreach ($c in $cards[$i..([math]::Min($i + 1, $cards.Count - 1))]) {
    [void]$sb.AppendLine("<td width=`"50%`" valign=`"top`"><a href=`"$($c.Link)`"><img src=`"$($c.Img)`" alt=`"$($c.Title)`" width=`"100%`"></a><br><a href=`"$($c.Link)`"><b>$($c.Title)</b></a><br><sub>$($c.Date)</sub></td>")
  }
  [void]$sb.AppendLine('</tr>')
}
[void]$sb.AppendLine('</table>')
[IO.File]::WriteAllText((Join-Path $PSScriptRoot $Out), $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
"$Out written: $($cards.Count) cards, $(@($cards | Where-Object Img).Count) with images"
