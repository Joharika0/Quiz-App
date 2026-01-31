import 'package:flutter/material.dart';
import 'dart:async'; // Required for Timer
import 'package:provider/provider.dart'; // Allowed package
import 'dart:math'; // Required for shuffling

// --- DATA_MODEL ---
class QuizData extends ChangeNotifier {
  String? _selectedCategory;
  int _currentIndex = 0;
  int _score = 0;
  bool _isAnswered = false;
  String? _selectedAnswer;
  bool _quizStarted = false;
  bool _isPaused = false;
  Timer? _timer;
  int _secondsRemaining = _maxSecondsPerQuestion;
  final List<Map<String, dynamic>> _userAnswerLog = [];

  // New member for dynamically generated questions for the "Random Quiz" category
  List<Map<String, Object>> _dynamicQuestions = [];

  static const int _maxSecondsPerQuestion = 10;
  // Changed category name from "All Questions (Random)" to "Random Quiz"
  static const String _randomQuizCategoryName = 'Random Quiz';

  // Category-wise quiz data, now including icons for the category cards
  static const Map<String, Map<String, Object>> allQuizData = {
    'General Knowledge': {
      'icon': Icons.lightbulb_outline,
      'questions': [
        {
          'question': 'What is the capital of France?',
          'answers': ['Paris', 'London', 'Berlin', 'Madrid'],
          'correct': 'Paris'
        },
        {
          'question': 'Who painted the Mona Lisa?',
          'answers': [
            'Vincent Van Gogh',
            'Leonardo da Vinci',
            'Picasso',
            'Michelangelo'
          ],
          'correct': 'Leonardo da Vinci'
        },
        {
          'question': 'Which planet is closest to the Sun?',
          'answers': ['Venus', 'Mercury', 'Earth', 'Mars'],
          'correct': 'Mercury'
        },
        {
          'question': 'Who is known as the Father of Computers?',
          'answers': ['Alan Turing', 'Charles Babbage', 'Bill Gates', 'Steve Jobs'],
          'correct': 'Charles Babbage'
        },
        {
          'question': 'Which country is known as the Land of the Rising Sun?',
          'answers': ['China', 'Japan', 'Thailand', 'Korea'],
          'correct': 'Japan'
        },
        {
          'question': 'Which gas do humans exhale during respiration?',
          'answers': ['Oxygen', 'Hydrogen', 'Carbon Dioxide', 'Nitrogen'],
          'correct': 'Carbon Dioxide'
        },
        {
          'question': 'What is the largest mammal on Earth?',
          'answers': ['Elephant', 'Blue Whale', 'Shark', 'Giraffe'],
          'correct': 'Blue Whale'
        },
      ],
    },
    'Science': {
      'icon': Icons.science,
      'questions': [
        {
          'question': 'Which planet is known as the Red Planet?',
          'answers': ['Earth', 'Mars', 'Venus', 'Jupiter'],
          'correct': 'Mars'
        },
        {
          'question': 'What is the chemical symbol for water?',
          'answers': ['O2', 'H2O', 'CO2', 'NaCl'],
          'correct': 'H2O'
        },
        {
          'question': 'Which planet has the most moons?',
          'answers': ['Jupiter', 'Earth', 'Mars', 'Venus'],
          'correct': 'Jupiter'
        },
        {
          'question': 'What is the powerhouse of the cell?',
          'answers': ['Nucleus', 'Ribosome', 'Mitochondria', 'Chloroplast'],
          'correct': 'Mitochondria'
        },
        {
          'question': 'What gas do plants release during photosynthesis?',
          'answers': ['Carbon Dioxide', 'Oxygen', 'Hydrogen', 'Nitrogen'],
          'correct': 'Oxygen'
        },
        {
          'question': 'Which organ purifies blood in humans?',
          'answers': ['Heart', 'Liver', 'Kidney', 'Lungs'],
          'correct': 'Kidney'
        },
        {
          'question': 'Which metal is liquid at room temperature?',
          'answers': ['Mercury', 'Iron', 'Copper', 'Aluminium'],
          'correct': 'Mercury'
        },
      ],
    },
    'Flutter & Dart': {
      'icon': Icons.code,
      'questions': [
        {
          'question': 'Which programming language does Flutter use?',
          'answers': ['Java', 'Kotlin', 'Swift', 'Dart'],
          'correct': 'Dart'
        },
        {
          'question': 'Who created Flutter?',
          'answers': ['Microsoft', 'Apple', 'Google', 'Amazon'],
          'correct': 'Google'
        },
        {
          'question': 'Which widget allows scrolling in Flutter?',
          'answers': ['Row', 'Column', 'ListView', 'Container'],
          'correct': 'ListView'
        },
        {
          'question': 'Which keyword is used to create a constant in Dart?',
          'answers': ['let', 'const', 'final', 'static'],
          'correct': 'const'
        },
        {
          'question': 'In Flutter, which widget is used for layouts?',
          'answers': ['Container', 'LayoutBuilder', 'Scaffold', 'Row and Column'],
          'correct': 'Row and Column' 
        },
        {
          'question': 'What year was Dart first released?',
          'answers': ['2010', '2011', '2015', '2018'],
          'correct': '2011'
        },
      ],
    },
    'Math': {
      'icon': Icons.calculate,
      'questions': [
        {
          'question': 'What is 15 * 8?',
          'answers': ['100', '120', '130', '110'],
          'correct': '120'
        },
        {
          'question': 'Solve for x: 3x + 7 = 22',
          'answers': ['3', '4', '5', '6'],
          'correct': '5'
        },
        {
          'question': 'What is 1/4 + 1/3?',
          'answers': ['5/12', '2/7', '7/12', '1/12'],
          'correct': '7/12'
        },
        {
          'question': 'What is the value of Pi (π) to two decimal places?',
          'answers': ['3.12', '3.16', '3.14', '3.10'],
          'correct': '3.14'
        },
        {
          'question': 'What is 7! (7 factorial)?',
          'answers': ['720', '1440', '5040', '2520'],
          'correct': '5040'
        },
        {
          'question': 'If a square has an area of 64, what is the length of its side?',
          'answers': ['6', '7', '8', '9'],
          'correct': '8'
        },
        {
          'question': 'What is 2^5?',
          'answers': ['16', '32', '64', '128'],
          'correct': '32'
        },
      ],
    },
    _randomQuizCategoryName: {
      'icon': Icons.shuffle,
      'questions': [] // Placeholder, actual questions will be dynamic and shuffled
    }
  };

  QuizData();

  String? get selectedCategory => _selectedCategory;
  int get currentIndex => _currentIndex;
  int get score => _score;
  bool get isAnswered => _isAnswered;
  String? get selectedAnswer => _selectedAnswer;
  bool get quizStarted => _quizStarted;
  bool get isPaused => _isPaused;
  int get secondsRemaining => _secondsRemaining;
  List<Map<String, dynamic>> get userAnswerLog => _userAnswerLog;
  int get maxSecondsPerQuestion => _maxSecondsPerQuestion;

  List<Map<String, Object>> get currentQuestions {
    if (_selectedCategory == _randomQuizCategoryName) {
      return _dynamicQuestions;
    }
    if (_selectedCategory == null) return [];
    return allQuizData[_selectedCategory]!['questions']
        as List<Map<String, Object>>;
  }

  Map<String, Object> get currentQuestionData {
    return currentQuestions[_currentIndex];
  }

  void _startTimerInternal() {
    _timer?.cancel();
    if (_isPaused) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        _secondsRemaining--;
        notifyListeners();
      } else {
        _timer?.cancel();
        nextQuestion(fromTimer: true);
      }
    });
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    _currentIndex = 0;
    _score = 0;
    _isAnswered = false;
    _selectedAnswer = null;
    _quizStarted = false;
    _isPaused = false;
    _userAnswerLog.clear();
    _timer?.cancel();
    _secondsRemaining = _maxSecondsPerQuestion;

    if (category == _randomQuizCategoryName) {
      _generateAndShuffleAllQuestions();
    } else {
      _dynamicQuestions.clear(); // Clear dynamic questions if another category is selected
    }
    notifyListeners();
  }

  void _generateAndShuffleAllQuestions() {
    List<Map<String, Object>> combinedQuestions = [];
    for (final MapEntry<String, Map<String, Object>> entry
        in allQuizData.entries) {
      if (entry.key != _randomQuizCategoryName) {
        // Exclude the dynamic category itself when collecting questions
        combinedQuestions.addAll(entry.value['questions'] as List<Map<String, Object>>);
      }
    }
    combinedQuestions.shuffle(Random());
    _dynamicQuestions = combinedQuestions;
  }

  void startQuiz() {
    _quizStarted = true;
    _secondsRemaining = _maxSecondsPerQuestion;
    _startTimerInternal();
    notifyListeners();
  }

  void selectAnswer(String answer) {
    if (_isAnswered || _isPaused) return;

    _isAnswered = true;
    _selectedAnswer = answer;
    final String correct = currentQuestionData['correct'] as String;
    if (answer == correct) {
      _score++;
    }
    _timer?.cancel();
    notifyListeners();
  }

  void nextQuestion({bool fromTimer = false}) {
    final String questionText = currentQuestionData['question'] as String;
    final String correctAnswer = currentQuestionData['correct'] as String;
    final bool wasCorrect = (_selectedAnswer == correctAnswer);

    _userAnswerLog.add({
      'question': questionText,
      'selected': _selectedAnswer,
      'correct': correctAnswer,
      'isCorrect': wasCorrect,
      'answeredInTime': !fromTimer,
    });

    _isAnswered = false;
    _selectedAnswer = null;
    _secondsRemaining = _maxSecondsPerQuestion;

    if (_currentIndex < currentQuestions.length - 1) {
      _currentIndex++;
      _startTimerInternal();
    } else {
      _timer?.cancel();
    }
    notifyListeners();
  }

  void togglePauseResume() {
    _isPaused = !_isPaused;
    if (_isPaused) {
      _timer?.cancel();
    } else {
      _startTimerInternal();
    }
    notifyListeners();
  }

  void resetQuiz() {
    _selectedCategory = null;
    _currentIndex = 0;
    _score = 0;
    _isAnswered = false;
    _selectedAnswer = null;
    _quizStarted = false;
    _isPaused = false;
    _userAnswerLog.clear();
    _timer?.cancel();
    _secondsRemaining = _maxSecondsPerQuestion;
    _dynamicQuestions.clear(); // Clear dynamic questions on full reset
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// --- UTILITY FUNCTIONS FOR NAVIGATION ---
PageRouteBuilder<T> _buildFadeTransitionRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (BuildContext context, Animation<double> animation,
            Animation<double> secondaryAnimation) =>
        page,
    transitionsBuilder: (BuildContext context, Animation<double> animation,
        Animation<double> secondaryAnimation, Widget child) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeIn,
        ),
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}

void main() => runApp(
      ChangeNotifierProvider<QuizData>(
        create: (BuildContext context) => QuizData(),
        builder: (BuildContext context, Widget? child) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          home: const CategorySelectionScreen(),
        ),
      ),
    );

// --- SCREENS ---

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const double horizontalPadding = 16.0;
    const double cardSpacing = 20.0;
    final double screenWidth = MediaQuery.of(context).size.width;
    final int crossAxisCount = screenWidth > 600 ? 3 : 2;

    double cardWidth = (screenWidth - (horizontalPadding * 2) - ((crossAxisCount - 1) * cardSpacing)) / crossAxisCount;
    // Ensure cardWidth is not negative or zero
    cardWidth = max(0.0, cardWidth);

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Select a Quiz Category'),
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(horizontalPadding),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              margin: const EdgeInsets.only(bottom: 20),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(Icons.category,
                        size: 60, color: Theme.of(context).primaryColor),
                    const SizedBox(height: 15),
                    Text(
                      'Test Your Knowledge!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColorDark,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Choose a category to start your quiz adventure.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView( // Use SingleChildScrollView to prevent overflow when using Wrap
                child: Wrap(
                  alignment: WrapAlignment.center, // Align items to center
                  spacing: cardSpacing,
                  runSpacing: cardSpacing,
                  children:
                      QuizData.allQuizData.keys.map<Widget>((String categoryName) {
                    final Map<String, Object> categoryData = QuizData.allQuizData[categoryName]!;
                    final bool isRandomQuiz = categoryName == QuizData._randomQuizCategoryName;

                    return SizedBox(
                      width: cardWidth,
                      child: CategoryCard(
                        categoryName: categoryName,
                        icon: categoryData['icon'] as IconData,
                        isHighlighted: isRandomQuiz, // Highlight the "Random Quiz" category
                        onTap: () {
                          Provider.of<QuizData>(context, listen: false).selectCategory(categoryName);
                          Navigator.of(context).push<void>(_buildFadeTransitionRoute<void>(
                            QuizStartScreen(categoryName: categoryName),
                          ));
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizStartScreen extends StatelessWidget {
  final String categoryName;

  const QuizStartScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final QuizData quizData = Provider.of<QuizData>(context, listen: false);
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Start Quiz'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            quizData.resetQuiz();
            Navigator.of(context).pop();
          },
        ),
        elevation: 4,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 6,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.quiz, size: 80, color: Colors.blue),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome to the $categoryName Quiz!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Rules:\n'
                    '1. Each question has ${quizData.maxSecondsPerQuestion} seconds.\n'
                    '2. If you don\'t answer in time, the question will be marked incorrect.\n'
                    '3. You cannot change your answer once selected.\n'
                    'Good luck!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: () {
                      quizData.startQuiz();
                      Navigator.of(context).pushReplacement<void, void>(_buildFadeTransitionRoute<void>(
                        const QuizPlayScreen(),
                      ));
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Quiz'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class QuizPlayScreen extends StatelessWidget {
  const QuizPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizData>(
      builder: (BuildContext context, QuizData quizData, Widget? child) {
        // Defensive check: If category is null or no questions, it implies an error in state.
        if (quizData.selectedCategory == null || quizData.currentQuestions.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            // Navigate back to the very first route (CategorySelectionScreen)
            // and optionally show an error message.
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
            }
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error: Quiz data not loaded correctly. Please select a category again.'),
                duration: Duration(seconds: 3),
              ),
            );
          });
          // Return a placeholder or error screen to avoid rendering issues with null data
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.error_outline, size: 50, color: Colors.red),
                  SizedBox(height: 10),
                  Text('Quiz data missing or invalid.'),
                  Text('Returning to category selection.'),
                ],
              ),
            ),
          );
        }

        final List<Map<String, Object>> currentQuestions = quizData.currentQuestions;
        final Map<String, Object> question = quizData.currentQuestionData;
        final List<String> answers = question['answers'] as List<String>;
        final String correctAnswer = question['correct'] as String;

        final bool isButtonDisabled = quizData.isAnswered || quizData.isPaused || quizData.secondsRemaining == 0;

        return Scaffold(
          backgroundColor: Colors.blue[50],
          appBar: AppBar(
            // Access selectedCategory directly as it's now guaranteed non-null by the guard
            title: Text('${quizData.selectedCategory} Quiz'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                quizData.resetQuiz();
                Navigator.of(context).pop();
              },
            ),
            actions: <Widget>[
              IconButton(
                icon: Icon(quizData.isPaused ? Icons.play_arrow : Icons.pause),
                onPressed: quizData.togglePauseResume,
                tooltip: quizData.isPaused ? 'Resume Quiz' : 'Pause Quiz',
              ),
              IconButton(
                icon: const Icon(Icons.home),
                onPressed: () {
                  quizData.resetQuiz();
                  Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
                },
                tooltip: 'Back to Categories',
              ),
            ],
            elevation: 4,
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Question Progress
                LinearProgressIndicator(
                  value: (quizData.currentIndex + 1) / currentQuestions.length,
                  color: Theme.of(context).primaryColor,
                  backgroundColor: Colors.grey[300],
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 20),
                // Timer and Score
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Question ${quizData.currentIndex + 1}/${currentQuestions.length}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.timer,
                          size: 20,
                          color: quizData.secondsRemaining <= 3 && !quizData.isPaused
                              ? Colors.red
                              : Colors.black,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${quizData.secondsRemaining} s',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: quizData.secondsRemaining <= 3 && !quizData.isPaused
                                ? Colors.red
                                : Colors.black,
                          ),
                        ),
                        const SizedBox(width: 20),
                        const Icon(Icons.star, size: 20, color: Colors.amber),
                        const SizedBox(width: 5),
                        Text(
                          'Score: ${quizData.score}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Card(
                    key: ValueKey<int>(quizData.currentIndex), // Key for animation
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            question['question'] as String,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 20),
                          Flexible(
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: answers.length,
                              itemBuilder: (BuildContext context, int index) {
                                final String answer = answers[index];
                                Color buttonColor = Theme.of(context).primaryColor.withOpacity(0.8);
                                Color textColor = Colors.white;
                                IconData? icon;

                                if (quizData.isAnswered) {
                                  if (answer == correctAnswer) {
                                    buttonColor = Colors.green[600]!;
                                    icon = Icons.check_circle;
                                  } else if (answer == quizData.selectedAnswer) {
                                    buttonColor = Colors.red[600]!;
                                    icon = Icons.cancel;
                                  } else {
                                    buttonColor = Colors.grey[400]!;
                                    textColor = Colors.black87;
                                  }
                                } else if (quizData.secondsRemaining == 0 || quizData.isPaused) {
                                  buttonColor = Colors.grey[300]!;
                                  textColor = Colors.black54;
                                }

                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: buttonColor,
                                      foregroundColor: textColor,
                                      padding: const EdgeInsets.all(15),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: isButtonDisabled || quizData.isAnswered ? 2 : 4,
                                    ),
                                    onPressed: isButtonDisabled
                                        ? null
                                        : () => quizData.selectAnswer(answer),
                                    icon: icon != null
                                        ? Icon(icon, color: textColor)
                                        : const SizedBox.shrink(),
                                    label: Text(
                                      answer,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 18, color: textColor),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: (quizData.isAnswered || quizData.secondsRemaining == 0) && !quizData.isPaused
                      ? () {
                          if (quizData.currentIndex == currentQuestions.length - 1) {
                            quizData.nextQuestion();
                            Navigator.of(context).pushReplacement<void, void>(_buildFadeTransitionRoute<void>(
                              const ReviewAnswersScreen(),
                            ));
                          } else {
                            quizData.nextQuestion();
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    quizData.currentIndex == currentQuestions.length - 1
                        ? 'Finish Quiz'
                        : 'Next Question',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


class ReviewAnswersScreen extends StatelessWidget {
  const ReviewAnswersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizData>(
      builder: (BuildContext context, QuizData quizData, Widget? child) {
        // Defensive check for ReviewAnswersScreen as well
        if (quizData.selectedCategory == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
            }
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error: Quiz category not found for review. Returning to categories.'),
                duration: Duration(seconds: 3),
              ),
            );
          });
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(Icons.error_outline, size: 50, color: Colors.red),
                  SizedBox(height: 10),
                  Text('Quiz review data missing.'),
                  Text('Returning to category selection.'),
                ],
              ),
            ),
          );
        }

        final String categoryName = quizData.selectedCategory!; // Now safe due to guard
        final List<Map<String, dynamic>> userAnswerLog = quizData.userAnswerLog;
        final int totalScore = quizData.score;
        final int totalQuestions = quizData.currentQuestions.length;

        return Scaffold(
          backgroundColor: Colors.blue[50],
          appBar: AppBar(
            title: Text('$categoryName Review'),
            elevation: 4,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                quizData.resetQuiz();
                Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
              },
            ),
            actions: <Widget>[
              IconButton(
                icon: const Icon(Icons.home),
                onPressed: () {
                  quizData.resetQuiz();
                  Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
                },
                tooltip: 'Back to Categories',
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: <Widget>[
                Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Quiz Summary',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Score: $totalScore / $totalQuestions',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: userAnswerLog.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Map<String, dynamic> logEntry = userAnswerLog[index];
                      final String question = logEntry['question'] as String;
                      final String? selectedAnswer = logEntry['selected'] as String?;
                      final String correctAnswer = logEntry['correct'] as String;
                      final bool isCorrect = logEntry['isCorrect'] as bool;
                      final bool answeredInTime = logEntry['answeredInTime'] as bool;

                      IconData icon = Icons.help_outline;
                      Color iconColor = Colors.grey;
                      String feedbackText = '';

                      if (isCorrect) {
                        icon = Icons.check_circle;
                        iconColor = Colors.green;
                        feedbackText = 'Correct!';
                      } else {
                        icon = Icons.cancel;
                        iconColor = Colors.red;
                        if (selectedAnswer == null) {
                          feedbackText = answeredInTime
                              ? 'No answer selected.'
                              : 'Time ran out.';
                        } else {
                          feedbackText = 'Incorrect!';
                        }
                      }

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(icon, color: iconColor),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Question ${index + 1}: $question',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Text(
                                'Your Answer: ${selectedAnswer ?? 'N/A'}',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isCorrect ? Colors.green[700] : Colors.red[700],
                                ),
                              ),
                              Text(
                                'Correct Answer: $correctAnswer',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Feedback: $feedbackText',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: isCorrect ? Colors.green[500] : Colors.red[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String categoryName;
  final IconData icon;
  final VoidCallback onTap;
  final bool isHighlighted; // New property for highlighting

  const CategoryCard({
    super.key,
    required this.categoryName,
    required this.icon,
    required this.onTap,
    this.isHighlighted = false, // Default to false
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isHighlighted ? 8 : 6, // Slightly higher elevation for highlighted card
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isHighlighted
            ? BorderSide(color: Colors.amber.shade700, width: 3) // Gold border for highlighting
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                isHighlighted ? Colors.orange.shade700 : Theme.of(context).primaryColor.withOpacity(0.7),
                isHighlighted ? Colors.amber.shade700 : Theme.of(context).primaryColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 50,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                Text(
                  categoryName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
