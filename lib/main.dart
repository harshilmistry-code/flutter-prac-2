import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Learning for Kids',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MathHomePage(),
    );
  }
}

class MathHomePage extends StatefulWidget {
  const MathHomePage({super.key});

  @override
  State<MathHomePage> createState() => _MathHomePageState();
}

class _MathHomePageState extends State<MathHomePage> with TickerProviderStateMixin {
  String selectedOperation = 'addition';
  int score = 0;
  int num1 = 0;
  int num2 = 0;
  int correctAnswer = 0;
  List<int> options = [];
  String? selectedAnswer;
  bool showResult = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  final Map<String, Map<String, dynamic>> operations = {
    'addition': {
      'symbol': '+',
      'emoji': '➕',
      'color': Colors.green,
      'title': 'Addition',
    },
    'subtraction': {
      'symbol': '−',
      'emoji': '➖',
      'color': Colors.orange,
      'title': 'Subtraction',
    },
    'multiplication': {
      'symbol': '×',
      'emoji': '✖️',
      'color': Colors.purple,
      'title': 'Multiplication',
    },
    'division': {
      'symbol': '÷',
      'emoji': '➗',
      'color': Colors.red,
      'title': 'Division',
    },
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    generateProblem();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void generateProblem() {
    final random = Random();
    setState(() {
      showResult = false;
      selectedAnswer = null;

      switch (selectedOperation) {
        case 'addition':
          num1 = random.nextInt(20) + 1;
          num2 = random.nextInt(20) + 1;
          correctAnswer = num1 + num2;
          break;
        case 'subtraction':
          num1 = random.nextInt(20) + 10;
          num2 = random.nextInt(num1);
          correctAnswer = num1 - num2;
          break;
        case 'multiplication':
          num1 = random.nextInt(12) + 1;
          num2 = random.nextInt(12) + 1;
          correctAnswer = num1 * num2;
          break;
        case 'division':
          num2 = random.nextInt(10) + 1;
          correctAnswer = random.nextInt(12) + 1;
          num1 = num2 * correctAnswer;
          break;
      }

      // Generate multiple choice options
      options = [correctAnswer];
      while (options.length < 4) {
        int wrongAnswer;
        if (selectedOperation == 'division') {
          wrongAnswer = random.nextInt(15) + 1;
        } else {
          int range = correctAnswer > 10 ? correctAnswer : 20;
          wrongAnswer = random.nextInt(range * 2) + 1;
        }
        if (!options.contains(wrongAnswer)) {
          options.add(wrongAnswer);
        }
      }
      options.shuffle();
    });
  }

  void checkAnswer(String answer) {
    setState(() {
      selectedAnswer = answer;
      showResult = true;
    });

    if (int.parse(answer) == correctAnswer) {
      setState(() => score++);
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
    }

    // Auto generate next problem after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) generateProblem();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentOp = operations[selectedOperation]!;
    
    return Scaffold(
      backgroundColor: currentOp['color'].withOpacity(0.1),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${currentOp['emoji']}'),
            const SizedBox(width: 8),
            const Text(
              'Math Fun',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: currentOp['color'].withOpacity(0.2),
        centerTitle: true,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '$score',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: currentOp['color'],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Operation selector
          Container(
            margin: const EdgeInsets.all(16),
            child: Row(
              children: operations.entries.map((entry) {
                final isSelected = entry.key == selectedOperation;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => selectedOperation = entry.key);
                      generateProblem();
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? entry.value['color'] : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isSelected ? [
                          BoxShadow(
                            color: entry.value['color'].withOpacity(0.3),
                            spreadRadius: 1,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ] : [],
                      ),
                      child: Column(
                        children: [
                          Text(
                            entry.value['emoji'],
                            style: const TextStyle(fontSize: 20),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.value['symbol'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Problem display
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: currentOp['color'].withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Problem equation
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: currentOp['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$num1',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: currentOp['color'],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                currentOp['symbol'],
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: currentOp['color'],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                '$num2',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: currentOp['color'],
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Text(
                                '=',
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(width: 16),
                              const Text(
                                '?',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Answer options
                  GridView.builder(
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options[index].toString();
                      final isSelected = selectedAnswer == option;
                      final isCorrect = int.parse(option) == correctAnswer;
                      
                      Color buttonColor = Colors.grey.shade100;
                      Color textColor = Colors.black;
                      
                      if (showResult && isSelected) {
                        if (isCorrect) {
                          buttonColor = Colors.green;
                          textColor = Colors.white;
                        } else {
                          buttonColor = Colors.red;
                          textColor = Colors.white;
                        }
                      } else if (showResult && isCorrect) {
                        buttonColor = Colors.green;
                        textColor = Colors.white;
                      }

                      return Material(
                        color: buttonColor,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: showResult ? null : () => checkAnswer(option),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: currentOp['color'].withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                    ),
                                  ),
                                  if (showResult && isSelected)
                                    Icon(
                                      isCorrect ? Icons.check : Icons.close,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  if (showResult) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: int.parse(selectedAnswer!) == correctAnswer
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            int.parse(selectedAnswer!) == correctAnswer
                                ? Icons.celebration
                                : Icons.refresh,
                            color: int.parse(selectedAnswer!) == correctAnswer
                                ? Colors.green
                                : Colors.red,
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            int.parse(selectedAnswer!) == correctAnswer
                                ? 'Great Job! 🎉'
                                : 'Try Again! 💪',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: int.parse(selectedAnswer!) == correctAnswer
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
