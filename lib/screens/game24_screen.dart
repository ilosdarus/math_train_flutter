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
  
  List<bool> _usedIndices = [];
  List<String> _expressionTokens = [];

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
      _usedIndices = List<bool>.filled(_numbers.length, false);
      _expressionTokens = [];
    });
  }

  bool _canAddNumber() {
    if (_expressionTokens.isEmpty) return true;
    final lastToken = _expressionTokens.last;
    return ['+', '-', '×', '÷', '('].contains(lastToken);
  }

  bool _canAddOperator() {
    if (_expressionTokens.isEmpty) return false;
    final lastToken = _expressionTokens.last;
    return RegExp(r'\d+').hasMatch(lastToken) || lastToken == ')';
  }

  bool _canAddLeftParen() {
    if (_expressionTokens.isEmpty) return true;
    final lastToken = _expressionTokens.last;
    return ['+', '-', '×', '÷', '('].contains(lastToken);
  }

  bool _canAddRightParen() {
    if (_expressionTokens.isEmpty) return false;
    final leftParenCount = _expressionTokens.where((t) => t == '(').length;
    final rightParenCount = _expressionTokens.where((t) => t == ')').length;
    if (rightParenCount >= leftParenCount) return false;
    final lastToken = _expressionTokens.last;
    return RegExp(r'\d+').hasMatch(lastToken) || lastToken == ')';
  }

  void _addNumber(int index) {
    if (_showResult) return;
    if (_usedIndices[index]) return;
    if (!_canAddNumber()) return;

    final num = _numbers[index].toString();
    setState(() {
      _usedIndices[index] = true;
      _expressionTokens.add(num);
      _expression = _expressionTokens.join();
    });
  }

  void _addOperator(String op) {
    if (_showResult) return;
    if (!_canAddOperator()) return;

    setState(() {
      _expressionTokens.add(op);
      _expression = _expressionTokens.join();
    });
  }

  void _addLeftParen() {
    if (_showResult) return;
    if (!_canAddLeftParen()) return;

    setState(() {
      _expressionTokens.add('(');
      _expression = _expressionTokens.join();
    });
  }

  void _addRightParen() {
    if (_showResult) return;
    if (!_canAddRightParen()) return;

    setState(() {
      _expressionTokens.add(')');
      _expression = _expressionTokens.join();
    });
  }

  void _clearLast() {
    if (_showResult) return;
    if (_expressionTokens.isEmpty) return;

    setState(() {
      final lastToken = _expressionTokens.removeLast();
      if (RegExp(r'\d+').hasMatch(lastToken)) {
        final num = int.parse(lastToken);
        for (int i = 0; i < _numbers.length; i++) {
          if (_numbers[i] == num && _usedIndices[i]) {
            _usedIndices[i] = false;
            break;
          }
        }
      }
      _expression = _expressionTokens.join();
    });
  }

  void _clearAll() {
    if (_showResult) return;
    
    setState(() {
      _expression = '';
      _usedIndices = List<bool>.filled(_numbers.length, false);
      _expressionTokens = [];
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
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(_numbers.length, (index) {
                              final num = _numbers[index];
                              final isUsed = _usedIndices[index];
                              return _buildNumberCard(num, index, isUsed);
                            }),
                          ),
                          Container(
                            height: 50,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: _expression.isEmpty
                                  ? FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '请输入算式，例如: 3×(4+5-1)',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                      ),
                                    )
                                  : FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _expression,
                                        style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 1,
                                      ),
                                    ),
                            ),
                          ),
                          if (_showResult)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: _isCorrect ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _resultMessage,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _isCorrect ? Colors.green : Colors.red,
                                  ),
                                  maxLines: 1,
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
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildNumberButton(_numbers[0].toString(), 0),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildNumberButton(_numbers[1].toString(), 1),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildNumberButton(_numbers[2].toString(), 2),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildNumberButton(_numbers[3].toString(), 3),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildOperatorButton('+'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildOperatorButton('-'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildOperatorButton('×'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildOperatorButton('÷'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildParenButton('('),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildParenButton(')'),
                            ),
                            const SizedBox(width: 8),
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
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                '清空',
                                Colors.grey,
                                _clearAll,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildActionButton(
                                '跳过',
                                Colors.blue,
                                _generateNewNumbers,
                              ),
                            ),
                            const SizedBox(width: 8),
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

  Widget _buildNumberCard(int num, int index, bool isUsed) {
    return GestureDetector(
      onTap: isUsed || _showResult ? null : () => _addNumber(index),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isUsed ? Colors.grey[300] : Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isUsed ? Colors.grey : Colors.red,
            width: 2,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              num.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isUsed ? Colors.grey : Colors.red,
              ),
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberButton(String value, int index) {
    final isUsed = _usedIndices[index];
    final canAdd = _canAddNumber();
    final isDisabled = isUsed || _showResult || !canAdd;

    return ElevatedButton(
      onPressed: isDisabled ? null : () => _addNumber(index),
      style: ElevatedButton.styleFrom(
        backgroundColor: isUsed ? Colors.grey[300] : Colors.white,
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: isUsed ? Colors.grey : Colors.black87,
        disabledForegroundColor: Colors.grey,
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
        ),
      ),
    );
  }

  Widget _buildOperatorButton(String value) {
    final canAdd = _canAddOperator();
    final isDisabled = _showResult || !canAdd;

    return ElevatedButton(
      onPressed: isDisabled ? null : () => _addOperator(value),
      style: ElevatedButton.styleFrom(
        backgroundColor: isDisabled ? Colors.grey[300] : Colors.blue[100],
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: isDisabled ? Colors.grey : Colors.blue,
        disabledForegroundColor: Colors.grey,
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildParenButton(String value) {
    final canAdd = value == '(' ? _canAddLeftParen() : _canAddRightParen();
    final isDisabled = _showResult || !canAdd;

    return ElevatedButton(
      onPressed: isDisabled ? null : () {
        if (value == '(') {
          _addLeftParen();
        } else {
          _addRightParen();
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isDisabled ? Colors.grey[300] : Colors.blue[100],
        disabledBackgroundColor: Colors.grey[300],
        foregroundColor: isDisabled ? Colors.grey : Colors.blue,
        disabledForegroundColor: Colors.grey,
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 32,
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
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
