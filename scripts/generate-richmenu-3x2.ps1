# Reusable 2500x1686 (3x2 Large, 6-Tile) LINE Rich Menu Generator (Windows PowerShell GDI+)
# Usage: powershell -ExecutionPolicy Bypass -File scripts\generate-richmenu-3x2.ps1

param(
    [string]$OutputPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "richmenu-tig-3x2.jpg")
)

Add-Type -AssemblyName System.Drawing

$W = 2500
$H = 1686
$bmp = New-Object System.Drawing.Bitmap($W, $H, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

function New-RoundedRectPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Draw-RadialGlow([System.Drawing.Graphics]$gr, [float]$cx, [float]$cy, [float]$radius, [System.Drawing.Color]$centerColor) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse($cx - $radius, $cy - $radius, $radius * 2, $radius * 2)
    $pgb = New-Object System.Drawing.Drawing2D.PathGradientBrush($path)
    $pgb.CenterColor = $centerColor
    $pgb.SurroundColors = @([System.Drawing.Color]::FromArgb(0, $centerColor.R, $centerColor.G, $centerColor.B))
    $gr.FillPath($pgb, $path)
    $pgb.Dispose()
    $path.Dispose()
}

# 1. Deep executive navy background
$bgRect = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $bgRect,
    [System.Drawing.Color]::FromArgb(255, 7, 22, 49),
    [System.Drawing.Color]::FromArgb(255, 11, 34, 74),
    30.0
)
$g.FillRectangle($bgBrush, $bgRect)
$bgBrush.Dispose()

# Soft ambient radial glows per region
Draw-RadialGlow $g 416  420  520 ([System.Drawing.Color]::FromArgb(56, 37, 99, 235))
Draw-RadialGlow $g 1250 420  520 ([System.Drawing.Color]::FromArgb(46, 6, 199, 85))
Draw-RadialGlow $g 2083 420  520 ([System.Drawing.Color]::FromArgb(50, 14, 165, 233))
Draw-RadialGlow $g 416  1265 520 ([System.Drawing.Color]::FromArgb(46, 245, 158, 11))
Draw-RadialGlow $g 1250 1265 520 ([System.Drawing.Color]::FromArgb(52, 139, 92, 246))
Draw-RadialGlow $g 2083 1265 520 ([System.Drawing.Color]::FromArgb(48, 244, 63, 94))

# Subtle architectural dot matrix
$dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(15, 255, 255, 255))
for ($gx = 32; $gx -lt $W; $gx += 52) {
    for ($gy = 32; $gy -lt $H; $gy += 52) {
        $g.FillEllipse($dotBrush, $gx, $gy, 4, 4)
    }
}
$dotBrush.Dispose()

# Exact 3x2 grid dividers aligned to LINE Large 6-tile template (833.33 x 843)
$colX1 = 833
$colX2 = 1667
$rowY1 = 843

$divPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(42, 255, 255, 255), 2)
$g.DrawLine($divPen, $colX1, 0, $colX1, $H)
$g.DrawLine($divPen, $colX2, 0, $colX2, $H)
$g.DrawLine($divPen, 0, $rowY1, $W, $rowY1)
$divPen.Dispose()

# Subtle intersection node highlights
$nodeBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(120, 147, 197, 253))
foreach ($nx in @($colX1, $colX2)) {
    $g.FillEllipse($nodeBrush, ($nx - 5), ($rowY1 - 5), 10, 10)
}
$nodeBrush.Dispose()

# Fonts
$fontTitle = New-Object System.Drawing.Font("Microsoft JhengHei", 94, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$fontSub   = New-Object System.Drawing.Font("Microsoft JhengHei", 56, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$fontTag   = New-Object System.Drawing.Font("Segoe UI", 24, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

# Define 6 tiles (3 columns x 2 rows)
$tiles = @(
    # Top Row
    @{
        Col = 0; Row = 0
        Title = "專案總覽"
        Sub   = "全局進度追蹤`n與里程碑一覽"
        Tag   = "OVERVIEW"
        C1    = [System.Drawing.Color]::FromArgb(255, 37, 99, 235)
        C2    = [System.Drawing.Color]::FromArgb(255, 29, 78, 216)
        Light = [System.Drawing.Color]::FromArgb(255, 147, 197, 253)
        Glow  = [System.Drawing.Color]::FromArgb(95, 37, 99, 235)
        Icon  = "overview"
    },
    @{
        Col = 1; Row = 0
        Title = "公文起草"
        Sub   = "公文範本套用`n與快速撰擬"
        Tag   = "DOC DRAFT"
        C1    = [System.Drawing.Color]::FromArgb(255, 6, 199, 85)
        C2    = [System.Drawing.Color]::FromArgb(255, 5, 150, 105)
        Light = [System.Drawing.Color]::FromArgb(255, 110, 231, 183)
        Glow  = [System.Drawing.Color]::FromArgb(85, 6, 199, 85)
        Icon  = "draft"
    },
    @{
        Col = 2; Row = 0
        Title = "文件上傳"
        Sub   = "專案檔案歸檔`n與交付提交"
        Tag   = "UPLOAD"
        C1    = [System.Drawing.Color]::FromArgb(255, 14, 165, 233)
        C2    = [System.Drawing.Color]::FromArgb(255, 2, 132, 199)
        Light = [System.Drawing.Color]::FromArgb(255, 125, 211, 252)
        Glow  = [System.Drawing.Color]::FromArgb(90, 14, 165, 233)
        Icon  = "upload"
    },
    # Bottom Row
    @{
        Col = 0; Row = 1
        Title = "圖說查詢"
        Sub   = "工程圖面檢索`n與版本查閱"
        Tag   = "DRAWINGS"
        C1    = [System.Drawing.Color]::FromArgb(255, 245, 158, 11)
        C2    = [System.Drawing.Color]::FromArgb(255, 217, 119, 6)
        Light = [System.Drawing.Color]::FromArgb(255, 252, 211, 77)
        Glow  = [System.Drawing.Color]::FromArgb(85, 245, 158, 11)
        Icon  = "drawings"
    },
    @{
        Col = 1; Row = 1
        Title = "技術標準"
        Sub   = "規範條文查詢`n與品管準則"
        Tag   = "STANDARDS"
        C1    = [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        C2    = [System.Drawing.Color]::FromArgb(255, 109, 40, 217)
        Light = [System.Drawing.Color]::FromArgb(255, 196, 181, 253)
        Glow  = [System.Drawing.Color]::FromArgb(90, 139, 92, 246)
        Icon  = "standards"
    },
    @{
        Col = 2; Row = 1
        Title = "知識圖卡"
        Sub   = "核心重點摘要`n與圖解知識"
        Tag   = "KNOWLEDGE"
        C1    = [System.Drawing.Color]::FromArgb(255, 244, 63, 94)
        C2    = [System.Drawing.Color]::FromArgb(255, 225, 29, 72)
        Light = [System.Drawing.Color]::FromArgb(255, 253, 164, 175)
        Glow  = [System.Drawing.Color]::FromArgb(88, 244, 63, 94)
        Icon  = "knowledge"
    }
)

$whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$subBrush   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 236, 242, 248))
$sfCenter   = New-Object System.Drawing.StringFormat
$sfCenter.Alignment     = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

$colStarts = @(0, 833, 1667)
$colWidths = @(833, 834, 833)

foreach ($t in $tiles) {
    $cellX = $colStarts[$t.Col]
    $cellW = $colWidths[$t.Col]
    $cellY = $t.Row * 843
    $cellH = 843

    $padX = 40
    $padY = 40
    $cx = $cellX + $padX
    $cy = $cellY + $padY
    $cw = $cellW - ($padX * 2)
    $ch = $cellH - ($padY * 2)

    # Soft card drop shadow
    $shadowPath = New-RoundedRectPath ($cx + 5) ($cy + 12) $cw $ch 40
    $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(75, 2, 8, 22))
    $g.FillPath($shadowBrush, $shadowPath)
    $shadowBrush.Dispose()
    $shadowPath.Dispose()

    # Glassmorphic card background
    $cardPath = New-RoundedRectPath $cx $cy $cw $ch 40
    $cardRect = New-Object System.Drawing.RectangleF($cx, $cy, $cw, $ch)
    $cardBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $cardRect,
        [System.Drawing.Color]::FromArgb(24, 255, 255, 255),
        [System.Drawing.Color]::FromArgb(8, 255, 255, 255),
        135.0
    )
    $g.FillPath($cardBrush, $cardPath)
    $cardBrush.Dispose()

    # Card border
    $cardPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(48, 255, 255, 255), 2.5)
    $g.DrawPath($cardPen, $cardPath)
    $cardPen.Dispose()

    # Top accent bar
    $accentBarPath = New-RoundedRectPath ($cx + 90) $cy ($cw - 180) 10 5
    $accentBarRect = New-Object System.Drawing.RectangleF(($cx + 90), $cy, ($cw - 180), 10)
    $accentBarBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($accentBarRect, $t.C1, $t.Light, 0.0)
    $g.FillPath($accentBarBrush, $accentBarPath)
    $accentBarBrush.Dispose()
    $accentBarPath.Dispose()
    $cardPath.Dispose()

    # Centered top micro-pill tag
    $tagSize = $g.MeasureString($t.Tag, $fontTag)
    $tagW = [math]::Ceiling($tagSize.Width) + 46
    $tagH = 44
    $tagX = $cx + ($cw - $tagW) / 2
    $tagY = $cy + 38
    $tagPath = New-RoundedRectPath $tagX $tagY $tagW $tagH 22
    $tagBgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(22, 255, 255, 255))
    $g.FillPath($tagBgBrush, $tagPath)
    $tagBgBrush.Dispose()
    $tagPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(50, 255, 255, 255), 1.8)
    $g.DrawPath($tagPen, $tagPath)
    $tagPen.Dispose()
    $tagPath.Dispose()

    $tagTextBrush = New-Object System.Drawing.SolidBrush($t.Light)
    $tagRect = New-Object System.Drawing.RectangleF($tagX, ($tagY + 1), $tagW, $tagH)
    $g.DrawString($t.Tag, $fontTag, $tagTextBrush, $tagRect, $sfCenter)
    $tagTextBrush.Dispose()

    # Centered glowing icon container
    $iconSize = 186
    $iconX = $cx + ($cw - $iconSize) / 2
    $iconY = $cy + 114
    $icx = $iconX + $iconSize / 2
    $icy = $iconY + $iconSize / 2
    Draw-RadialGlow $g $icx $icy 175 $t.Glow

    $iconPath = New-RoundedRectPath $iconX $iconY $iconSize $iconSize 44
    $iconRect = New-Object System.Drawing.RectangleF($iconX, $iconY, $iconSize, $iconSize)
    $iconBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($iconRect, $t.C1, $t.C2, 135.0)
    $g.FillPath($iconBrush, $iconPath)
    $iconBrush.Dispose()
    $iconBorderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(140, $t.Light.R, $t.Light.G, $t.Light.B), 3)
    $g.DrawPath($iconBorderPen, $iconPath)
    $iconBorderPen.Dispose()
    $iconPath.Dispose()

    # Crisp custom vector icons
    $ip = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 8.5)
    $ip.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $ip.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
    $ip.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

    if ($t.Icon -eq "overview") {
        # 4-panel dashboard grid
        $p1 = New-RoundedRectPath ($icx - 46) ($icy - 46) 38 48 9; $g.DrawPath($ip, $p1); $p1.Dispose()
        $p2 = New-RoundedRectPath ($icx + 8)  ($icy - 46) 38 30 9; $g.DrawPath($ip, $p2); $p2.Dispose()
        $p3 = New-RoundedRectPath ($icx - 46) ($icy + 16) 38 30 9; $g.DrawPath($ip, $p3); $p3.Dispose()
        $p4 = New-RoundedRectPath ($icx + 8)  ($icy - 2)  38 48 9; $g.DrawPath($ip, $p4); $p4.Dispose()
    } elseif ($t.Icon -eq "draft") {
        # Document + clean diagonal pen
        $p = New-RoundedRectPath ($icx - 46) ($icy - 48) 68 96 12; $g.DrawPath($ip, $p); $p.Dispose()
        $g.DrawLine($ip, ($icx - 28), ($icy - 22), ($icx + 2), ($icy - 22))
        $g.DrawLine($ip, ($icx - 28), ($icy + 0),  ($icx - 2), ($icy + 0))
        $g.DrawLine($ip, ($icx - 28), ($icy + 22), ($icx - 10), ($icy + 22))
        # Mask under pen + crisp diagonal pen
        $penMask = New-Object System.Drawing.Pen($t.C1, 16)
        $penMask.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $penMask.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
        $g.DrawLine($penMask, ($icx + 8), ($icy + 30), ($icx + 44), ($icy - 6))
        $penMask.Dispose()
        $g.DrawLine($ip, ($icx + 8), ($icy + 30), ($icx + 44), ($icy - 6))
        $g.DrawLine($ip, ($icx + 32), ($icy - 18), ($icx + 48), ($icy - 2))
    } elseif ($t.Icon -eq "upload") {
        # Upward arrow + tray
        $g.DrawLine($ip, $icx, ($icy + 18), $icx, ($icy - 42))
        $g.DrawLine($ip, ($icx - 26), ($icy - 16), $icx, ($icy - 42))
        $g.DrawLine($ip, ($icx + 26), ($icy - 16), $icx, ($icy - 42))
        # Bottom upload tray
        $trayPath = New-Object System.Drawing.Drawing2D.GraphicsPath
        $trayPath.AddLine(($icx - 46), ($icy + 16), ($icx - 46), ($icy + 38))
        $trayPath.AddArc(($icx - 46), ($icy + 24), 24, 24, 90, 90)
        $trayPath.Dispose()
        $g.DrawLine($ip, ($icx - 46), ($icy + 18), ($icx - 46), ($icy + 38))
        $g.DrawLine($ip, ($icx - 46), ($icy + 38), ($icx + 46), ($icy + 38))
        $g.DrawLine($ip, ($icx + 46), ($icy + 18), ($icx + 46), ($icy + 38))
    } elseif ($t.Icon -eq "drawings") {
        # Blueprint sheet + clean masked magnifying glass
        $p = New-RoundedRectPath ($icx - 48) ($icy - 46) 76 80 11; $g.DrawPath($ip, $p); $p.Dispose()
        $g.DrawLine($ip, ($icx - 32), ($icy - 20), ($icx + 10), ($icy - 20))
        $g.DrawLine($ip, ($icx - 32), ($icy + 0),  ($icx - 10), ($icy + 0))
        $g.DrawLine($ip, ($icx - 10), ($icy - 20), ($icx - 10), ($icy + 14))
        # Masked magnifier lens at bottom-right
        $lensFill = New-Object System.Drawing.SolidBrush($t.C2)
        $g.FillEllipse($lensFill, ($icx + 0), ($icy + 0), 40, 40)
        $lensFill.Dispose()
        $g.DrawEllipse($ip, ($icx + 2), ($icy + 2), 36, 36)
        $g.DrawLine($ip, ($icx + 33), ($icy + 33), ($icx + 48), ($icy + 48))
    } elseif ($t.Icon -eq "standards") {
        # Shield with checkmark (compliance & technical standards)
        $shield = New-Object System.Drawing.Drawing2D.GraphicsPath
        $pts = @(
            (New-Object System.Drawing.PointF($icx, ($icy - 50))),
            (New-Object System.Drawing.PointF(($icx + 42), ($icy - 32))),
            (New-Object System.Drawing.PointF(($icx + 42), ($icy + 4))),
            (New-Object System.Drawing.PointF(($icx + 28), ($icy + 32))),
            (New-Object System.Drawing.PointF($icx, ($icy + 50))),
            (New-Object System.Drawing.PointF(($icx - 28), ($icy + 32))),
            (New-Object System.Drawing.PointF(($icx - 42), ($icy + 4))),
            (New-Object System.Drawing.PointF(($icx - 42), ($icy - 32)))
        )
        $shield.AddPolygon($pts)
        $g.DrawPath($ip, $shield)
        $shield.Dispose()
        # Checkmark inside shield
        $g.DrawLine($ip, ($icx - 18), ($icy + 2), ($icx - 4), ($icy + 16))
        $g.DrawLine($ip, ($icx - 4), ($icy + 16), ($icx + 22), ($icy - 14))
    } elseif ($t.Icon -eq "knowledge") {
        # Stacked knowledge cards + lightbulb/spark
        $pBack = New-RoundedRectPath ($icx - 34) ($icy - 48) 76 72 12; $g.DrawPath($ip, $pBack); $pBack.Dispose()
        $cardFill = New-Object System.Drawing.SolidBrush($t.C1)
        $pFront = New-RoundedRectPath ($icx - 48) ($icy - 26) 76 74 12
        $g.FillPath($cardFill, $pFront)
        $g.DrawPath($ip, $pFront)
        $pFront.Dispose()
        $cardFill.Dispose()
        # Lines & spark dot on front card
        $g.DrawLine($ip, ($icx - 30), ($icy - 2),  ($icx + 10), ($icy - 2))
        $g.DrawLine($ip, ($icx - 30), ($icy + 20), ($icx - 2),  ($icy + 20))
    }
    $ip.Dispose()

    # Centered Title
    $titleRect = New-Object System.Drawing.RectangleF($cx, ($cy + 338), $cw, 118)
    $g.DrawString($t.Title, $fontTitle, $whiteBrush, $titleRect, $sfCenter)

    # Centered 2-line Subtitle (large & legible on mobile)
    $subLines = $t.Sub -split "`n"
    $subStartY = $cy + 478
    $subLineH  = 78
    for ($li = 0; $li -lt $subLines.Count; $li++) {
        $lineRect = New-Object System.Drawing.RectangleF(($cx + 24), ($subStartY + ($li * $subLineH)), ($cw - 48), $subLineH)
        $g.DrawString($subLines[$li], $fontSub, $subBrush, $lineRect, $sfCenter)
    }

    # Subtle bottom indicator bar
    $indW = 72
    $indH = 6
    $indX = $cx + ($cw - $indW) / 2
    $indY = $cy + $ch - 44
    $indPath = New-RoundedRectPath $indX $indY $indW $indH 3
    $indBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, $t.Light.R, $t.Light.G, $t.Light.B))
    $g.FillPath($indBrush, $indPath)
    $indBrush.Dispose()
    $indPath.Dispose()
}

# Save as high-quality JPEG (exact 2500x1686, well under LINE's 1 MB limit)
$jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$encParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
$encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]92)

$bmp.Save($OutputPath, $jpegCodec, $encParams)

$whiteBrush.Dispose()
$subBrush.Dispose()
$sfCenter.Dispose()
$fontTitle.Dispose()
$fontSub.Dispose()
$fontTag.Dispose()
$g.Dispose()
$bmp.Dispose()

$fi = Get-Item $OutputPath
Write-Output "Saved: $($fi.FullName)"
Write-Output "Dimensions: ${W}x${H}"
Write-Output "Size: $($fi.Length) bytes ($([math]::Round($fi.Length / 1024, 1)) KB)"
