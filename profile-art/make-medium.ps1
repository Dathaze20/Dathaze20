# Builds the "Latest from Golden Gems" picture cards from the Medium RSS feed.
# Each card = the article's cover image + title + date, all linking to the article.
# Covers are fetched from Medium already resized to 600px JPEG (~60 KB each) and stored
# in ./medium so the profile never depends on Medium's servers at view time.
# Output: medium-cards.md (the block that goes between the README markers).
param([string]$Feed = 'https://medium.com/feed/@dathaze20', [int]$Count = 6, [string]$Out = 'medium-cards.md', [string]$ImgPrefix = 'profile-art/medium/')
$ErrorActionPreference = 'Stop'
$imgDir = Join-Path $PSScriptRoot 'medium'; New-Item -ItemType Directory -Force $imgDir | Out-Null
$stage = Join-Path ([IO.Path]::GetTempPath()) ('covers-' + [guid]::NewGuid()); New-Item -ItemType Directory -Force $stage | Out-Null
$x = [xml](Invoke-WebRequest -UseBasicParsing $Feed).Content
$inv = [Globalization.CultureInfo]::InvariantCulture
$n = 0
$cards = foreach ($it in ($x.rss.channel.item | Select-Object -First $Count)) {
  $n++
  $title = $it.title.'#cdata-section'; if (-not $title) { $title = $it.title }
  $desc = $it.description.'#cdata-section'; if (-not $desc) { $desc = [string]$it.description }
  $id = [regex]::Match($desc, 'https://cdn-images-1\.medium\.com/max/\d+/([^"''\s<)?]+)').Groups[1].Value
  $img = $null
  if ($id) {
    Invoke-WebRequest -UseBasicParsing "https://miro.medium.com/v2/resize:fit:600/format:jpg/$id" -OutFile (Join-Path $stage "$n.jpg")
    $img = "$ImgPrefix$n.jpg"
  }
  [pscustomobject]@{
    Title = [System.Security.SecurityElement]::Escape($title)
    Link  = ($it.link -split '\?')[0]
    Date  = ([datetime]$it.pubDate).ToString('MMM d, yyyy', $inv)
    Img   = $img
  }
}
# everything downloaded: now swap the old covers for the new ones
Get-ChildItem $imgDir -File | Remove-Item -Force
Get-ChildItem $stage -File | Move-Item -Destination $imgDir
Remove-Item $stage -Recurse -Force
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('<table>')
for ($i = 0; $i -lt $cards.Count; $i += 2) {
  [void]$sb.AppendLine('<tr>')
  foreach ($c in $cards[$i..([math]::Min($i + 1, $cards.Count - 1))]) {
    $pic = if ($c.Img) { "<a href=`"$($c.Link)`"><img src=`"$($c.Img)`" alt=`"$($c.Title)`" width=`"100%`"></a><br>" } else { '' }
    [void]$sb.AppendLine("<td width=`"50%`" valign=`"top`">$pic<a href=`"$($c.Link)`"><b>$($c.Title)</b></a><br><sub>$($c.Date)</sub></td>")
  }
  [void]$sb.AppendLine('</tr>')
}
[void]$sb.AppendLine('</table>')
[IO.File]::WriteAllText((Join-Path $PSScriptRoot $Out), $sb.ToString(), (New-Object System.Text.UTF8Encoding $false))
"$Out written: $($cards.Count) cards, $(@($cards | Where-Object Img).Count) with images"
