import 'english_grammar_mcq.dart';

class Class10EnglishGrammarCh03 {
  static const String title = 'Voice & Narration';

  static const List<String> topics = [
    'Active to Passive Voice Transformation',
    'Passive to Active Voice Transformation',
    'Direct to Indirect Speech (Assertive & Interrogative)',
    'Imperative & Exclamatory Indirect Speech',
  ];

  static const questions = <EnglishGrammarMcq>[
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-001",
      question: "Change to Passive Voice: 'The mechanic is repairing the car.'",
      options: [
        "The car was repaired by the mechanic.",
        "The car is being repaired by the mechanic.",
        "The car has been repaired by the mechanic.",
        "The car will be repaired by the mechanic."
      ],
      correctIndex: 1,
      explanation: "Present Continuous Active ('is repairing') changes to 'is being + past participle' in Passive Voice.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-002",
      question: "Change to Passive Voice: 'Who wrote this famous book?'",
      options: [
        "By whom was this famous book written?",
        "Who was written this famous book?",
        "By whom this famous book was written?",
        "By who is this book written?"
      ],
      correctIndex: 0,
      explanation: "'Who' in interrogative active voice transforms into 'By whom + auxiliary + subject + past participle'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-003",
      question: "Change to Passive Voice: 'Open the door.'",
      options: [
        "Let the door opened.",
        "Let the door be opened.",
        "The door should open.",
        "You open the door."
      ],
      correctIndex: 1,
      explanation: "Imperative command active voice converts to 'Let + object + be + past participle' in passive voice.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-004",
      question: "Change to Indirect Speech: He said, 'I am reading a novel.'",
      options: [
        "He said that he was reading a novel.",
        "He said that I am reading a novel.",
        "He says that he is reading a novel.",
        "He told that he is reading a novel."
      ],
      correctIndex: 0,
      explanation: "Reporting verb in past tense changes Present Continuous ('am reading') to Past Continuous ('was reading') and 'I' to 'he'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-005",
      question: "Change to Indirect Speech: The teacher said, 'The Earth revolves round the Sun.'",
      options: [
        "The teacher said that the Earth revolved round the Sun.",
        "The teacher said that the Earth revolves round the Sun.",
        "The teacher told the Earth is revolving round the Sun.",
        "The teacher asked if the Earth revolves round the Sun."
      ],
      correctIndex: 1,
      explanation: "Universal facts / scientific truths do not change tense when converted to Indirect Speech.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-006",
      question: "Change to Indirect Speech: She said to me, 'Where do you live?'",
      options: [
        "She asked me where I lived.",
        "She asked me where do I live.",
        "She told me where I live.",
        "She inquired where did I live."
      ],
      correctIndex: 0,
      explanation: "Interrogative sentences use reporting verb 'asked', remove quotation marks, change question word order to statement, and shift tense to past ('lived').",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-007",
      question: "Change to Active Voice: 'The match was won by Indian team.'",
      options: [
        "Indian team won the match.",
        "Indian team wins the match.",
        "Indian team has won the match.",
        "Indian team had won the match."
      ],
      correctIndex: 0,
      explanation: "Passive 'was won' converts back to Simple Past active form 'won'.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-008",
      question: "Change to Indirect Speech: He said, 'Alas! I am ruined.'",
      options: [
        "He exclaimed with sorrow that he was ruined.",
        "He said with joy that he is ruined.",
        "He exclaimed that he ruined.",
        "He told that he had been ruined."
      ],
      correctIndex: 0,
      explanation: "'Alas!' expresses grief, transforming to 'exclaimed with sorrow' with past continuous/was form.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-009",
      question: "Change to Passive Voice: 'Someone has stolen my purse.'",
      options: [
        "My purse has been stolen.",
        "My purse was stolen by someone.",
        "My purse is stolen.",
        "My purse had been stolen."
      ],
      correctIndex: 0,
      explanation: "Present Perfect Active ('has stolen') becomes 'has been stolen' in Passive Voice, and indefinite agent 'by someone' is omitted.",
    ),
    EnglishGrammarMcq(
      id: "BSEB-10-ENG-03-010",
      question: "Change to Indirect Speech: She said to him, 'Please help me.'",
      options: [
        "She requested him to help her.",
        "She told him please help her.",
        "She asked him that he should help her.",
        "She ordered him to help her."
      ],
      correctIndex: 0,
      explanation: "'Please' in imperative request converts reporting verb to 'requested' followed by infinitive 'to help'.",
    ),
  ];
}
