# Aurora Linux — assets de Plymouth (dev, Windows/PowerShell 5.1+)
# Uso: powershell -ExecutionPolicy Bypass -File branding/generate-plymouth.ps1
param(
    [string]$OutDir = (Join-Path $PSScriptRoot 'plymouth')
)

Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function C([string]$hex, [int]$alpha = 255) {
    $h = $hex.TrimStart('#')
    [System.Drawing.Color]::FromArgb(
        $alpha,
        [Convert]::ToInt32($h.Substring(0, 2), 16),
        [Convert]::ToInt32($h.Substring(2, 2), 16),
        [Convert]::ToInt32($h.Substring(4, 2), 16)
    )
}

# ── Fondo 4K ───────────────────────────────────────────────────
$w = 3840; $h = 2160
$bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias

$rect = [System.Drawing.Rectangle]::new(0, 0, $w, $h)
$brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, (C '#03050A'), (C '#071A22'), 70.0)
$blend = [System.Drawing.Drawing2D.ColorBlend]::new(3)
$blend.Colors = @((C '#03050A'), (C '#0A1030'), (C '#071A22'))
$blend.Positions = @(0.0, 0.55, 1.0)
$brush.InterpolationColors = $blend
$g.FillRectangle($brush, $rect)

function Glow([System.Drawing.Graphics]$g, [float]$cx, [float]$cy, [float]$rx, [float]$ry, [System.Drawing.Color]$color, [int]$alpha) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddEllipse($cx - $rx, $cy - $ry, $rx * 2, $ry * 2)
    $pgb = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
    $pgb.CenterPoint = [System.Drawing.PointF]::new($cx, $cy)
    $pgb.CenterColor = [System.Drawing.Color]::FromArgb($alpha, $color.R, $color.G, $color.B)
    $pgb.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(0, $color.R, $color.G, $color.B))
    $pgb.SetSigmaBellShape(0.6)
    $g.FillPath($pgb, $path)
    $pgb.Dispose(); $path.Dispose()
}

Glow $g ($w * 0.22) ($h * 0.35) ($w * 0.28) ($h * 0.30) (C '#7DF9FF') 80
Glow $g ($w * 0.72) ($h * 0.26) ($w * 0.26) ($h * 0.28) (C '#B388FF') 70
Glow $g ($w * 0.55) ($h * 0.80) ($w * 0.30) ($h * 0.20) (C '#7CFFB2') 45

# Cinta de aurora
$pts = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
for ($x = 0; $x -le $w; $x += 20) {
    $t = $x / [float]$w
    $y = ($h * 0.44) + [Math]::Sin($t * 6.2832 + 0.6) * ($h * 0.07) + [Math]::Sin($t * 15.7 + 1.4) * ($h * 0.02)
    $pts.Add([System.Drawing.PointF]::new($x, $y))
}
$path = [System.Drawing.Drawing2D.GraphicsPath]::new()
$path.AddCurve($pts.ToArray(), 0.6)
$penBrush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, (C '#7DF9FF' 30), (C '#B388FF' 0), 0.0)
$pen = [System.Drawing.Pen]::new($penBrush, ($h * 0.05))
$pen.StartCap = 'Round'; $pen.EndCap = 'Round'
$g.DrawPath($pen, $path)
$pen.Dispose(); $penBrush.Dispose(); $path.Dispose()

# Estrellas
$rng = [System.Random]::new(11)
for ($i = 0; $i -lt 1600; $i++) {
    $x = $rng.Next(0, $w); $y = $rng.Next(0, [int]($h * 0.9))
    $a = $rng.Next(10, 90); $s = if ($rng.NextDouble() -lt 0.05) { 3 } else { 1 }
    $g.FillEllipse([System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb($a, 255, 255, 255)), $x, $y, $s, $s)
}

# Viñeta
$vpath = [System.Drawing.Drawing2D.GraphicsPath]::new()
$vpath.AddRectangle($rect)
$vpgb = [System.Drawing.Drawing2D.PathGradientBrush]::new($vpath)
$vpgb.CenterPoint = [System.Drawing.PointF]::new($w / 2, $h / 2)
$vpgb.CenterColor = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)
$vpgb.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(200, 2, 4, 10))
$vpgb.SetSigmaBellShape(0.75)
$g.FillPath($vpgb, $vpath)
$vpgb.Dispose(); $vpath.Dispose()

$g.Dispose()
$bmp.Save((Join-Path $OutDir 'background.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Host 'OK  background.png'

# ── Logo ───────────────────────────────────────────────────────
$size = 480
$logo = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$lg = [System.Drawing.Graphics]::FromImage($logo)
$lg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$lg.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$cx = 240; $cy = 185; $r = 105

# Sin halo relleno: el logo son solo arcos sobre fondo transparente.

# Arcos
$arcs = @(
    @{ Start = 200.0; Sweep = 120.0; Color = '#7DF9FF'; Width = 18 },
    @{ Start = 320.0; Sweep = 120.0; Color = '#B388FF'; Width = 14 },
    @{ Start = 80.0;  Sweep = 90.0;  Color = '#FF7EB6'; Width = 9 }
)
foreach ($a in $arcs) {
    $pen = [System.Drawing.Pen]::new((C $a.Color 235), $a.Width)
    $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
    $lg.DrawArc($pen, $cx - $r, $cy - $r, $r * 2, $r * 2, $a.Start, $a.Sweep)
    $pen.Dispose()
}

# Punto central
$lg.FillEllipse([System.Drawing.SolidBrush]::new((C '#EAF0FF' 235)), $cx - 8, $cy - 8, 16, 16)

# Texto AURORA con tracking
$font = [System.Drawing.Font]::new('Segoe UI', 27, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$text = 'AURORA'
$chars = $text.ToCharArray()
$widths = @()
foreach ($ch in $chars) { $widths += $lg.MeasureString([string]$ch, $font).Width }
$tracking = 11
$total = ($widths | Measure-Object -Sum).Sum + $tracking * ($chars.Count - 1)
$tx = ($size - $total) / 2
$brushText = [System.Drawing.Drawing2D.LinearGradientBrush]::new(
    [System.Drawing.Rectangle]::new([int]$tx, 360, [int]$total, 60),
    (C '#C8D3F5'), (C '#7DF9FF'), 0.0
)
$y = 366
for ($i = 0; $i -lt $chars.Count; $i++) {
    $lg.DrawString([string]$chars[$i], $font, $brushText, $tx, $y)
    $tx += $widths[$i] + $tracking
}

# Subtítulo
$fontSub = [System.Drawing.Font]::new('Segoe UI', 12, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$fmt = [System.Drawing.StringFormat]::new()
$fmt.Alignment = [System.Drawing.StringAlignment]::Center
$lg.DrawString('L I N U X', $fontSub, [System.Drawing.SolidBrush]::new((C '#6B7899' 220)), [float]($size / 2), 410.0, $fmt)

$brushText.Dispose(); $font.Dispose(); $fontSub.Dispose(); $fmt.Dispose()
$lg.Dispose()
$logo.Save((Join-Path $OutDir 'logo.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$logo.Dispose()
Write-Host 'OK  logo.png'

# ── Punto de progreso ─────────────────────────────────────────
$dot = [System.Drawing.Bitmap]::new(16, 16, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$dg = [System.Drawing.Graphics]::FromImage($dot)
$dg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$dg.FillEllipse([System.Drawing.SolidBrush]::new((C '#7DF9FF' 35)), 0, 0, 16, 16)
$dg.FillEllipse([System.Drawing.SolidBrush]::new((C '#7DF9FF' 255)), 4, 4, 8, 8)
$dg.Dispose()
$dot.Save((Join-Path $OutDir 'dot.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$dot.Dispose()
Write-Host 'OK  dot.png'
