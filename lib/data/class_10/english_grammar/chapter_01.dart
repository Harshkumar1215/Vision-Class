import 'english_grammar_mcq.dart';

class Class10EnglishGrammarCh01 {
  static const String title = 'Nouns, Pronouns & Articles';

  static const List<String> topics = [
    'Nouns: Types & Usage',
    'Pronouns: Personal, Relative & Demonstrative',
    'Articles: A, An, The',
    'Omission of Articles',
  ];

  static const questions = <EnglishGrammarMcq>[
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-001",
      question: "Which type of noun is 'Honesty'?",
      options: ["Proper Noun", "Common Noun", "Abstract Noun", "Collective Noun"],
      correctIndex: 2,
      explanation: "Abstract nouns refer to qualities, feelings, or concepts that cannot be physically touched.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-002",
      question: "Identify the collective noun in the sentence: 'A flock of birds flew across the sky.'",
      options: ["flock", "birds", "sky", "flew"],
      correctIndex: 0,
      explanation: "'Flock' is a collective noun used to describe a group of birds.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-003",
      question: "Fill in the blank with the correct article: 'He is ______ honest man.'",
      options: ["a", "an", "the", "no article required"],
      correctIndex: 1,
      explanation: "'Honest' begins with a vowel sound (/ɒ/), so 'an' is used before it.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-004",
      question: "Fill in the blank: 'Ganga is ______ sacred river of India.'",
      options: ["The", "A", "An", "No article"],
      correctIndex: 0,
      explanation: "'The' is used before the names of holy or major rivers like the Ganga.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-005",
      question: "Which of the following is a Relative Pronoun?",
      options: ["He", "Who", "Myself", "Each"],
      correctIndex: 1,
      explanation: "'Who' functions as a relative pronoun connecting a clause to a noun or pronoun.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-006",
      question: "Choose the correct pronoun: 'This book belongs to Rohan; it is ______.'",
      options: ["his", "him", "he", "himself"],
      correctIndex: 0,
      explanation: "'His' is the possessive pronoun showing ownership.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-007",
      question: "Fill in the blank: 'She cut ______ while slicing vegetables.'",
      options: ["her", "herself", "hers", "she"],
      correctIndex: 1,
      explanation: "'Herself' is a reflexive pronoun used when the subject and object refer to the same person.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-008",
      question: "Fill in the blank with suitable article: 'Sita plays ______ harmonium very well.'",
      options: ["a", "an", "the", "no article"],
      correctIndex: 2,
      explanation: "Definite article 'the' is used before the names of musical instruments.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-009",
      question: "Which of the following nouns is uncountable?",
      options: ["Book", "Water", "Pen", "Student"],
      correctIndex: 1,
      explanation: "'Water' is a liquid substance and is classified as an uncountable noun.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-01-010",
      question: "Choose the correct form: 'Neither of the boys has done ______ homework.'",
      options: ["his", "their", "them", "they"],
      correctIndex: 0,
      explanation: "'Neither' is grammatically singular and takes a singular possessive pronoun 'his'.",
    ),
  ];
}
