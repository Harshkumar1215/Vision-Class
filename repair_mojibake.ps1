$ErrorActionPreference = 'Stop'

$cp1252 = @{
  0x20AC = 0x80; 0x201A = 0x82; 0x0192 = 0x83; 0x201E = 0x84
  0x2026 = 0x85; 0x2020 = 0x86; 0x2021 = 0x87; 0x02C6 = 0x88
  0x2030 = 0x89; 0x0160 = 0x8A; 0x2039 = 0x8B; 0x0152 = 0x8C
  0x017D = 0x8E; 0x2018 = 0x91; 0x2019 = 0x92; 0x201C = 0x93
  0x201D = 0x94; 0x2022 = 0x95; 0x2013 = 0x96; 0x2014 = 0x97
  0x02DC = 0x98; 0x2122 = 0x99; 0x0161 = 0x9A; 0x203A = 0x9B
  0x0153 = 0x9C; 0x017E = 0x9E; 0x0178 = 0x9F
}

function Repair-Line([string] $line) {
  if ($line -notmatch '[ÂÃàâ]') { return $line }

  $bytes = [System.Collections.Generic.List[byte]]::new()
  foreach ($character in $line.ToCharArray()) {
    $code = [int]$character
    if ($code -le 0xFF) {
      $bytes.Add([byte]$code)
    } elseif ($cp1252.ContainsKey($code)) {
      $bytes.Add([byte]$cp1252[$code])
    } else {
      return $line
    }
  }

  return [System.Text.Encoding]::UTF8.GetString($bytes.ToArray())
}

$targets = @(
  'lib/screens/social_studies_subject_screen.dart'
  'lib/data/class_10/political_science/chapter_01.dart'
  'lib/data/class_10/political_science/chapter_02.dart'
  'lib/data/class_10/political_science/chapter_03.dart'
  'lib/data/class_10/political_science/chapter_04.dart'
  'lib/data/class_10/political_science/chapter_05.dart'
)

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
foreach ($target in $targets) {
  $fullPath = Join-Path (Get-Location) $target
  $lines = [System.IO.File]::ReadAllLines($fullPath)
  $repaired = foreach ($line in $lines) { Repair-Line $line }
  [System.IO.File]::WriteAllLines($fullPath, $repaired, $utf8NoBom)
}
