$ErrorActionPreference = 'Stop'
$outputs = @{}
function Quote-Dart([string]$value) {
  '"' + $value.Replace('\', '\\').Replace('"', '\"').Replace('$', '\$').Replace("`n", '\n') + '"'
}
foreach ($chapter in 1..7) {
  $suffix = '{0:00}' -f $chapter
  $path = "lib/data/class_10/economics/chapter_$suffix.dart"
  $source = (Get-Content -LiteralPath $path -Raw -Encoding UTF8).Replace("`r`n", "`n")
  $title = [regex]::Match($source, "title = '([^']+)'").Groups[1].Value
  $headers = [regex]::Matches($source, '(?m)^प्रश्न (\d+)\.[ \t]*')
  if ($headers.Count -ne 500 -or !$title) { throw "Unexpected source in chapter $chapter" }
  $lines = [System.Collections.Generic.List[string]]::new()
  $lines.AddRange([string[]]@("import 'economics_mcq.dart';", '', "class Class10EconomicsCh$suffix {", "  static const String title = $(Quote-Dart $title);", '}', '', "const List<EconomicsMcq> chapter${suffix}Questions = ["))
  for ($i = 0; $i -lt $headers.Count; $i++) {
    $number = $i + 1
    $start = $headers[$i].Index + $headers[$i].Length
    $end = if ($number -lt $headers.Count) { $headers[$number].Index } else { $source.Length }
    $block = $source.Substring($start, $end - $start).Trim()
    $record = [regex]::Match($block, '(?s)\A(.+?)\nA\. ([^\n]+)\nB\. ([^\n]+)\nC\. ([^\n]+)\nD\. ([^\n]+)\nसही उत्तर:[ \t]*([A-D])(?:\.[ \t]*([^\n]*))?[ \t]*\nव्याख्या:[ \t]*([^\n]+)\z')
    if (!$record.Success -or [int]$headers[$i].Groups[1].Value -ne $number) { throw "Chapter $chapter question ${number}: $block" }
    $fields = $record.Groups
    $options = @(2..5 | ForEach-Object { $fields[$_].Value.Trim() })
    $correctIndex = [int][char]$fields[6].Value - [int][char]'A'
    if ($fields[7].Value.Trim() -and $fields[7].Value.Trim() -cne $options[$correctIndex]) {
      throw "Chapter $chapter question ${number}: answer text and option do not match"
    }
    $id = 'BSEB-10-ECO-{0}-{1:000}' -f $suffix, $number
    $quotedOptions = ($options | ForEach-Object { Quote-Dart $_ }) -join ', '
    $lines.AddRange([string[]]@(
      '  EconomicsMcq(',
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
