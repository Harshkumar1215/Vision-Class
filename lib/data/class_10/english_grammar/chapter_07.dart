import 'english_grammar_mcq.dart';

class Class10EnglishGrammarCh07 {
  static const String title = 'Sentence Transformation & Punctuation';

  static const List<String> topics = [
    'Affirmative, Negative & Interrogative Transformations',
    'Degrees of Comparison (Positive, Comparative, Superlative)',
    'Question Tags & Rules',
    'Rules of Punctuation & Capitalization',
  ];

  static const questions = <EnglishGrammarMcq>[
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-001",
      question: "Add the correct Question Tag: 'She is working hard, ______?'",
      options: ["isn't she", "is she", "doesn't she", "wasn't she"],
      correctIndex: 0,
      explanation: "A positive statement takes a negative question tag with matching auxiliary ('isn't she').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-002",
      question: "Transform Affirmative to Negative: 'He is too weak to walk.'",
      options: [
        "He is so weak that he cannot walk.",
        "He is not weak to walk.",
        "He cannot walk because he is weak.",
        "He is very weak so he walks."
      ],
      correctIndex: 0,
      explanation: "'Too... to' transforms into 'so... that... cannot'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-003",
      question: "Change into Comparative Degree: 'No other city in India is as big as Mumbai.'",
      options: [
        "Mumbai is bigger than any other city in India.",
        "Mumbai is the biggest city in India.",
        "Mumbai is as big as other cities in India.",
        "Other cities in India are bigger than Mumbai."
      ],
      correctIndex: 0,
      explanation: "Positive degree 'as big as' converts to Comparative degree 'bigger than any other city'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-004",
      question: "Add the correct Question Tag: 'They went to Delhi yesterday, ______?'",
      options: ["didn't they", "don't they", "did they", "weren't they"],
      correctIndex: 0,
      explanation: "Simple past affirmative statement ('went') takes negative question tag 'didn't they'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-005",
      question: "Which of the following sentences is correctly punctuated?",
      options: [
        "Where are you going, asked Ram.",
        "\"Where are you going?\" asked Ram.",
        "where are you going asked Ram",
        "\"Where are you going,\" asked Ram?"
      ],
      correctIndex: 1,
      explanation: "Direct speech quotes are enclosed in quotation marks, question mark stays inside quotes, followed by reporting clause.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-006",
      question: "Transform into Interrogative: 'Everyone knows Subhash Chandra Bose.'",
      options: [
        "Who does not know Subhash Chandra Bose?",
        "Does everyone know Subhash Chandra Bose?",
        "Everyone knows who Subhash Chandra Bose is?",
        "Did anyone know Subhash Chandra Bose?"
      ],
      correctIndex: 0,
      explanation: "Rhetorical transformation of 'Everyone knows...' converts to 'Who does not know...?'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-007",
      question: "Add the correct Question Tag: 'Let us play chess, ______?'",
      options: ["shall we", "shan't we", "will you", "don't we"],
      correctIndex: 0,
      explanation: "Imperative proposals beginning with 'Let us' or 'Let's' take the question tag 'shall we'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-008",
      question: "Change to Superlative Degree: 'Shakespeare is greater than any other English poet.'",
      options: [
        "Shakespeare is the greatest English poet.",
        "Shakespeare is a great English poet.",
        "No other English poet is as great as Shakespeare.",
        "Shakespeare is greater than all poets."
      ],
      correctIndex: 0,
      explanation: "'Greater than any other...' converts to Superlative degree 'the greatest'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-009",
      question: "Add the correct Question Tag: 'I am right, ______?'",
      options: ["aren't I", "am not I", "isn't I", "don't I"],
      correctIndex: 0,
      explanation: "The negative tag for 'I am' in standard English is 'aren't I'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-07-010",
      question: "Transform Exclamatory to Assertive: 'What a beautiful flower this is!'",
      options: [
        "This is a very beautiful flower.",
        "This flower is beautiful?",
        "What a flower this is.",
        "This flower is how beautiful!"
      ],
      correctIndex: 0,
      explanation: "'What a...' exclamatory sentence transforms into assertive 'This is a very...'.",
    ),
  ];
}
