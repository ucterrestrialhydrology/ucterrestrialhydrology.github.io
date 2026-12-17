# Makes web-sized copies of your original images under the names the pages use.
# Originals in images\ are never changed. Re-run after adding or replacing a photo:
#   powershell -ExecutionPolicy Bypass -File tools\prepare-images.ps1
# To use a different photo for a slot, change the right-hand file name below.

Add-Type -AssemblyName System.Drawing
$dir = Join-Path $PSScriptRoot "..\images" | Resolve-Path
$maxSize = 1600   # longest side in pixels

# page file name  =  your original file name
$map = [ordered]@{
  # Home
  "hero-home.jpg"                 = "prairie-679014_960_720.jpg"
  "area-remote-sensing.jpg"       = "landsatlooks.jpg"
  "area-rivers.jpg"               = "pexels-pixabay-206660.jpg"
  "area-hydrologic-models.png"    = "hydrologic model_v3.png"
  "area-arctic.jpg"               = "mountains-g4f7c7b690_1920.jpg"
  "area-data-technology.jpg"      = "pexels-tara-winstead-8386440.jpg"
  "area-fieldwork.jpg"            = "IMG_4450.JPG"
  # Projects
  "project-ohio-hab.png"          = "figure1_v3.tiff"
  "project-global-discharge.png"  = "map32.tiff"
  "project-water-quality.png"     = "Picture3.png"
  "project-river-width.jpg"       = "wrcr26167-fig-0003-m_edited.jpg"
  "project-rs-discharge.jpg"      = "wrcr24163-fig-0002-m.jpg"
  "project-climate.jpg"           = "sblter_Gaviota-runoff.jpg"
  # Data
  "data-radr.jpg"                 = "Figure3_main_tif_edited.jpg"
  "data-glow.png"                 = "cover image 1.png"
  "data-clear-tp.png"             = "ercae4f60f2_hr_2_cropped.png"
  # Large versions of the Projects/Data figures: loaded only when a figure is clicked
  "large-ohio-hab.png"            = "figure1_v3.tiff"
  "large-global-discharge.png"    = "map32.tiff"
  "large-water-quality.png"       = "Picture3.png"
  "large-river-width.jpg"         = "wrcr26167-fig-0003-m_edited.jpg"
  "large-rs-discharge.jpg"        = "wrcr24163-fig-0002-m.jpg"
  "large-radr.jpg"                = "Figure3_main_tif_edited.jpg"
  "large-glow.png"                = "cover image 1.png"
  "large-clear-tp.png"            = "ercae4f60f2_hr_2_cropped.png"
  # Page banners
  "banner-data.jpg"               = "alaska-g1c969e739_1920.jpg"
  "banner-news.jpg"               = "zanskar-river-ge755a0661_1920.jpg"
  "banner-team.jpg"               = "yellow river.jpg"
  "banner-join.jpg"               = "IMG_0561.JPG"
  # Team
  "icon-google-scholar.png" = "gscholar.png"
  "team-dongmei-feng.jpg"         = "0304_crop1.jpg"
  "team-jonathan-flores.jpg"      = "lab_photo.jpg"
  "team-haiping-ai.jpg"           = "IMG_7427.jpeg"
  "team-pradeep-ramtel.jpg"       = "IMG_2671.JPG"
  "team-praval-devkota.jpg"       = "praval_photo.JPG"
  "team-sumit-mahato.jpg"         = "1692135178024.jpg"
  "team-suraj-khatri.jpg"         = "4E8096C3-CC14-4EBE-BB77-B09368E59DB0 (1).JPG"
  "team-abhinav-gupta.jpg"        = "PXL_20230528_182010087_edited.jpg"
  "team-aakriti-regmi.jpg"        = "regmiai_mail.uc.edu-2 2.jpg"
  "team-catherine-gottsacker.jpg" = "Catherine_Headshot.jpg"
  "team-aaditya-bhattarai.png"    = "Capture.PNG"
  # Photo gallery (same order as the old Photos page)
  "photo-01.jpg" = "20230504_151642809_iOS.jpg"
  "photo-02.jpg" = "20230504_144018876_iOS.jpg"
  "photo-03.jpg" = "20230504_134130606_iOS.jpg"
  "photo-04.jpg" = "PXL_20221025_141924516.MP.jpg"
  "photo-05.jpg" = "Dam drone platform setup.jpg"
  "photo-06.jpg" = "platform in water.jpg"
  "photo-07.jpg" = "IMG_1970.jpg"
  "photo-08.jpg" = "20230504_144707161_iOS.jpg"
  "photo-09.jpg" = "IMG_1955.jpg"
  "photo-10.jpg" = "20230504_141010635_iOS.jpg"
  "photo-11.jpg" = "20230504_130423513_iOS.jpg"
}

$jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
$params = New-Object System.Drawing.Imaging.EncoderParameters 1
$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 85L

$missing = @()
foreach ($target in $map.Keys) {
  $src = $map[$target]
  if (-not $src -or -not (Test-Path (Join-Path $dir $src))) { $missing += $target; continue }
  $img = [System.Drawing.Image]::FromFile((Join-Path $dir $src))
  # Apply the camera's rotation flag so phone photos are upright.
  if ($img.PropertyIdList -contains 0x0112) {
    switch ([int]$img.GetPropertyItem(0x0112).Value[0]) {
      3 { $img.RotateFlip("Rotate180FlipNone") }
      6 { $img.RotateFlip("Rotate90FlipNone") }
      8 { $img.RotateFlip("Rotate270FlipNone") }
    }
  }
  # Full-width banners get more pixels so they stay sharp on large/high-resolution screens.
  $limit = $maxSize
  if ($target -match '^(hero-|banner-|area-rivers|area-arctic)') { $limit = 2560 }
  if ($target -match '^large-') { $limit = 2800 }
  $scale = [math]::Min(1.0, $limit / [math]::Max($img.Width, $img.Height))
  $w = [int]($img.Width * $scale); $h = [int]($img.Height * $scale)
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = "HighQualityBicubic"
  if ($target.EndsWith(".jpg")) { $g.Clear([System.Drawing.Color]::White) }
  $g.DrawImage($img, 0, 0, $w, $h)
  $out = Join-Path $dir $target
  if ($target.EndsWith(".png")) { $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png) }
  else { $bmp.Save($out, $jpegCodec, $params) }
  $g.Dispose(); $bmp.Dispose(); $img.Dispose()
  "{0,-32} <- {1}  ({2:N0} KB)" -f $target, $src, ((Get-Item $out).Length / 1KB)
}

# Publish only the web copies: everything else in images\ stays on your computer.
$ignore = @("# Generated by tools/prepare-images.ps1: only web-sized images are published", "images/*")
$ignore += $map.Keys | ForEach-Object { "!images/$_" }
# Hand-made files in images\ that are published as they are (not resized above).
$ignore += @("icon-uc.svg") | ForEach-Object { "!images/$_" }
$ignore += @("", "CLAUDE.md", ".claude/")
Set-Content -Path (Join-Path $PSScriptRoot "..\.gitignore") -Value $ignore -Encoding ascii

if ($missing.Count) {
  ""
  "Still missing (add the original to images\ and fill in its name above):"
  $missing | ForEach-Object { "  $_" }
}
