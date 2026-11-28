# Builds the "Latest from Golden Gems" picture cards from the Medium RSS feed.
# Each card = the article's cover image + title + date, all linking to the article.
# Output: medium-cards.md (the block that goes between the README markers).
param([string]$Feed = 'https://medium.com/feed/@dathaze20', [int]$Count = 6, [string]$Out = 'medium-cards.md', [string]$ImgPrefix = 'profile-art/medium/')
$imgDir = Join-Path $PSScriptRoot 'medium'; New-Item -ItemType Directory -Force $imgDir | Out-Null
$n = 0
$x = [xml](Invoke-WebRequest -UseBasicParsing $Feed).Content
$inv = [Globalization.CultureInfo]::InvariantCulture
$cards = foreach ($it in ($x.rss.channel.item | Select-Object -First $Count)) {
  $title = $it.title.'#cdata-section'; if (-not $title) { $title = $it.title }
  $desc = $it.description.'#cdata-section'; if (-not $desc) { $desc = [string]$it.description }
  $img = [regex]::Match($desc, 'https://cdn-images-1\.medium\.com/max/\d+/[^"''\s<)]+').Value
  $n++
  if ($img) { $src = $img -replace '/max/\d+/', '/max/700/'; $ext = [IO.Path]::GetExtension(($src -split '\?')[0]); if (-not $ext) { $ext = '.jpg' }
    $file = "$n$ext"; Get-ChildItem $imgDir -Filter "$n.*" | Remove-Item -Force; Invoke-WebRequest -UseBasicParsing $src -OutFile (Join-Path $imgDir $file); $img = "$ImgPrefix$file" }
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
