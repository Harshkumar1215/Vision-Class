import 'english_grammar_mcq.dart';

class Class10EnglishGrammarCh04 {
  static const String title = 'Verbs';

  static const List<String> topics = [
    'Transitive & Intransitive Verbs',
    'Finite & Non-Finite Verbs',
    'Infinitives, Participles & Gerunds',
    'Auxiliary & Main Verbs',
  ];

  static const questions = <EnglishGrammarMcq>[
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-001",
      question: "Which of the following contains an Intransitive Verb?",
      options: [
        "He reads a newspaper.",
        "The baby slept peacefully.",
        "She wrote a letter.",
        "They ate mangoes."
      ],
      correctIndex: 1,
      explanation: "'Slept' does not take a direct object, making it an intransitive verb.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-002",
      question: "Identify the Gerund in: 'Swimming is good exercise for health.'",
      options: ["Swimming", "is", "good", "exercise"],
      correctIndex: 0,
      explanation: "'Swimming' is a verb form ending in -ing acting as a noun subject (Gerund).",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-003",
      question: "Identify the Infinitive: 'He likes to play football.'",
      options: ["likes", "to play", "football", "He"],
      correctIndex: 1,
      explanation: "Base verb preceded by 'to' ('to play') forms a bare/full Infinitive.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-004",
      question: "Which sentence contains a Transitive Verb?",
      options: [
        "The sun shines brightly.",
        "She kicked the ball.",
        "Birds fly in the sky.",
        "He laughed aloud."
      ],
      correctIndex: 1,
      explanation: "'Kicked' acts on the direct object 'the ball', making it transitive.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-005",
      question: "Identify the Participle in: 'I saw a barking dog.'",
      options: ["saw", "barking", "dog", "I"],
      correctIndex: 1,
      explanation: "'Barking' is a present participle functioning as an adjective modifying 'dog'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-006",
      question: "What is the past participle form of 'Write'?",
      options: ["Wrote", "Written", "Writing", "Writes"],
      correctIndex: 1,
      explanation: "V1=Write, V2=Wrote, V3=Written (Past Participle).",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-007",
      question: "What is the past form (V2) of 'Fly'?",
      options: ["Flew", "Flown", "Flying", "Flies"],
      correctIndex: 0,
      explanation: "V1=Fly, V2=Flew, V3=Flown.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-008",
      question: "Fill in the blank: 'She made me ______ the entire lesson.'",
      options: ["repeat", "to repeat", "repeating", "repeated"],
      correctIndex: 0,
      explanation: "The causation verb 'made' takes a bare infinitive ('repeat' without 'to').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-009",
      question: "Identify the auxiliary verb in: 'They were discussing the match.'",
      options: ["They", "were", "discussing", "match"],
      correctIndex: 1,
      explanation: "'Were' is the auxiliary (helping) verb supporting main verb 'discussing'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-04-010",
      question: "What is the past participle of 'Freeze'?",
      options: ["Froze", "Frozen", "Freezed", "Freezing"],
      correctIndex: 1,
      explanation: "V1=Freeze, V2=Froze, V3=Frozen.",
    ),
  ];
}
