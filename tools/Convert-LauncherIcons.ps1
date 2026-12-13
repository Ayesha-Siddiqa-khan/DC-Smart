# Run from the repository root. Convert the supplied PNG to native launcher sizes.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$source = [Drawing.Image]::FromFile((Resolve-Path 'assets/DC Smart Municipal Billing Icon.png').Path)
function Get-LauncherPng([int]$size) {
    $bitmap = [Drawing.Bitmap]::new($size, $size)
    $graphics = [Drawing.Graphics]::FromImage($bitmap)
    $stream = [IO.MemoryStream]::new()
    try {
        $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.DrawImage($source, 0, 0, $size, $size)
        $bitmap.Save($stream, [Drawing.Imaging.ImageFormat]::Png)
        return ,$stream.ToArray()
    } finally {
        $graphics.Dispose()
        $bitmap.Dispose()
        $stream.Dispose()
    }
}
try {
    $sizes = @{mdpi=48; hdpi=72; xhdpi=96; xxhdpi=144; xxxhdpi=192}
    foreach ($density in $sizes.Keys) {
        $file = "android/app/src/main/res/mipmap-$density/ic_launcher.png"
        [IO.File]::WriteAllBytes((Join-Path $PWD $file), (Get-LauncherPng $sizes[$density]))
    }
    foreach ($size in 192,512) {
        foreach ($name in 'Icon','Icon-maskable') {
            [IO.File]::WriteAllBytes((Join-Path $PWD "web/icons/$name-$size.png"), (Get-LauncherPng $size))
        }
    }
    [IO.File]::WriteAllBytes((Join-Path $PWD 'web/favicon.png'), (Get-LauncherPng 48))
    # Windows ICO directory followed by one PNG per native DPI size.
    $frames = 16,20,24,32,40,48,64,96,128,256
    $stream = [IO.MemoryStream]::new()
    $writer = [IO.BinaryWriter]::new($stream)
    try {
        $writer.Write([uint16]0)
        $writer.Write([uint16]1)
        $writer.Write([uint16]$frames.Count)
        $offset = 6 + 16 * $frames.Count
        $images = @{}
        foreach ($size in $frames) {
            $images[$size] = Get-LauncherPng $size
            $writer.Write([byte]($size % 256))
            $writer.Write([byte]($size % 256))
            $writer.Write([uint16]0)
            $writer.Write([uint16]1)
            $writer.Write([uint16]32)
            $writer.Write([uint32]$images[$size].Length)
            $writer.Write([uint32]$offset)
            $offset += $images[$size].Length
        }
        foreach ($size in $frames) { $writer.Write([byte[]]$images[$size]) }
        [IO.File]::WriteAllBytes((Join-Path $PWD 'windows/runner/resources/app_icon.ico'), $stream.ToArray())
    } finally {
        $writer.Dispose()
        $stream.Dispose()
    }
} finally {
    $source.Dispose()
}
