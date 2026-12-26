import 'english_grammar_mcq.dart';

class Class10EnglishGrammarCh02 {
  static const String title = 'Verbs, Adverbs & Tenses';

  static const List<String> topics = [
    'Verbs: Transitive & Intransitive',
    'Adverbs & Types of Adverbs',
    'Present, Past & Future Tenses',
    'Perfect & Continuous Forms',
  ];

  static const questions = <EnglishGrammarMcq>[
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-001",
      question: "Identify the tense: 'They have been playing cricket since morning.'",
      options: [
        "Present Continuous",
        "Present Perfect Continuous",
        "Past Perfect Continuous",
        "Future Continuous"
      ],
      correctIndex: 1,
      explanation: "Structure 'have + been + verb-ing' indicates Present Perfect Continuous Tense.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-002",
      question: "Fill in the blank with the correct verb form: 'The sun ______ in the east.'",
      options: ["rise", "rises", "is rising", "rose"],
      correctIndex: 1,
      explanation: "Universal truths are expressed in Simple Present Tense using singular verb form 'rises'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-003",
      question: "Choose the appropriate adverb: 'She sang ______ at the concert.'",
      options: ["beautiful", "beautifully", "beauty", "beautify"],
      correctIndex: 1,
      explanation: "'Beautifully' is an adverb of manner modifying the verb 'sang'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-004",
      question: "Fill in the blank: 'When I reached the station, the train ______.'",
      options: ["had left", "has left", "left", "was leaving"],
      correctIndex: 0,
      explanation: "When two past actions occur sequentially, the earlier completed action uses Past Perfect Tense ('had left').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-005",
      question: "Which of the following contains an Intransitive Verb?",
      options: [
        "He reads a newspaper.",
        "The baby slept peacefully.",
        "She wrote a letter.",
        "They ate mangoes."
      ],
      correctIndex: 1,
      explanation: "'Slept' does not require a direct object, so it is an intransitive verb.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-006",
      question: "Identify the adverb in: 'He seldom comes late to school.'",
      options: ["He", "seldom", "comes", "school"],
      correctIndex: 1,
      explanation: "'Seldom' is an adverb of frequency modifying the verb 'comes'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-007",
      question: "Fill in the correct tense: 'By next year, I ______ my graduation.'",
      options: ["will complete", "will have completed", "completed", "have completed"],
      correctIndex: 1,
      explanation: "'By next year' signals a future completed action, requiring Future Perfect Tense ('will have completed').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-008",
      question: "Choose the correct option: 'Look! The bus ______.'",
      options: ["comes", "is coming", "came", "has come"],
      correctIndex: 1,
      explanation: "'Look!' draws attention to an ongoing action at the moment of speech, requiring Present Continuous Tense ('is coming').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-009",
      question: "Fill in the blank: 'If you work hard, you ______ the exam.'",
      options: ["pass", "will pass", "passed", "would pass"],
      correctIndex: 1,
      explanation: "First conditional structure: 'If + Simple Present, Simple Future (will + base verb)'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-02-010",
      question: "Select the correct form: 'Neither Ramesh nor his friends ______ present yesterday.'",
      options: ["was", "were", "is", "are"],
      correctIndex: 1,
      explanation: "When subjects are joined by 'neither... nor', the verb agrees with the closer subject ('friends' -> plural 'were').",
    ),
  ];
}
