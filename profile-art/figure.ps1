# Original character: a hooded, masked man in profile, facing right, in a wide fighting stance.
# He charges the orb at his hip, then thrusts both arms forward to fire the beam.
# Arms are driven by SMIL rotations synced to the banner's 7 s timeline (begin -3.2s like the CSS).
function Get-FigureSvg($T, [double]$L) {
  function Get-Arm([double]$sx, [double]$sy, [string]$id, [string]$tone, [string]$cuff) {
    $ex = $sx + 46
@"
<g class="ua$id">
  <path d="M$($sx-2) $($sy-11) Q$($sx+24) $($sy-14) $($sx+47) $($sy-9) L$($sx+47) $($sy+9) Q$($sx+24) $($sy+13) $($sx-2) $($sy+11) Z" fill="$tone" stroke="url(#rim)" stroke-width="1.3"/>
  <path d="M$($sx+14) $($sy-10) Q$($sx+17) $sy $($sx+14) $($sy+10) M$($sx+30) $($sy-10) Q$($sx+33) $sy $($sx+30) $($sy+10)" stroke="#000" stroke-opacity=".35" stroke-width="1.2" fill="none"/>
  <g class="fa$id">
    <path d="M$ex $($sy-9) Q$($ex+18) $($sy-11) $($ex+34) $($sy-8) L$($ex+34) $($sy+8) Q$($ex+18) $($sy+11) $ex $($sy+9) Z" fill="$tone" stroke="url(#rim)" stroke-width="1.2"/>
    <rect x="$($ex+31)" y="$($sy-9)" width="6" height="18" rx="2" fill="$cuff"/>
    <path d="M$($ex+36) $($sy-8) Q$($ex+49) $($sy-9) $($ex+50) $sy Q$($ex+49) $($sy+9) $($ex+36) $($sy+8) Z" fill="#0b0f1f" stroke="$($T.Cyan)" stroke-width="1.2"/>
    <path d="M$($ex+43) $($sy-6) v12 M$($ex+47) $($sy-5) v10" stroke="$($T.Cyan)" stroke-opacity=".55" stroke-width=".9"/>
  </g>
</g>
"@
  }
  function Get-ArmCss([double]$sx, [double]$sy, [string]$id) {
    $ex = $sx + 46
    ".ua$id { transform-box: view-box; transform-origin: ${sx}px ${sy}px; animation: ua ${L}s infinite; } .fa$id { transform-box: view-box; transform-origin: ${ex}px ${sy}px; animation: fa ${L}s infinite; }"
  }
@"
<!-- original hooded, masked fighter (the anonymous hacker), charging then firing -->
<style>$(Get-ArmCss 110 124 'b') $(Get-ArmCss 120 130 'f')
  @keyframes ua { 0%,29% { transform: rotate(95.8deg); } 34.5%,84% { transform: rotate(15.4deg); } 100% { transform: rotate(95.8deg); } }
  @keyframes fa { 0%,29% { transform: rotate(-62.3deg); } 34.5%,84% { transform: rotate(0deg); } 100% { transform: rotate(-62.3deg); } }
  @keyframes orbmove { 0%,29% { transform: translate(-62px,48px); } 34.5%,84% { transform: translate(0,0); } 100% { transform: translate(-62px,48px); } }
  .orbmove { animation: orbmove ${L}s infinite; }
  .uab,.faf,.uaf,.fab,.orbmove { animation-delay: -3.2s; }
</style>
<g class="fig">
  <ellipse class="figaura" cx="125" cy="178" rx="105" ry="125" fill="url(#figAura)"/>
  $(Get-Arm 110 124 'b' '#0a0e1d' '#1b2244')
  <!-- legs: wide stance -->
  <path d="M86 238 L56 300 L84 300 L106 250 Z" fill="#070a16" stroke="url(#rim)" stroke-width="1.2"/>
  <path d="M120 240 L168 300 L196 300 L142 236 Z" fill="#0b1022" stroke="url(#rim)" stroke-width="1.2"/>
  <!-- torso: hoodie -->
  <path d="M74 262 C 68 226, 70 170, 86 142 C 94 127, 106 120, 122 119 C 140 120, 152 131, 155 150 C 160 186, 154 226, 158 262 Q 116 272 74 262 Z" fill="url(#cloak)" stroke="url(#rim)" stroke-width="2"/>
  <path d="M84 250 Q 116 258 156 250" stroke="#2a3466" stroke-width="5" fill="none"/>
  <path d="M120 206 L156 204 L157 238 Q 136 242 122 236 Z" fill="#0d1328" stroke="#2a3466" stroke-width="1.2"/>
  <path d="M96 150 Q 104 190 98 240 M138 150 Q 132 180 140 200" stroke="#000" stroke-opacity=".35" stroke-width="1.5" fill="none"/>
  <path d="M146 126 L150 160 M152 128 L157 158" stroke="$($T.Text)" stroke-opacity=".75" stroke-width="1.3"/>
  <circle cx="150" cy="162" r="2" fill="$($T.Text)"/><circle cx="157" cy="160" r="2" fill="$($T.Text)"/>
  <!-- hood + head in profile -->
  <path d="M92 124 C 82 96, 92 56, 124 52 C 150 50, 162 72, 160 98 C 159 112, 152 122, 144 128 Q 118 136 92 124 Z" fill="url(#cloak)" stroke="url(#rim)" stroke-width="2"/>
  <path d="M120 66 C 138 62, 152 74, 153 94 C 154 108, 148 118, 140 122 L 126 118 Z" fill="#010208"/>
  <path d="M134 70 Q 152 74 154 94 Q 155 112 141 120 Q 132 100 134 70 Z" fill="url(#maskG)"/>
  <path d="M142 90 L153 91 L152 95 L143 94 Z" class="eyes" fill="$($T.Cyan)" filter="url(#glow)"/>
  <path d="M137 80 h6 l3 3 M140 106 h5 l3 -3" stroke="$($T.Cyan)" stroke-width=".9" fill="none" opacity=".55"/>
  <path d="M100 74 Q 110 64 122 62" stroke="$($T.Purple)" stroke-opacity=".6" stroke-width="2" fill="none"/>
  $(Get-Arm 120 130 'f' '#121936' '#26305c')
</g>
"@
}
