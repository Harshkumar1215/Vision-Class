const fs = require('node:fs');
const changes = [];
for (let i = 1; i <= 7; i++) {
  const chapter = String(i).padStart(2, '0');
  const path = 'lib/data/class_10/sanskrit_grammar/chapter_' + chapter + '.dart';
  const source = fs.readFileSync(path, 'utf8').replace(/\r\n/g, '\n');
  const start = source.indexOf('प्रश्न ');
  const header = source.slice(0, start).trimEnd();
  const blocks = source.slice(start).trim().split(/\n(?=प्रश्न \d+\.)/);
  const quote = (value) => JSON.stringify(value).replaceAll('$', '\\$');
  const entries = blocks.map((block, index) => {
    const match = block.trim().match(/^प्रश्न (\d+)\. (.+)\nA\. (.+)\nB\. (.+)\nC\. (.+)\nD\. (.+)\nसही उत्तर: ([A-D])\. (.+)\nव्याख्या: ([\s\S]+)$/);
    if (!match || +match[1] !== index + 1) throw Error(chapter + ' block ' + (index + 1) + ': ' + block.slice(0, 250));
    const [, number, question, ...fields] = match;
    const options = fields.slice(0, 4).map(value => value.trim());
    const correctIndex = 'ABCD'.indexOf(fields[4]);
    if (options[correctIndex] !== fields[5].trim()) console.log('Answer text differs', chapter, number);
    return '    MCQQuestion(\n' +
      '      id: "BSEB-10-SKG-' + chapter + '-' + number.padStart(3, '0') + '",\n' +
      '      question: ' + quote(question.trim()) + ',\n' +
      '      options: [' + options.map(quote).join(', ') + '],\n' +
      '      correctIndex: ' + correctIndex + ',\n' +
      '      explanation: ' + quote(fields[6].trim()) + ',\n    ),';
  });
  changes.push([path, "import '../../../screens/practice/mcq_practice_page.dart';\n\n" +
    header.slice(0, -1) + '\n  static const questions = <MCQQuestion>[\n' + entries.join('\n') + '\n  ];\n}\n']);
  console.log(chapter, entries.length);
}
if (process.argv.includes('--write')) {
  for (const [path, content] of changes) fs.writeFileSync(path, content);
}
