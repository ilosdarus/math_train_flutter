import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class Game24Screen extends StatefulWidget {
  const Game24Screen({super.key});

  @override
  State<Game24Screen> createState() => _Game24ScreenState();
}

class _Game24ScreenState extends State<Game24Screen> {
  late List<int> _numbers;
  String _expression = '';
  int _score = 0;
  bool _showResult = false;
  bool _isCorrect = false;
  String _resultMessage = '';
  List<int> _usedNumbers = [];

  @override
  void initState() {
    super.initState();
    _generateNewNumbers();
  }

  void _generateNewNumbers() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    setState(() {
      _numbers = gameProvider.generate24Numbers();
      _expression = '';
      _showResult = false;
      _usedNumbers = [];
    });
  }

  void _addToExpression(String value) {
    if (_showResult) return;

    setState(() {
      if (value.length == 1 && int.tryParse(value) != null) {
        final num = int.parse(value);
        final availableCount = _numbers.where((n) => n == num).length;
        final usedCount = _usedNumbers.where((n) => n == num).length;
        
        if (usedCount < availableCount) {
          _usedNumbers.add(num);
          _expression += value;
        }
      } else {
        _expression += value;
      }
    });
  }

  void _clearLast() {
    if (_showResult) return;
    
    setState(() {
      if (_expression.isNotEmpty) {
        final lastChar = _expression[_expression.length - 1];
        if (int.tryParse(lastChar) != null) {
          final num = int.parse(lastChar);
          if (_usedNumbers.contains(num)) {
            _usedNumbers.removeLast();
          }
        }
        _expression = _expression.substring(0, _expression.length - 1);
      }
    });
  }

  void _clearAll() {
    if (_showResult) return;
    
    setState(() {
      _expression = '';
      _usedNumbers = [];
    });
  }

  void _checkAnswer() {
    if (_showResult || _expression.isEmpty) return;

    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final isCorrect = gameProvider.evaluate24Expression(_expression, _numbers);

    setState(() {
      _showResult = true;
      _isCorrect = isCorrect;

      if (isCorrect) {
        _score += 10;
        _resultMessage = '🎉 恭喜！答案正确！';
      } else {
        _resultMessage = '❌ 答案不正确，再想想吧！';
      }
    });
  }

  void _skip() {
    _generateNewNumbers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('算24点'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '分数: $_score',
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
            colors: [Colors.red, Color(0xFFB71C1C)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.all(16),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: _numbers.map((num) {
                              final isUsed = _usedNumbers.contains(num);
                              return Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: isUsed ? Colors.grey[300] : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: isUsed ? Colors.grey : Colors.red,
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    num.toString(),
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: isUsed ? Colors.grey : Colors.red,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          Container(
                            height: 60,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Center(
                              child: Text(
                                _expression.isEmpty ? '请输入算式，例如: 3×(4+5-1)' : _expression,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _expression.isEmpty ? Colors.grey : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                          if (_showResult)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _isCorrect ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                _resultMessage,
                                style: TextStyle(
                                  fontSize: 20,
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
              ),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildNumberButton(_numbers[0].toString()),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildNumberButton(_numbers[1].toString()),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildNumberButton(_numbers[2].toString()),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildNumberButton(_numbers[3].toString()),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildOperatorButton('+'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildOperatorButton('-'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildOperatorButton('×'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildOperatorButton('÷'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildOperatorButton('('),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildOperatorButton(')'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: _buildActionButton(
                              '删除',
                              Colors.orange,
                              _clearLast,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              '清空',
                              Colors.grey,
                              _clearAll,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildActionButton(
                              '跳过',
                              Colors.blue,
                              _skip,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: _buildActionButton(
                              _showResult ? '下一题' : '提交',
                              _showResult ? Colors.green : Colors.red,
                              _showResult ? _generateNewNumbers : _checkAnswer,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String value) {
    final num = int.parse(value);
    final isUsed = _usedNumbers.where((n) => n == num).length >= 
                   _numbers.where((n) => n == num).length;

    return ElevatedButton(
      onPressed: isUsed || _showResult ? null : () => _addToExpression(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: isUsed ? Colors.grey[300] : Colors.white,
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: isUsed ? Colors.grey : Colors.black87,
        disabledForegroundColor: Colors.grey,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 4,
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildOperatorButton(String value) {
    return ElevatedButton(
      onPressed: _showResult ? null : () => _addToExpression(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue[100],
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: Colors.blue,
        disabledForegroundColor: Colors.grey,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 4,
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 4,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
