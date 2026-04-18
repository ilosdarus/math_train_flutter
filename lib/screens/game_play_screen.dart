import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class GamePlayScreen extends StatefulWidget {
  final Difficulty difficulty;

  const GamePlayScreen({super.key, required this.difficulty});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  late Question _currentQuestion;
  int _currentQuestionIndex = 0;
  int _correctCount = 0;
  int _streak = 0;
  bool _isAnswered = false;
  int? _selectedAnswer;
  bool _isCorrect = false;
  final int _totalQuestions = 10;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
  }

  void _generateQuestion() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    setState(() {
      _currentQuestion = gameProvider.generateQuestion(widget.difficulty);
      _isAnswered = false;
      _selectedAnswer = null;
    });
  }

  void _selectAnswer(int answer) {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      _isCorrect = answer == _currentQuestion.answer;
    });

    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.recordAnswer(_isCorrect);

    if (_isCorrect) {
      _correctCount++;
      _streak++;
    } else {
      _streak = 0;
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_currentQuestionIndex < _totalQuestions - 1) {
        setState(() {
          _currentQuestionIndex++;
        });
        _generateQuestion();
      } else {
        _showResult();
      }
    });
  }

  void _showResult() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final accuracy = _correctCount / _totalQuestions;
    
    if (accuracy >= 0.7) {
      final difficultyLevel = Difficulty.values.indexOf(widget.difficulty) + 2;
      gameProvider.updateLevel(difficultyLevel);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Center(
          child: Text(
            accuracy >= 0.7 ? '🎉 挑战成功！' : '💪 继续加油！',
            style: TextStyle(
              fontSize: 24,
              color: accuracy >= 0.7 ? Colors.green : Colors.orange,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '正确：$_correctCount/$_totalQuestions',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            Text(
              '正确率：${(accuracy * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            if (accuracy >= 0.7)
              const Text(
                '已解锁下一关！',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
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
            child: const Text('再来一次'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _currentQuestionIndex = 0;
      _correctCount = 0;
      _streak = 0;
    });
    _generateQuestion();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(gameProvider.getDifficultyName(widget.difficulty)),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentQuestionIndex + 1}/$_totalQuestions',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue, Color(0xFF1565C0)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '正确: $_correctCount',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    if (_streak > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '🔥 连对: $_streak',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Card(
                  margin: const EdgeInsets.all(16),
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_currentQuestion.num1} ${gameProvider.getOperationSymbol(_currentQuestion.operation)} ${_currentQuestion.num2} = ?',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        if (_isAnswered)
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: Text(
                              _isCorrect ? '✅ 回答正确！' : '❌ 正确答案: ${_currentQuestion.answer}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _isCorrect ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: _currentQuestion.options.length,
                  itemBuilder: (context, index) {
                    final option = _currentQuestion.options[index];
                    final isSelected = _selectedAnswer == option;
                    final isCorrectAnswer = option == _currentQuestion.answer;

                    Color? buttonColor;
                    Color? textColor;

                    if (_isAnswered) {
                      if (isCorrectAnswer) {
                        buttonColor = Colors.green;
                        textColor = Colors.white;
                      } else if (isSelected && !_isCorrect) {
                        buttonColor = Colors.red;
                        textColor = Colors.white;
                      } else {
                        buttonColor = Colors.grey[300];
                        textColor = Colors.grey[600];
                      }
                    } else {
                      buttonColor = Colors.blue;
                      textColor = Colors.white;
                    }

                    return ElevatedButton(
                      onPressed: _isAnswered ? null : () => _selectAnswer(option),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        disabledBackgroundColor: buttonColor,
                        foregroundColor: textColor,
                        disabledForegroundColor: textColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        option.toString(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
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
    );
  }
}
