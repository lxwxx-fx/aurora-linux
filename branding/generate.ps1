# Aurora Linux — generador de fondos (dev, Windows/PowerShell 5.1+)
# Uso: powershell -ExecutionPolicy Bypass -File branding/generate.ps1
param(
    [string]$OutDir = (Join-Path $PSScriptRoot 'wallpaper')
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

function New-Base([System.Drawing.Graphics]$g, [int]$w, [int]$h, [System.Drawing.Color]$a, [System.Drawing.Color]$b, [System.Drawing.Color]$c) {
    $rect = [System.Drawing.Rectangle]::new(0, 0, $w, $h)
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, $a, $c, 70.0)
    $blend = [System.Drawing.Drawing2D.ColorBlend]::new(3)
    $blend.Colors = @($a, $b, $c)
    $blend.Positions = @(0.0, 0.55, 1.0)
    $brush.InterpolationColors = $blend
    $g.FillRectangle($brush, $rect)
    $brush.Dispose()
}

function New-Glow([System.Drawing.Graphics]$g, [float]$cx, [float]$cy, [float]$rx, [float]$ry, [System.Drawing.Color]$color, [int]$alpha) {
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

function New-Ribbon([System.Drawing.Graphics]$g, [int]$w, [int]$h, [float]$yBase, [float]$amp, [float]$phase, [float]$penWidth, [System.Drawing.Color]$ca, [System.Drawing.Color]$cb, [int]$alpha) {
    $pts = New-Object 'System.Collections.Generic.List[System.Drawing.PointF]'
    for ($x = 0; $x -le $w; $x += 10) {
        $t = $x / [float]$w
        $y = $yBase + [Math]::Sin($t * 6.2832 + $phase) * $amp + [Math]::Sin($t * 15.708 + $phase * 1.7) * ($amp * 0.32)
        $pts.Add([System.Drawing.PointF]::new($x, $y))
    }
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddCurve($pts.ToArray(), 0.6)
    $rect = [System.Drawing.Rectangle]::new(0, 0, $w, $h)
    $aCol = [System.Drawing.Color]::FromArgb($alpha, $ca.R, $ca.G, $ca.B)
    $bCol = [System.Drawing.Color]::FromArgb(0, $cb.R, $cb.G, $cb.B)
    $brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, $aCol, $bCol, 0.0)
    $pen = [System.Drawing.Pen]::new($brush, $penWidth)
    $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $pen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawPath($pen, $path)
    $pen.Dispose(); $brush.Dispose(); $path.Dispose()
}

function New-Stars([System.Drawing.Graphics]$g, [int]$w, [int]$h, [int]$count, [int]$seed) {
    $rng = [System.Random]::new($seed)
    $star = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::White)
    for ($i = 0; $i -lt $count; $i++) {
        $x = $rng.Next(0, $w); $y = $rng.Next(0, [int]($h * 0.9))
        $a = $rng.Next(10, 120)
        $s = if ($rng.NextDouble() -lt 0.05) { $rng.Next(2, 4) } else { 1 }
        $star.Color = [System.Drawing.Color]::FromArgb($a, 255, 255, 255)
        $g.FillEllipse($star, $x, $y, $s, $s)
    }
    $star.Dispose()
}

function New-Vignette([System.Drawing.Graphics]$g, [int]$w, [int]$h) {
    $rect = [System.Drawing.Rectangle]::new(0, 0, $w, $h)
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $path.AddRectangle($rect)
    $pgb = [System.Drawing.Drawing2D.PathGradientBrush]::new($path)
    $pgb.CenterPoint = [System.Drawing.PointF]::new($w / 2, $h / 2)
    $pgb.CenterColor = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)
    $pgb.SurroundColors = [System.Drawing.Color[]]@([System.Drawing.Color]::FromArgb(190, 3, 5, 12))
    $pgb.SetSigmaBellShape(0.75)
    $g.FillPath($pgb, $path)
    $pgb.Dispose(); $path.Dispose()
}

function New-Wallpaper([string]$file, [int]$w, [int]$h, [string]$bgTop, [string]$bgMid, [string]$bgBot, [string[]]$accents, [int]$seed) {
    $bmp = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

    New-Base $g $w $h (C $bgTop) (C $bgMid) (C $bgBot)

    $c1 = C $accents[0]
    $c2 = C $accents[1]
    $c3 = C $accents[2]

    New-Glow $g ($w * 0.22) ($h * 0.35) ($w * 0.28) ($h * 0.30) $c1 95
    New-Glow $g ($w * 0.72) ($h * 0.26) ($w * 0.26) ($h * 0.28) $c2 85
    New-Glow $g ($w * 0.55) ($h * 0.78) ($w * 0.30) ($h * 0.22) $c3 60

    New-Ribbon $g $w $h ($h * 0.34) ($h * 0.10) 0.4 ($h * 0.16) $c1 $c2 26
    New-Ribbon $g $w $h ($h * 0.40) ($h * 0.08) 1.8 ($h * 0.09) $c2 $c3 34
    New-Ribbon $g $w $h ($h * 0.46) ($h * 0.06) 3.1 ($h * 0.035) $c1 $c1 60
    New-Ribbon $g $w $h ($h * 0.62) ($h * 0.12) 2.4 ($h * 0.13) $c3 $c1 22
    New-Ribbon $g $w $h ($h * 0.67) ($h * 0.07) 4.2 ($h * 0.03) $c2 $c2 45

    New-Stars $g $w $h ([int]($w * $h / 9000)) $seed
    New-Vignette $g $w $h

    $g.Dispose()
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "OK  $file"
}

New-Wallpaper (Join-Path $OutDir 'aurora-01.png') 2560 1440 '#04060D' '#0A1030' '#071A22' @('#7DF9FF', '#B388FF', '#7CFFB2') 7
New-Wallpaper (Join-Path $OutDir 'aurora-02.png') 2560 1440 '#08040D' '#1A0B2E' '#0A0616' @('#FF7EB6', '#B388FF', '#7DF9FF') 19
New-Wallpaper (Join-Path $OutDir 'aurora-03.png') 2560 1440 '#03090C' '#08251F' '#040A14' @('#7CFFB2', '#7DF9FF', '#B388FF') 31

# Fondo del menú GRUB (más oscuro y sobrio)
New-Wallpaper (Join-Path $OutDir 'grub-background.png') 1920 1080 '#03050A' '#080D1E' '#040811' @('#7DF9FF', '#B388FF', '#7CFFB2') 3
