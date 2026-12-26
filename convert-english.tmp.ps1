$ErrorActionPreference = 'Stop'
$root = 'lib/data/class_10/english_grammar'
$chapters = @{}
$titles = @{}
$total = 0
$duplicateCount = 0
$issues = @()
$pattern = '(?m)^Q(\d+)\.[ \t]+([\s\S]+?)\nA\)[ \t]*([^\n]+)\nB\)[ \t]*([^\n]+)\nC\)[ \t]*([^\n]+)\nD\)[ \t]*([^\n]+)\nAnswer:[ \t]*([A-D])\)[ \t]*([^\n]*)\nExplanation:[ \t]*([^\n]+)'
function Quote-Dart([string]$value) {
  '"' + $value.Replace('\','\\').Replace('"','\"').Replace('$','\$').Replace("`n",'\n') + '"'
}
foreach ($fileNumber in 1..18) {
  $suffix = '{0:00}' -f $fileNumber
  $path = Join-Path $root "chapter_$suffix.dart"
  $source = (Get-Content -LiteralPath $path -Raw -Encoding UTF8).Replace("`r`n","`n")
  $headers = [regex]::Matches($source, '(?m)^Chapter (\d+):[ \t]*([^\n]+)')
  $records = [regex]::Matches($source, $pattern)
  $expected = [regex]::Matches($source, '(?m)^Q\d+\.').Count
  if ($records.Count -ne $expected -or $headers.Count -eq 0) {
    [regex]::Split($source, '(?m)(?=^Q\d+\.)') | Select-Object -Skip 1 |
      Where-Object { $_ -notmatch $pattern } | Select-Object -First 2 | Write-Output
    throw "File ${suffix}: found $($records.Count) of $expected records"
  }
  $headerIndex = 0
  foreach ($record in $records) {
    while ($headerIndex + 1 -lt $headers.Count -and $headers[$headerIndex + 1].Index -lt $record.Index) { $headerIndex++ }
    $chapter = [int]$headers[$headerIndex].Groups[1].Value
    $titles[$chapter] = $headers[$headerIndex].Groups[2].Value.Trim()
    if (!$chapters.ContainsKey($chapter)) {
      $chapters[$chapter] = @{
        records = [System.Collections.Generic.List[object]]::new()
        seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
      }
    }
    $fields = $record.Groups
    $q = $fields[2].Value.Trim()
    $options = @(3..6 | ForEach-Object { $fields[$_].Value.Trim() })
    $answer = [int][char]$fields[7].Value - [int][char]'A'
    $explanation = $fields[9].Value.Trim()
    if ($fields[8].Value.Trim() -cne $options[$answer]) {
      $issues += "Chapter $chapter Q$($fields[1].Value): $($fields[8].Value.Trim()) / $($options[$answer])"
    }
    $entry = $chapters[$chapter]
    $total++
    $key = ConvertTo-Json -Compress -InputObject @($fields[1].Value, $q, $options, $answer, $explanation)
    if (!$entry.seen.Add($key)) { $duplicateCount++; continue }
    $entry.records.Add(@{ question = $q; options = $options; answer = $answer; explanation = $explanation })
  }
}
$issues | Select-Object -First 20
if ($issues.Count) { throw "Found $($issues.Count) answer label/text mismatches" }
foreach ($chapter in 1..18) {
  $suffix = '{0:00}' -f $chapter
  $path = Join-Path $root "chapter_$suffix.dart"
  $lines = [System.Collections.Generic.List[string]]::new()
  $lines.AddRange([string[]]@("import 'english_grammar_mcq.dart';", '', "const String chapter${suffix}Title = $(Quote-Dart $titles[$chapter]);", '', "const List<EnglishGrammarMcq> chapter${suffix}Questions = ["))
  $number = 0
  foreach ($record in $chapters[$chapter].records) {
    $number++
    $id = 'BSEB-10-ENG-GR-{0}-{1:000}' -f $suffix, $number
    $quotedOptions = ($record.options | ForEach-Object { Quote-Dart $_ }) -join ', '
    $lines.AddRange([string[]]@(
      '  EnglishGrammarMcq(',
      "    id: $(Quote-Dart $id),",
      "    question: $(Quote-Dart $record.question),",
      "    options: [$quotedOptions],",
      "    correctIndex: $($record.answer),",
      "    explanation: $(Quote-Dart $record.explanation),",
      '  ),'
    ))
  }
  $lines.Add('];')
  [System.IO.File]::WriteAllLines((Resolve-Path -LiteralPath $path).Path, $lines, [System.Text.UTF8Encoding]::new($false))
  "Chapter ${chapter}: $number"
}
"Parsed $total, skipped $duplicateCount exact repeated numbered records"
