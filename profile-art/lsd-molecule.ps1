# Returns SVG markup for the skeletal formula of LSD (lysergic acid diethylamide, C20H25N3O).
# Ergoline core: indole (benzene A + pyrrole B), ring C, ring D with the 9,10 double bond,
# N6-methyl, and the 8-carboxamide with two ethyl groups. Geometry is built from regular hexagons.
function Get-LsdSvg([double]$ox, [double]$oy, [double]$b, $T) {
  $Pts = @{}
  function Set-P([string]$k, [double]$x, [double]$y) { $Pts[$k] = @(($ox + $x * $b), ($oy + $y * $b)) }
  # ring C (centre 0,0)
  Set-P 'C10' 0 -1;        Set-P 'C5' 0.866 -0.5;  Set-P 'C4' 0.866 0.5
  Set-P 'C3' 0 1;          Set-P 'X' -0.866 0.5;   Set-P 'Cf' -0.866 -0.5
  # benzene A (centre -1.732,0)
  Set-P 'A1' -1.732 -1;    Set-P 'A2' -2.598 -0.5; Set-P 'A3' -2.598 0.5; Set-P 'Ca' -1.732 1
  # pyrrole B
  Set-P 'C2' -0.366 1.93;  Set-P 'N1' -1.366 1.93
  # ring D (centre 0.866,-1.5)
  Set-P 'C9' 0 -2;         Set-P 'C8' 0.866 -2.5;  Set-P 'C7' 1.732 -2;  Set-P 'N6' 1.732 -1
  # substituents
  Set-P 'Me' 2.598 -0.5
  Set-P 'Cc' 0.866 -3.5;   Set-P 'O' 0 -4;         Set-P 'Na' 1.732 -4
  Set-P 'E1a' 1.732 -5;    Set-P 'E1b' 2.598 -5.5; Set-P 'E2a' 2.598 -3.5; Set-P 'E2b' 3.464 -4
  $centres = @{ A = @(($ox - 1.732 * $b), $oy); C = @($ox, $oy); D = @(($ox + 0.866 * $b), ($oy - 1.5 * $b)); B = @(($ox - 0.866 * $b), ($oy + 1.45 * $b)) }
  # bonds: from, to, order, ring centre for the inner second line
  $bonds = @(
    @('C10','C5',1,''), @('C5','C4',1,''), @('C4','C3',1,''), @('C3','X',1,''), @('X','Cf',2,'A'), @('Cf','C10',1,''),
    @('Cf','A1',1,''), @('A1','A2',2,'A'), @('A2','A3',1,''), @('A3','Ca',2,'A'), @('Ca','X',1,''),
    @('C3','C2',2,'B'), @('C2','N1',1,''), @('N1','Ca',1,''),
    @('C5','N6',1,''), @('N6','C7',1,''), @('C7','C8',1,''), @('C8','C9',1,''), @('C9','C10',2,'D'),
    @('N6','Me',1,''), @('C8','Cc',1,''), @('Cc','O',2,'side'), @('Cc','Na',1,''),
    @('Na','E1a',1,''), @('E1a','E1b',1,''), @('Na','E2a',1,''), @('E2a','E2b',1,'')
  )
  $labels = @{ N1 = 'NH'; N6 = 'N'; Na = 'N'; O = 'O' }
  $f = { param($v) [math]::Round($v, 1) }
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.Append('<g class="lsd" stroke="url(#lsdG)" stroke-width="2" stroke-linecap="round" fill="none" filter="url(#lsdglow)">')
  foreach ($bd in $bonds) {
    $p1 = $Pts[$bd[0]]; $p2 = $Pts[$bd[1]]
    $x1 = $p1[0]; $y1 = $p1[1]; $x2 = $p2[0]; $y2 = $p2[1]
    # pull back ends that touch a text label
    $dx = $x2 - $x1; $dy = $y2 - $y1; $len = [math]::Sqrt($dx*$dx + $dy*$dy); $ux = $dx/$len; $uy = $dy/$len
    $g1 = if ($labels.ContainsKey($bd[0])) { 0.38 * $b } else { 0 }; $g2 = if ($labels.ContainsKey($bd[1])) { 0.38 * $b } else { 0 }
    $ax = $x1 + $ux*$g1; $ay = $y1 + $uy*$g1; $bx = $x2 - $ux*$g2; $by = $y2 - $uy*$g2
    [void]$sb.Append("<path d=`"M$(& $f $ax) $(& $f $ay) L$(& $f $bx) $(& $f $by)`"/>")
    if ($bd[2] -eq 2) {
      if ($bd[3] -eq 'side') { $nx = -$uy; $ny = $ux; $o = 0.16 * $b
        [void]$sb.Append("<path d=`"M$(& $f ($ax+$nx*$o)) $(& $f ($ay+$ny*$o)) L$(& $f ($bx+$nx*$o)) $(& $f ($by+$ny*$o))`"/>")
      } else { $c = $centres[$bd[3]]
        $mx = ($x1+$x2)/2; $my = ($y1+$y2)/2; $vx = $c[0]-$mx; $vy = $c[1]-$my; $vl = [math]::Sqrt($vx*$vx+$vy*$vy); $o = 0.2 * $b
        $sx = $vx/$vl*$o; $sy = $vy/$vl*$o; $sh = 0.18
        $qx1 = $x1 + $dx*$sh + $sx; $qy1 = $y1 + $dy*$sh + $sy; $qx2 = $x2 - $dx*$sh + $sx; $qy2 = $y2 - $dy*$sh + $sy
        [void]$sb.Append("<path d=`"M$(& $f $qx1) $(& $f $qy1) L$(& $f $qx2) $(& $f $qy2)`"/>")
      }
    }
  }
  [void]$sb.Append('</g>')
  foreach ($k in $labels.Keys) {
    $pt = $Pts[$k]; $col = if ($k -eq 'O') { '#ff3cac' } else { '#7cf7ff' }
    [void]$sb.Append("<text x=`"$(& $f $pt[0])`" y=`"$(& $f ($pt[1]+5))`" text-anchor=`"middle`" class=`"atom`" fill=`"$col`">$($labels[$k])</text>")
  }
  [void]$sb.Append("<text x=`"$(& $f ($ox + 0.3*$b))`" y=`"$(& $f ($oy + 3.1*$b))`" text-anchor=`"middle`" class=`"formula`">LSD &#183; C<tspan baseline-shift=`"sub`" font-size=`"8`">20</tspan>H<tspan baseline-shift=`"sub`" font-size=`"8`">25</tspan>N<tspan baseline-shift=`"sub`" font-size=`"8`">3</tspan>O</text>")
  $sb.ToString()
}
