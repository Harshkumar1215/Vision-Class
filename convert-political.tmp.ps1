$ErrorActionPreference = 'Stop'
$outputs = @{}
function Quote-Dart([string]$value) {
  '"' + $value.Replace('\', '\\').Replace('"', '\"').Replace('$', '\$').Replace("`n", '\n') + '"'
}
foreach ($chapter in 1..5) {
  $suffix = '{0:00}' -f $chapter
  $path = "lib/data/class_10/political_science/chapter_$suffix.dart"
  $source = (Get-Content -LiteralPath $path -Raw -Encoding UTF8).Replace("`r`n", "`n")
  $title = [regex]::Match($source, "title = '([^']+)'").Groups[1].Value
  $headers = [regex]::Matches($source, '(?m)^प्रश्न (\d+)\.[ \t]*')
  $first = if ($chapter -eq 1) { 101 } else { 1 }
  if ($headers.Count -ne (501 - $first) -or !$title) { throw "Unexpected source in chapter $chapter" }
  $lines = [System.Collections.Generic.List[string]]::new()
  $lines.AddRange([string[]]@("import 'political_science_mcq.dart';", '', "class Class10PoliticalScienceCh$suffix {", "  static const String title = $(Quote-Dart $title);", '}', '', "const List<PoliticalScienceMcq> chapter${suffix}Questions = ["))
  for ($i = 0; $i -lt $headers.Count; $i++) {
    $number = $first + $i
    $start = $headers[$i].Index + $headers[$i].Length
    $end = if ($i + 1 -lt $headers.Count) { $headers[$i + 1].Index } else { $source.Length }
    $block = $source.Substring($start, $end - $start).Trim()
    $record = [regex]::Match($block, '(?s)\A(.+?)\nA\. ([^\n]+)\nB\. ([^\n]+)\nC\. ([^\n]+)\nD\. ([^\n]+)\nसही उत्तर:[ \t]*([A-D])(?:\.[ \t]*([^\n]*))?[ \t]*\nव्याख्या:[ \t]*([^\n]+)\z')
    if (!$record.Success -or [int]$headers[$i].Groups[1].Value -ne $number) { throw "Chapter $chapter question ${number}: $block" }
    $fields = $record.Groups
    $options = @(2..5 | ForEach-Object { $fields[$_].Value.Trim() })
    $correctIndex = [int][char]$fields[6].Value - [int][char]'A'
    if ($fields[7].Value.Trim() -and $fields[7].Value.Trim() -cne $options[$correctIndex]) {
      throw "Chapter $chapter question ${number}: $($fields[7].Value.Trim()) / $($options[$correctIndex])"
    }
    $id = 'BSEB-10-POL-{0}-{1:000}' -f $suffix, $number
    $quotedOptions = ($options | ForEach-Object { Quote-Dart $_ }) -join ', '
    $lines.AddRange([string[]]@(
      '  PoliticalScienceMcq(',
      "    id: $(Quote-Dart $id),",
      "    chapterNumber: $chapter,",
      "    number: $number,",
      "    question: $(Quote-Dart $fields[1].Value.Trim()),",
      "    options: [$quotedOptions],",
      "    correctIndex: $correctIndex,",
      "    explanation: $(Quote-Dart $fields[8].Value.Trim()),",
      '  ),'
    ))
  }
  $lines.Add('];')
  $outputs[$path] = $lines
}
foreach ($path in $outputs.Keys) {
  [System.IO.File]::WriteAllLines((Resolve-Path -LiteralPath $path).Path, $outputs[$path], [System.Text.UTF8Encoding]::new($false))
}
