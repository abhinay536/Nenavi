// Nenavi Question Bank — SATURN questions
// Languages: 'kn' (Kannada), 'tcy' (Tulu), 'en' (English)

class QuestionBank {
  // ============================================================
  // 1. Incidental memory seed phrase (shown at the very start)
  // ============================================================
  static const Map<String, Map<String, dynamic>> seedPhrase = {
    'kn': {
      'instruction': 'ಈ ವಾಕ್ಯವನ್ನು ಓದಿ:',
      'phrase': 'ನಾನು ಒಳ್ಳೆಯ ವ್ಯಕ್ತಿ.',
    },
    'tcy': {
      'instruction': 'ಈ ವಾಕ್ಯೊನು ಓದುಲೆ:',
      'phrase': 'ಯಾನ್ ಒರಿ ಎಡ್ಡೆ ವ್ಯಕ್ತಿ',
    },
    'en': {'instruction': 'Read this phrase:', 'phrase': 'I AM A GOOD PERSON'},
  };

  // ============================================================
  // 2. Word-starting-with-J attention task (replaces fruit task in new flow)
  // ============================================================
  static const Map<String, Map<String, dynamic>> jWordTask = {
    'en': {
      'instruction': 'PICK THE WORD THAT STARTS WITH J',
      'options': [
        'ACID', 'TREE',
        'HAT', 'SHOE',
        'FARM', 'DIME',
        'JANUARY', 'GOLD',
        'KNOT', 'WOLF',
      ],
      'correct': 'JANUARY',
    },
    'kn': {
      'instruction': '"ಜ" ಅಕ್ಷರದಿಂದ ಆರಂಭವಾಗುವ ಪದವನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      'options': [
        'ಅಕ್ಕಿ', 'ಮೈಸೂರು',
        'ದೀಪ', 'ನೀರು',
        'ಹೊಲ', 'ದೇವಸ್ಥಾನ',
        'ಮಾವು', 'ಮನೆ',
        'ಜನವರಿ', 'ಹಬ್ಬ',
      ],
      'correct': 'ಜನವರಿ',
    },
    'tcy': {
      'instruction': '"ಜ" ಅಕ್ಷರೊಡ್ದ್ ಸುರು ಆಪಿನ ಪದನ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ',
      'options': [
        'ನೀರ್', 'ಇಲ್ಲ್ನ',
        'ಜನವರಿ', 'ಪರ್ಬ',
        'ಆರಿ', 'ಮೈಸೂರು',
        'ದೀಪ', 'ಕ್ಷೇತ್ರ',
        'ದೇವಸ್ಥಾನ', 'ಅಮ್ಮೆ',
      ],
      'correct': 'ಜನವರಿ',
    },
  };

  // ============================================================
  // Fruit-picking attention task (kept for reference)
  // ============================================================
  static const Map<String, Map<String, dynamic>> fruitTask = {
    'kn': {
      'instruction': 'ಹಣ್ಣಿನ ಪದಗಳನ್ನು ಆರಿಸಿ',
      'options': ['ಬಾಳೆಹಣ್ಣು', 'ಚರ್ಚ್', 'ಕಿತ್ತಳೆ', 'ಸ್ಟೇಪ್ಲರ್'],
      'correct': ['ಬಾಳೆಹಣ್ಣು', 'ಕಿತ್ತಳೆ'],
    },
    'tcy': {
      'instruction': 'ಫಲ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ',
      'options': ['ಪರ್ನ್ದು', 'ಚರ್ಚ್', 'ಕಿತ್ತಲೆ', 'ಸ್ಟೇಪ್ಲರ್'],
      'correct': ['ಪರ್ನ್ದು', 'ಕಿತ್ತಲೆ'],
    },
    'en': {
      'instruction': 'Pick the fruit words',
      'options': ['BANANA', 'CHURCH', 'ORANGE', 'STAPLER'],
      'correct': ['BANANA', 'ORANGE'],
    },
  };

  // ============================================================
  // 3. Number memory (shown during attention task)
  // ============================================================
  static const Map<String, Map<String, dynamic>> numberMemory = {
    'kn': {
      'instruction': '1239 ಸಂಖ್ಯೆಯನ್ನು ಬರೆಯಿರಿ',
      'targetNumber': '1239',
      'recallInstruction': 'ಮೊದಲು ಬರೆದ ನಾಲ್ಕು ಅಂಕಿಯ ಸಂಖ್ಯೆಯನ್ನು ಮತ್ತೆ ಬರೆಯಿರಿ.',
    },
    'tcy': {
      'instruction': '1239 ಸಂಖ್ಯೆ ಬರೆಲೆ',
      'targetNumber': '1239',
      'recallInstruction': 'ಈರ್ ದುಂಬು ಬರೆತಿನ ನಾಲ್ ಅಂಕೆದ ಸಂಖ್ಯೆನ್ ಕುಡ ಬರೆಲೆ.',
    },
    'en': {
      'instruction': 'PRESS THE NUMBER 1239',
      'targetNumber': '1239',
      'recallInstruction':
          'WHEN YOU FIRST SAW THIS NUMBER PAD, YOU HAD TO ENTER A SPECIFIC FOUR-DIGIT NUMBER. ENTER THE SAME NUMBER, AGAIN.',
    },
  };

  // ============================================================
  // Number recall question (shown later in the assessment)
  // ============================================================
  static const Map<String, String> numberRecallInstruction = {
    'en': 'WHEN YOU FIRST SAW THIS NUMBER PAD, YOU HAD TO ENTER A SPECIFIC FOUR-DIGIT NUMBER. ENTER THE SAME NUMBER, AGAIN.',
    'kn': 'ಮೊದಲು ಬರೆದ ನಾಲ್ಕು ಅಂಕಿಯ ಸಂಖ್ಯೆಯನ್ನು ಮತ್ತೆ ಬರೆಯಿರಿ.',
    'tcy': 'ಈರ್ ದುಂಬು ಬರೆತಿನ ನಾಲ್ ಅಂಕೆದ ಸಂಖ್ಯೆನ್ ಕುಡ ಬರೆಲೆ.',
  };

  // ============================================================
  // J-word recall question (shown later — remember which J-word was picked)
  // ============================================================
  static const Map<String, String> jWordRecallInstruction = {
    'en': 'REMEMBER? YOU HAD TO PICK A SINGLE WORD STARTING WITH A CERTAIN LETTER. PICK THAT SAME WORD, AGAIN.',
    'kn': 'ನೆನಪಿದೆಯಾ? ನೀವು ನಿರ್ದಿಷ್ಟ ಅಕ್ಷರದಿಂದ ಪ್ರಾರಂಭವಾಗುವ ಒಂದೇ ಪದವನ್ನು ಆರಿಸಬೇಕಾಗಿತ್ತು. ಮತ್ತೆ ಅದೇ ಪದವನ್ನು ಆರಿಸಿ.',
    'tcy': 'ನಿಕ್ಲೆಗ್ ನೆನ್ಪುಂಡ? ಅದಗ ನಿರ್ದಿಷ್ಟ ಅಕ್ಷರೊಡ್ದ್ ಸುರು ಆಪಿನ ಒಂಜಿ ಪದನ್ ಈರ್ ಆಯ್ಕೆ ಮಲ್ತರ್. ಕುಡ ಅವ್ವೇ ಪದನ್ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ.',
  };

  // ============================================================
  // 4. Word recall (encoding and delayed)
  // ============================================================
  static const Map<String, Map<String, dynamic>> wordRecall = {
    'kn': {
      'instruction': 'ಪದಗಳನ್ನು ನೆನಪಿಡಿ',
      'wordsToRemember': ['ಕಾರು', 'ಸೇಬು', 'ಮನೆ', 'ಪೆನ್', 'ನೀರು'],
      'distractors': ['ಮೇಜು', 'ಹಾಲು', 'ಪುಸ್ತಕ', 'ಹಕ್ಕಿ', 'ಮೀನು'],
    },
    'tcy': {
      'instruction': 'ಪದೊಕುಲೆನ್ ನೆಂಪು ಮಲ್ಪುಲೆ',
      'wordsToRemember': ['ಕಾರ್', 'ಸೇಬು', 'ಇಲ್ಲ್', 'ಪೆನ್', 'ನೀರ್'],
      'distractors': ['ಮೇಜ್', 'ಪೇರ್', 'ಪುಸ್ತಕ', 'ಪಕ್ಕಿ', 'ಮೀನ್'],
    },
    'en': {
      'instruction': 'Remember the words',
      'wordsToRemember': ['CAR', 'APPLE', 'HOUSE', 'PEN', 'WATER'],
      'distractors': ['TABLE', 'MILK', 'BOOK', 'BIRD', 'FISH'],
    },
  };

  // ============================================================
  // 5. Phrase recall (incidental memory)
  // ============================================================
  static const Map<String, Map<String, dynamic>> phraseRecall = {
    'kn': {
      'instruction': 'ನೀವು ಆರಂಭದಲ್ಲಿ ಓದಿದ ವಾಕ್ಯವನ್ನು ಆರಿಸಿ',
      'options': [
        'ನೀರು ಕುಡಿಯಿರಿ',
        'ಹಾಡು ಹಾಡಿ',
        'ಕಣ್ಣು ಮುಚ್ಚಿಕೊಳ್ಳಿ',
        'ನಾನು ಒಳ್ಳೆಯ ವ್ಯಕ್ತಿ',
        'ಚಪ್ಪಾಳೆ ತಟ್ಟಿ',
      ],
      'correct': 'ನಾನು ಒಳ್ಳೆಯ ವ್ಯಕ್ತಿ',
    },
    'tcy': {
      'instruction': 'ಈರ್ ದುಂಬು ಪಂತಿನ ವಾಕ್ಯೊನು ಇತ್ತೆ ಆಯ್ಕೆ ಮಲ್ಪುಲೆ.',
      'options': [
        'ನೀರ್ ಪರ್ಲೆ',
        'ಒಂಜಿ ಪದ್ಯನ್ ಪನ್ಲೆ',
        'ಕಣ್ಣ್ ಮುಚ್ಚುಲೆ',
        'ಯಾನ್ ಒರಿ ಎಡ್ಡೆ ವ್ಯಕ್ತಿ',
        'ಕೈನ್ ತಟ್ಟಲೆ',
      ],
      'correct': 'ಯಾನ್ ಒರಿ ಎಡ್ಡೆ ವ್ಯಕ್ತಿ',
    },
    'en': {
      'instruction': 'SELECT THE PHRASE YOU READ EARLIER IN THE BEGINNING',
      'options': [
        'DRINK WATER',
        'SING A SONG',
        'CLOSE YOUR EYES',
        'I AM A GOOD PERSON',
        'CLAP YOUR HANDS',
      ],
      'correct': 'I AM A GOOD PERSON',
    },
  };

  // ============================================================
  // 6. Orientation questions and options
  // ============================================================
  static const Map<String, Map<String, String>> orientationQuestions = {
    'kn': {
      'month': 'ಇದು ಯಾವ ತಿಂಗಳು?',
      'year': 'ಇದು ಯಾವ ವರ್ಷ?',
      'day': 'ಇಂದು ವಾರದ ಯಾವ ದಿನ?',
      'state': 'ನಾವು ಈಗ ಯಾವ ರಾಜ್ಯದಲ್ಲಿದ್ದೇವೆ?',
    },
    'tcy': {
      'month': 'ಉಂದು ವೊವ್ ತಿಂಗೊಲ್?',
      'year': 'ನಮ ವೊವ್ ವರ್ಷೊಡ್ ಉಲ್ಲ?',
      'day': 'ಇನಿ ವಾರೊಡ್ ವೊವ್ ದಿನ?',
      'state': 'ಇತ್ತೆ ನಮ ವಾ ರಾಜ್ಯೊಡು ಉಲ್ಲ',
    },
    'en': {
      'month': 'WHAT MONTH IS THIS?',
      'year': 'WHAT YEAR IS THIS?',
      'day': 'WHAT DAY OF WEEK IS IT, TODAY?',
      'state': 'WHAT STATE ARE WE IN RIGHT NOW?',
    },
  };

  static const Map<String, List<String>> monthOptions = {
    'kn': [
      'ಜನವರಿ',
      'ಫೆಬ್ರವರಿ',
      'ಮಾರ್ಚ್',
      'ಏಪ್ರಿಲ್',
      'ಮೇ',
      'ಜೂನ್',
      'ಜುಲೈ',
      'ಆಗಸ್ಟ್',
      'ಸೆಪ್ಟೆಂಬರ್',
      'ಅಕ್ಟೋಬರ್',
      'ನವೆಂಬರ್',
      'ಡಿಸೆಂಬರ್',
    ],
    'tcy': [
      'ಜನವರಿ',
      'ಫೆಬ್ರವರಿ',
      'ಮಾರ್ಚ್',
      'ಏಪ್ರಿಲ್',
      'ಮೇ',
      'ಜೂನ್',
      'ಜುಲೈ',
      'ಆಗಸ್ಟ್',
      'ಸೆಪ್ಟೆಂಬರ್',
      'ಅಕ್ಟೋಬರ್',
      'ನವೆಂಬರ್',
      'ಡಿಸೆಂಬರ್',
    ],
    'en': [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
  };

  static const Map<String, List<String>> dayOptions = {
    'kn': [
      'ಭಾನುವಾರ',
      'ಸೋಮವಾರ',
      'ಮಂಗಳವಾರ',
      'ಬುಧವಾರ',
      'ಗುರುವಾರ',
      'ಶುಕ್ರವಾರ',
      'ಶನಿವಾರ',
    ],
    'tcy': [
      'ಅಯಿತಾರ',
      'ಸೋಮಾರ',
      'ಅಂಗಾರ',
      'ಬುದಾರ',
      'ಗುರುವಾರ',
      'ಶುಕ್ರಾರ',
      'ಶನಿವಾರ',
    ],
    'en': [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ],
  };

  static const Map<String, List<String>> stateOptions = {
    'kn': ['ಆಂಧ್ರಪ್ರದೇಶ', 'ಗೋವಾ', 'ಕರ್ನಾಟಕ', 'ಕೇರಳ', 'ತಮಿಳುನಾಡು'],
    'tcy': ['ಆಂಧ್ರಪ್ರದೇಶ', 'ಗೋವಾ', 'ಕರ್ನಾಟಕ', 'ಕೇರಳ', 'ತಮಿಳುನಾಡು'],
    'en': ['Andhra Pradesh', 'Goa', 'Karnataka', 'Kerala', 'Tamil Nadu'],
  };

  static const int correctStateIndex = 2; // Karnataka

  // ============================================================
  // 7. Math problems
  // ============================================================
  static const Map<String, Map<String, dynamic>> mathProblems = {
    'kn': {
      'problem':
          'ನೀವು ₹100 ತಕೊಂಡು ಅಂಗಡಿಗೆ ಹೋಗುತ್ತೀರಿ.\n'
          'ಒಂದು ಡಜನ್ ಸೇಬುಗಳನ್ನು ₹7ಗೆ ಮತ್ತು ಒಂದು ಸೈಕಲ್ ಅನ್ನು ₹60ಗೆ ಖರೀದಿಸುತ್ತೀರಿ.\n'
          'ನೀವು ಎಷ್ಟು ಖರ್ಚು ಮಾಡಿದ್ದೀರಿ?',
      'correctAnswer': 67,
      'followUpProblem': 'ಆ ಖರೀದಿಯ ನಂತರ, ನಿಮ್ಮ ಬಳಿ ಎಷ್ಟು ಹಣ ಉಳಿದಿದೆ?',
      'followUpAnswer': 33,
    },
    'tcy': {
      'problem':
          'ಈರ್ 100 ರೂಪಾಯಿ ಪತೊಂದು ಅಂಗಡಿಗ್ ಪೋಪರ್.\n'
          'ಒಂಜಿ ಡಜನ್ ಸೇಬುನ್ 7 ರೂಪಾಯಿಗ್ ಬೊಕ್ಕ ಒಂಜಿ ಸೈಕಲ್ನ್ 60 ರೂಪಾಯಿಗ್ ದೆತೊನುವರ್.\n'
          'ಈರ್ ಏತ್ ಖರ್ಚು ಮಲ್ತರ್?',
      'correctAnswer': 67,
      'followUpProblem': 'ಅವ್ ಪೂರ ದೆತೂಂದು ಬೊಕ್ಕ ಏತ್ ಕಾಸ್ ವೊರಿಂಡ್?',
      'followUpAnswer': 33,
    },
    'en': {
      'problem':
          'You go to the store with exactly ₹100.\n'
          'You buy a dozen apples for ₹7 and a cycle for ₹60.\n'
          'How much did you spend?',
      'correctAnswer': 67,
      'followUpProblem': 'After that purchase, how much do you have left?',
      'followUpAnswer': 33,
    },
  };
}
