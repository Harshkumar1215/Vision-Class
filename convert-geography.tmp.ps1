$ErrorActionPreference = 'Stop'
$root = 'lib/data/class_10/geography'
$outputs = @{}
function DartString([string]$value) {
  '"' + $value.Replace('\', '\\').Replace('"', '\"').Replace('$', '\$') + '"'
}
foreach ($chapter in 1..4) {
  $suffix = '{0:00}' -f $chapter
  $path = Join-Path $root "chapter_$suffix.dart"
  $source = Get-Content -LiteralPath $path -Raw -Encoding UTF8
  $title = [regex]::Match($source, "title = '([^']+)'").Groups[1].Value
  $lines = [System.Collections.Generic.List[string]]::new()
  $lines.AddRange([string[]]@("import 'geography_mcq.dart';", '', "class Class10GeographyCh$suffix {", "  static const String title = $(DartString $title);", '}', '', "const List<GeographyMcq> chapter${suffix}Questions = ["))
  $clean = ($source -split '\r?\n' | ForEach-Object { $_.Trim().Replace('**', '').TrimEnd('\').Trim() }) -join "`n"
  $pattern = '(?m)^(?:प्रश्न\s+)?(\d+)\. (.+)\n+(?:A\.|\(A\)) (.+)\n(?:B\.|\(B\)) (.+)\n(?:C\.|\(C\)) (.+)\n(?:D\.|\(D\)) (.+)\n+सही उत्तर:\s*\(?([A-D])\)?\.?([^\n]*)\nव्याख्या: (.+)$'
  $records = [regex]::Matches($clean, $pattern)
  if ($records.Count -ne 500 -or !$title) { throw "Chapter ${chapter}: found $($records.Count) records" }
  $number = 0
  foreach ($record in $records) {
    $number++
    $fields = $record.Groups
    if ([int]$fields[1].Value -ne $number) { throw "Unexpected question number in chapter $chapter at $number" }
    $options = @(3..6 | ForEach-Object { $fields[$_].Value.Trim() })
    $correctIndex = [int][char]$fields[7].Value - [int][char]'A'
    $answerLabel = $fields[8].Value.Trim()
    if ($answerLabel -and $answerLabel -cne $options[$correctIndex]) {
      Write-Output "Chapter $chapter question ${number}: answer text differs from marked option ($answerLabel / $($options[$correctIndex]))"
    }
    $id = 'BSEB-10-GEO-{0}-{1:000}' -f $suffix, $number
    $quotedOptions = ($options | ForEach-Object { DartString $_ }) -join ', '
    $lines.AddRange([string[]]@(
      '  GeographyMcq(',
      "    id: $(DartString $id),",
      "    chapterNumber: $chapter,",
      "    number: $number,",
      "    topic: $(DartString $title),",
      "    question: $(DartString $fields[2].Value),",
      "    options: [$quotedOptions],",
      "    correctIndex: $correctIndex,",
      "    answer: $(DartString $options[$correctIndex]),",
      "    explanation: $(DartString $fields[9].Value),",
      "    difficulty: '',",
      "    questionType: 'MCQ',",
      '    marks: 1,',
      "    sourceType: 'अभ्यास प्रश्न',",
      '  ),'
    ))
  }
  $lines.Add('];')
  $outputs[$path] = $lines
}
foreach ($path in $outputs.Keys) {
  [System.IO.File]::WriteAllLines((Resolve-Path -LiteralPath $path).Path, $outputs[$path], [System.Text.UTF8Encoding]::new($false))
}
