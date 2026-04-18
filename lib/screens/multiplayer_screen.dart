import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class MultiplayerScreen extends StatefulWidget {
  const MultiplayerScreen({super.key});

  @override
  State<MultiplayerScreen> createState() => _MultiplayerScreenState();
}

class _MultiplayerScreenState extends State<MultiplayerScreen> {
  final int _winScore = 10;
  
  int _player1Score = 0;
  int _player2Score = 0;
  
  late Question _player1Question;
  late Question _player2Question;
  
  bool _player1Answered = false;
  bool _player2Answered = false;
  
  int? _player1SelectedAnswer;
  int? _player2SelectedAnswer;
  
  bool _player1Correct = false;
  bool _player2Correct = false;
  
  bool _gameOver = false;
  String? _winner;
  
  bool _player1Waiting = false;
  bool _player2Waiting = false;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    setState(() {
      _player1Question = gameProvider.generateQuestion(Difficulty.easy100);
      _player2Question = gameProvider.generateQuestion(Difficulty.easy100);
      _player1Answered = false;
      _player2Answered = false;
      _player1SelectedAnswer = null;
      _player2SelectedAnswer = null;
      _player1Waiting = false;
      _player2Waiting = false;
    });
  }

  void _generatePlayer1Question() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    setState(() {
      _player1Question = gameProvider.generateQuestion(Difficulty.easy100);
      _player1Answered = false;
      _player1SelectedAnswer = null;
      _player1Waiting = false;
    });
  }

  void _generatePlayer2Question() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    setState(() {
      _player2Question = gameProvider.generateQuestion(Difficulty.easy100);
      _player2Answered = false;
      _player2SelectedAnswer = null;
      _player2Waiting = false;
    });
  }

  void _player1SelectAnswer(int answer) {
    if (_player1Answered || _gameOver || _player1Waiting) return;

    setState(() {
      _player1SelectedAnswer = answer;
      _player1Answered = true;
      _player1Correct = answer == _player1Question.answer;
      _player1Waiting = true;
    });

    if (_player1Correct) {
      _player1Score++;
      if (_player1Score >= _winScore) {
        _endGame('玩家1');
        return;
      }
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _generatePlayer1Question();
      }
    });
  }

  void _player2SelectAnswer(int answer) {
    if (_player2Answered || _gameOver || _player2Waiting) return;

    setState(() {
      _player2SelectedAnswer = answer;
      _player2Answered = true;
      _player2Correct = answer == _player2Question.answer;
      _player2Waiting = true;
    });

    if (_player2Correct) {
      _player2Score++;
      if (_player2Score >= _winScore) {
        _endGame('玩家2');
        return;
      }
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _generatePlayer2Question();
      }
    });
  }

  void _endGame(String winner) {
    setState(() {
      _gameOver = true;
      _winner = winner;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Center(
          child: Text(
            '🎉 游戏结束！',
            style: TextStyle(
              fontSize: 24,
              color: _winner == '玩家1' ? Colors.blue : Colors.red,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_winner 获胜！',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text('玩家1'),
                    Text(
                      '$_player1Score',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const Text(
                  ':',
                  style: TextStyle(fontSize: 24),
                ),
                Column(
                  children: [
                    const Text('玩家2'),
                    Text(
                      '$_player2Score',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('返回'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetGame();
            },
            child: const Text('再来一局'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _player1Score = 0;
      _player2Score = 0;
      _gameOver = false;
      _winner = null;
    });
    _generateQuestions();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: RotatedBox(
              quarterTurns: 2,
              child: _buildPlayerArea(
                context,
                playerName: '玩家1',
                score: _player1Score,
                question: _player1Question,
                isAnswered: _player1Answered,
                selectedAnswer: _player1SelectedAnswer,
                isCorrect: _player1Correct,
                primaryColor: Colors.blue,
                onSelectAnswer: _player1SelectAnswer,
                gameProvider: gameProvider,
                isDisabled: _player1Waiting,
              ),
            ),
          ),
          Container(
            height: 4,
            color: Colors.grey[300],
          ),
          Expanded(
            child: _buildPlayerArea(
              context,
              playerName: '玩家2',
              score: _player2Score,
              question: _player2Question,
              isAnswered: _player2Answered,
              selectedAnswer: _player2SelectedAnswer,
              isCorrect: _player2Correct,
              primaryColor: Colors.red,
              onSelectAnswer: _player2SelectAnswer,
              gameProvider: gameProvider,
              isDisabled: _player2Waiting,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerArea(
    BuildContext context, {
    required String playerName,
    required int score,
    required Question question,
    required bool isAnswered,
    required int? selectedAnswer,
    required bool isCorrect,
    required Color primaryColor,
    required Function(int) onSelectAnswer,
    required GameProvider gameProvider,
    required bool isDisabled,
  }) {
    return Container(
      color: primaryColor.withOpacity(0.1),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: primaryColor,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    playerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '$score/$_winScore',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                margin: const EdgeInsets.all(8),
                child: Card(
                  elevation: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${question.num1} ${gameProvider.getOperationSymbol(question.operation)} ${question.num2} = ?',
                                  style: TextStyle(
                                    fontSize: _calculateFontSize(constraints.maxWidth, question),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                ),
                              );
                            },
                          ),
                          if (isAnswered)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      isCorrect ? '✅ 正确！' : '❌ 答案: ${question.answer}',
                                      style: TextStyle(
                                        fontSize: constraints.maxWidth > 200 ? 18 : 14,
                                        color: isCorrect ? Colors.green : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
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
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(8),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    final option = question.options[index];
                    final isSelected = selectedAnswer == option;
                    final isCorrectAnswer = option == question.answer;
                    final isButtonDisabled = isAnswered || isDisabled;

                    Color? buttonColor;
                    Color? textColor;

                    if (isAnswered) {
                      if (isCorrectAnswer) {
                        buttonColor = Colors.green;
                        textColor = Colors.white;
                      } else if (isSelected && !isCorrect) {
                        buttonColor = Colors.red;
                        textColor = Colors.white;
                      } else {
                        buttonColor = Colors.grey[300];
                        textColor = Colors.grey[600];
                      }
                    } else if (isDisabled) {
                      buttonColor = Colors.grey[300];
                      textColor = Colors.grey[600];
                    } else {
                      buttonColor = primaryColor;
                      textColor = Colors.white;
                    }

                    return ElevatedButton(
                      onPressed: isButtonDisabled ? null : () => onSelectAnswer(option),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        disabledBackgroundColor: buttonColor,
                        foregroundColor: textColor,
                        disabledForegroundColor: textColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option.toString(),
                              style: TextStyle(
                                fontSize: constraints.maxWidth > 80 ? 28 : 20,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateFontSize(double maxWidth, Question question) {
    if (maxWidth < 200) {
      return 20;
    } else if (maxWidth < 250) {
      return 24;
    } else if (maxWidth < 300) {
      return 28;
    } else {
      return 32;
    }
  }
}
