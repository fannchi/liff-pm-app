# Reusable 2500x1686 (2x2 Large) LINE Rich Menu Generator (Windows PowerShell GDI+)
# Usage: powershell -ExecutionPolicy Bypass -File scripts\generate-richmenu.ps1

param(
    [string]$OutputPath = (Join-Path (Split-Path -Parent $PSScriptRoot) "richmenu-tig-workflow.jpg"),
    [string]$CenterBadgeText = "TIG助手 · 專案管理"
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

# 1. Deep navy gradient background
$bgRect = New-Object System.Drawing.Rectangle(0, 0, $W, $H)
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $bgRect,
    [System.Drawing.Color]::FromArgb(255, 7, 23, 51),
    [System.Drawing.Color]::FromArgb(255, 11, 35, 76),
    35.0
)
$g.FillRectangle($bgBrush, $bgRect)
$bgBrush.Dispose()

# Soft corner accent glows
Draw-RadialGlow $g 450 320 680 ([System.Drawing.Color]::FromArgb(65, 38, 132, 255))
Draw-RadialGlow $g 2050 340 650 ([System.Drawing.Color]::FromArgb(52, 6, 199, 85))
Draw-RadialGlow $g 450 1380 650 ([System.Drawing.Color]::FromArgb(46, 245, 158, 11))
Draw-RadialGlow $g 2050 1360 680 ([System.Drawing.Color]::FromArgb(58, 139, 92, 246))

# Subtle geometric dot grid
$dotBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(16, 255, 255, 255))
for ($gx = 36; $gx -lt $W; $gx += 56) {
    for ($gy = 36; $gy -lt $H; $gy += 56) {
        $g.FillEllipse($dotBrush, $gx, $gy, 4, 4)
    }
}
$dotBrush.Dispose()

# Exact center hairline dividers (x=1250, y=843)
$divPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(42, 255, 255, 255), 2)
$g.DrawLine($divPen, 1250, 0, 1250, $H)
$g.DrawLine($divPen, 0, 843, $W, 843)
$divPen.Dispose()

# Fonts
$fontTitle = New-Object System.Drawing.Font("Microsoft JhengHei", 90, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$fontSub   = New-Object System.Drawing.Font("Microsoft JhengHei", 40, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$fontTag   = New-Object System.Drawing.Font("Segoe UI", 26, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$fontPill  = New-Object System.Drawing.Font("Microsoft JhengHei", 28, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

# Customize these 4 tiles for new projects (strictly aligned to LINE's 2x2 grid)
$tiles = @(
    @{
        Col = 0; Row = 0
        Title = "專案看板"
        Sub   = "即時掌握待辦、進行中與完成進度"
        Tag   = "KANBAN"
        C1    = [System.Drawing.Color]::FromArgb(255, 37, 99, 235)
        C2    = [System.Drawing.Color]::FromArgb(255, 29, 78, 216)
        Light = [System.Drawing.Color]::FromArgb(255, 147, 197, 253)
        Glow  = [System.Drawing.Color]::FromArgb(95, 37, 99, 235)
        Icon  = "kanban"
    },
    @{
        Col = 1; Row = 0
        Title = "建立任務"
        Sub   = "快速指派工作並同步回報聊天室"
        Tag   = "NEW TASK"
        C1    = [System.Drawing.Color]::FromArgb(255, 6, 199, 85)
        C2    = [System.Drawing.Color]::FromArgb(255, 5, 150, 105)
        Light = [System.Drawing.Color]::FromArgb(255, 110, 231, 183)
        Glow  = [System.Drawing.Color]::FromArgb(85, 6, 199, 85)
        Icon  = "plus"
    },
    @{
        Col = 0; Row = 1
        Title = "工時回報"
        Sub   = "登記每日投入時數與專案進度"
        Tag   = "TIME LOG"
        C1    = [System.Drawing.Color]::FromArgb(255, 245, 158, 11)
        C2    = [System.Drawing.Color]::FromArgb(255, 217, 119, 6)
        Light = [System.Drawing.Color]::FromArgb(255, 252, 211, 77)
        Glow  = [System.Drawing.Color]::FromArgb(85, 245, 158, 11)
        Icon  = "clock"
    },
    @{
        Col = 1; Row = 1
        Title = "待審簽核"
        Sub   = "線上核准請款與專案變更申請"
        Tag   = "APPROVALS"
        C1    = [System.Drawing.Color]::FromArgb(255, 139, 92, 246)
        C2    = [System.Drawing.Color]::FromArgb(255, 109, 40, 217)
        Light = [System.Drawing.Color]::FromArgb(255, 196, 181, 253)
        Glow  = [System.Drawing.Color]::FromArgb(90, 139, 92, 246)
        Icon  = "approve"
    }
)

$whiteBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$subBrush   = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 226, 232, 240))

foreach ($t in $tiles) {
    $cellX = $t.Col * 1250
    $cellY = $t.Row * 843
    $padX = 64
    $padY = 56
    $cx = $cellX + $padX
    $cy = $cellY + $padY
    $cw = 1250 - ($padX * 2)
    $ch = 843 - ($padY * 2)

    # Soft card drop shadow
    $shadowPath = New-RoundedRectPath ($cx + 6) ($cy + 14) $cw $ch 44
    $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(75, 2, 8, 22))
    $g.FillPath($shadowBrush, $shadowPath)
    $shadowBrush.Dispose()
    $shadowPath.Dispose()

    # Glassmorphic card background
    $cardPath = New-RoundedRectPath $cx $cy $cw $ch 44
    $cardRect = New-Object System.Drawing.RectangleF($cx, $cy, $cw, $ch)
    $cardBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        $cardRect,
        [System.Drawing.Color]::FromArgb(22, 255, 255, 255),
        [System.Drawing.Color]::FromArgb(7, 255, 255, 255),
        125.0
    )
    $g.FillPath($cardBrush, $cardPath)
    $cardBrush.Dispose()

    # Card border
    $cardPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(46, 255, 255, 255), 2.5)
    $g.DrawPath($cardPen, $cardPath)
    $cardPen.Dispose()

    # Top accent bar
    $accentBarPath = New-RoundedRectPath ($cx + 72) $cy ($cw - 144) 10 5
    $accentBarRect = New-Object System.Drawing.RectangleF(($cx + 72), $cy, ($cw - 144), 10)
    $accentBarBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($accentBarRect, $t.C1, $t.Light, 0.0)
    $g.FillPath($accentBarBrush, $accentBarPath)
    $accentBarBrush.Dispose()
    $accentBarPath.Dispose()
    $cardPath.Dispose()

    # Icon badge glow & box
    $iconX = $cx + 74
    $iconY = $cy + 78
    $iconSize = 186
    Draw-RadialGlow $g ($iconX + $iconSize / 2) ($iconY + $iconSize / 2) 175 $t.Glow

    $iconPath = New-RoundedRectPath $iconX $iconY $iconSize $iconSize 42
    $iconRect = New-Object System.Drawing.RectangleF($iconX, $iconY, $iconSize, $iconSize)
    $iconBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($iconRect, $t.C1, $t.C2, 135.0)
    $g.FillPath($iconBrush, $iconPath)
    $iconBrush.Dispose()
    $iconBorderPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(130, $t.Light.R, $t.Light.G, $t.Light.B), 3)
    $g.DrawPath($iconBorderPen, $iconPath)
    $iconBorderPen.Dispose()
    $iconPath.Dispose()

    # Vector icon
    $ip = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 8.5)
    $ip.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $ip.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
    $ip.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $icx = $iconX + $iconSize / 2
    $icy = $iconY + $iconSize / 2

    if ($t.Icon -eq "kanban") {
        $p = New-RoundedRectPath ($icx - 46) ($icy - 40) 92 80 12
        $g.DrawPath($ip, $p); $p.Dispose()
        $g.DrawLine($ip, ($icx - 15), ($icy - 40), ($icx - 15), ($icy + 40))
        $g.DrawLine($ip, ($icx + 15), ($icy - 40), ($icx + 15), ($icy + 40))
        $g.DrawLine($ip, ($icx - 15), ($icy - 4),  ($icx + 15), ($icy - 4))
    } elseif ($t.Icon -eq "plus") {
        $p = New-RoundedRectPath ($icx - 44) ($icy - 44) 88 88 18
        $g.DrawPath($ip, $p); $p.Dispose()
        $g.DrawLine($ip, $icx, ($icy - 22), $icx, ($icy + 22))
        $g.DrawLine($ip, ($icx - 22), $icy, ($icx + 22), $icy)
    } elseif ($t.Icon -eq "clock") {
        $g.DrawEllipse($ip, ($icx - 44), ($icy - 44), 88, 88)
        $g.DrawLine($ip, $icx, ($icy - 24), $icx, ($icy + 2))
        $g.DrawLine($ip, $icx, ($icy + 2), ($icx + 20), ($icy + 14))
    } elseif ($t.Icon -eq "approve") {
        $p = New-RoundedRectPath ($icx - 44) ($icy - 40) 84 84 14
        $g.DrawPath($ip, $p); $p.Dispose()
        $g.DrawLine($ip, ($icx - 20), ($icy + 2), ($icx - 4), ($icy + 18))
        $g.DrawLine($ip, ($icx - 4), ($icy + 18), ($icx + 26), ($icy - 16))
    }
    $ip.Dispose()

    # Top-right tag pill
    $tagSize = $g.MeasureString($t.Tag, $fontTag)
    $tagW = [math]::Ceiling($tagSize.Width) + 52
    $tagH = 58
    $tagX = $cx + $cw - 74 - $tagW
    $tagY = $cy + 90
    $tagPath = New-RoundedRectPath $tagX $tagY $tagW $tagH 29
    $tagBgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24, 255, 255, 255))
    $g.FillPath($tagBgBrush, $tagPath)
    $tagBgBrush.Dispose()
    $tagPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(52, 255, 255, 255), 2)
    $g.DrawPath($tagPen, $tagPath)
    $tagPen.Dispose()
    $tagPath.Dispose()

    $tagTextBrush = New-Object System.Drawing.SolidBrush($t.Light)
    $sfCenter = New-Object System.Drawing.StringFormat
    $sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
    $sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center
    $tagRect = New-Object System.Drawing.RectangleF($tagX, ($tagY + 1), $tagW, $tagH)
    $g.DrawString($t.Tag, $fontTag, $tagTextBrush, $tagRect, $sfCenter)
    $tagTextBrush.Dispose()
    $sfCenter.Dispose()

    # Title & subtitle
    $titleX = $cx + 72
    $titleY = $cy + 432
    $g.DrawString($t.Title, $fontTitle, $whiteBrush, $titleX, $titleY)
    $subY = $cy + 568
    $g.DrawString($t.Sub, $fontSub, $subBrush, ($titleX + 4), $subY)

    # Right circular arrow
    $arSize = 78
    $arX = $cx + $cw - 74 - $arSize
    $arY = $cy + 474
    $arBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(26, 255, 255, 255))
    $g.FillEllipse($arBg, $arX, $arY, $arSize, $arSize)
    $arBg.Dispose()
    $arPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(58, 255, 255, 255), 2.5)
    $g.DrawEllipse($arPen, $arX, $arY, $arSize, $arSize)
    $arPen.Dispose()

    $arrowPen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, 5.5)
    $arrowPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $arrowPen.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
    $arrowPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $acx = $arX + $arSize / 2
    $acy = $arY + $arSize / 2
    $g.DrawLine($arrowPen, ($acx - 16), $acy, ($acx + 15), $acy)
    $g.DrawLine($arrowPen, ($acx + 3), ($acy - 12), ($acx + 15), $acy)
    $g.DrawLine($arrowPen, ($acx + 3), ($acy + 12), ($acx + 15), $acy)
    $arrowPen.Dispose()
}

# Center brand pill
$pillW = 390
$pillH = 74
$pillX = ($W - $pillW) / 2
$pillY = ($H - $pillH) / 2
$pillPath = New-RoundedRectPath $pillX $pillY $pillW $pillH 37
$pillShadow = New-RoundedRectPath $pillX ($pillY + 6) $pillW $pillH 37
$pillShadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 2, 8, 22))
$g.FillPath($pillShadowBrush, $pillShadow)
$pillShadowBrush.Dispose()
$pillShadow.Dispose()

$pillBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 10, 31, 68))
$g.FillPath($pillBg, $pillPath)
$pillBg.Dispose()
$pillBorder = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(130, 148, 197, 255), 3)
$g.DrawPath($pillBorder, $pillPath)
$pillBorder.Dispose()
$pillPath.Dispose()

$dotGlow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(70, 6, 199, 85))
$g.FillEllipse($dotGlow, ($pillX + 28), ($pillY + 21), 32, 32)
$dotGlow.Dispose()
$greenDot = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 6, 199, 85))
$g.FillEllipse($greenDot, ($pillX + 35), ($pillY + 28), 18, 18)
$greenDot.Dispose()

$sfPill = New-Object System.Drawing.StringFormat
$sfPill.Alignment = [System.Drawing.StringAlignment]::Near
$sfPill.LineAlignment = [System.Drawing.StringAlignment]::Center
$pillTextBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 241, 245, 249))
$pillTextRect = New-Object System.Drawing.RectangleF(($pillX + 68), ($pillY + 1), ($pillW - 80), $pillH)
$g.DrawString($CenterBadgeText, $fontPill, $pillTextBrush, $pillTextRect, $sfPill)
$pillTextBrush.Dispose()
$sfPill.Dispose()

# Save as high-quality JPEG (exact 2500x1686, <= 1 MB)
$jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$encParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
$encParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]92)

$bmp.Save($OutputPath, $jpegCodec, $encParams)

$whiteBrush.Dispose()
$subBrush.Dispose()
$fontTitle.Dispose()
$fontSub.Dispose()
$fontTag.Dispose()
$fontPill.Dispose()
$g.Dispose()
$bmp.Dispose()

$fi = Get-Item $OutputPath
Write-Output "Saved: $($fi.FullName) (${W}x${H}, $([math]::Round($fi.Length / 1024, 1)) KB)"
