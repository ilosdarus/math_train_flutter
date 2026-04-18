import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Difficulty {
  easy10,
  easy100,
  easy1000,
  multiplication,
  division,
  mixed,
}

enum Operation {
  add,
  subtract,
  multiply,
  divide,
}

class Question {
  final int num1;
  final int num2;
  final Operation operation;
  final int answer;
  final List<int> options;

  Question({
    required this.num1,
    required this.num2,
    required this.operation,
    required this.answer,
    required this.options,
  });
}

class DailyTask {
  final String id;
  final String title;
  final String description;
  final int target;
  int current;
  bool isCompleted;
  final int reward;

  DailyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    this.current = 0,
    this.isCompleted = false,
    this.reward = 10,
  });
}

class WeeklyTask {
  final String id;
  final String title;
  final String description;
  final int target;
  int current;
  bool isCompleted;
  final int reward;

  WeeklyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    this.current = 0,
    this.isCompleted = false,
    this.reward = 50,
  });
}

class GameProvider extends ChangeNotifier {
  int _totalQuestions = 0;
  int _correctAnswers = 0;
  int _currentLevel = 1;
  int _coins = 0;
  final Random _random = Random();
  
  List<DailyTask> _dailyTasks = [];
  List<WeeklyTask> _weeklyTasks = [];
  String? _lastDailyUpdateDate;
  String? _lastWeeklyUpdateDate;

  int get totalQuestions => _totalQuestions;
  int get correctAnswers => _correctAnswers;
  double get accuracyRate => _totalQuestions == 0 ? 0 : (_correctAnswers / _totalQuestions) * 100;
  int get currentLevel => _currentLevel;
  int get coins => _coins;
  List<DailyTask> get dailyTasks => _dailyTasks;
  List<WeeklyTask> get weeklyTasks => _weeklyTasks;

  GameProvider() {
    _initData();
  }

  Future<void> _initData() async {
    await _loadData();
    _checkAndUpdateTasks();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _totalQuestions = prefs.getInt('totalQuestions') ?? 0;
    _correctAnswers = prefs.getInt('correctAnswers') ?? 0;
    _currentLevel = prefs.getInt('currentLevel') ?? 1;
    _coins = prefs.getInt('coins') ?? 0;
    _lastDailyUpdateDate = prefs.getString('lastDailyUpdateDate');
    _lastWeeklyUpdateDate = prefs.getString('lastWeeklyUpdateDate');
    
    _loadTasks(prefs);
    notifyListeners();
  }

  void _loadTasks(SharedPreferences prefs) {
    _dailyTasks = [
      DailyTask(
        id: 'daily1',
        title: '完成10道题',
        description: '今天完成10道数学题',
        target: 10,
        current: prefs.getInt('daily1_current') ?? 0,
        isCompleted: prefs.getBool('daily1_completed') ?? false,
      ),
      DailyTask(
        id: 'daily2',
        title: '连续答对5题',
        description: '连续答对5道数学题',
        target: 5,
        current: prefs.getInt('daily2_current') ?? 0,
        isCompleted: prefs.getBool('daily2_completed') ?? false,
      ),
      DailyTask(
        id: 'daily3',
        title: '完成一个关卡',
        description: '完成任意一个关卡',
        target: 1,
        current: prefs.getInt('daily3_current') ?? 0,
        isCompleted: prefs.getBool('daily3_completed') ?? false,
      ),
    ];

    _weeklyTasks = [
      WeeklyTask(
        id: 'weekly1',
        title: '完成50道题',
        description: '本周完成50道数学题',
        target: 50,
        current: prefs.getInt('weekly1_current') ?? 0,
        isCompleted: prefs.getBool('weekly1_completed') ?? false,
      ),
      WeeklyTask(
        id: 'weekly2',
        title: '完成3个关卡',
        description: '本周完成3个关卡',
        target: 3,
        current: prefs.getInt('weekly2_current') ?? 0,
        isCompleted: prefs.getBool('weekly2_completed') ?? false,
      ),
      WeeklyTask(
        id: 'weekly3',
        title: '获得500金币',
        description: '本周获得500金币奖励',
        target: 500,
        current: prefs.getInt('weekly3_current') ?? 0,
        isCompleted: prefs.getBool('weekly3_completed') ?? false,
      ),
    ];
  }

  void _checkAndUpdateTasks() {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final weekStart = _getWeekStartDate(now);

    if (_lastDailyUpdateDate != today) {
      _resetDailyTasks();
      _lastDailyUpdateDate = today;
    }

    if (_lastWeeklyUpdateDate != weekStart) {
      _resetWeeklyTasks();
      _lastWeeklyUpdateDate = weekStart;
    }
  }

  String _getWeekStartDate(DateTime date) {
    final diff = date.weekday - DateTime.monday;
    final weekStart = date.subtract(Duration(days: diff));
    return '${weekStart.year}-${weekStart.month}-${weekStart.day}';
  }

  void _resetDailyTasks() {
    for (var task in _dailyTasks) {
      task.current = 0;
      task.isCompleted = false;
    }
  }

  void _resetWeeklyTasks() {
    for (var task in _weeklyTasks) {
      task.current = 0;
      task.isCompleted = false;
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('totalQuestions', _totalQuestions);
    await prefs.setInt('correctAnswers', _correctAnswers);
    await prefs.setInt('currentLevel', _currentLevel);
    await prefs.setInt('coins', _coins);
    await prefs.setString('lastDailyUpdateDate', _lastDailyUpdateDate ?? '');
    await prefs.setString('lastWeeklyUpdateDate', _lastWeeklyUpdateDate ?? '');
    
    for (var task in _dailyTasks) {
      await prefs.setInt('${task.id}_current', task.current);
      await prefs.setBool('${task.id}_completed', task.isCompleted);
    }
    
    for (var task in _weeklyTasks) {
      await prefs.setInt('${task.id}_current', task.current);
      await prefs.setBool('${task.id}_completed', task.isCompleted);
    }
  }

  Question generateQuestion(Difficulty difficulty) {
    int num1, num2;
    Operation operation;
    int answer;

    switch (difficulty) {
      case Difficulty.easy10:
        operation = _random.nextBool() ? Operation.add : Operation.subtract;
        if (operation == Operation.add) {
          num1 = _random.nextInt(10) + 1;
          num2 = _random.nextInt(10 - num1) + 1;
          answer = num1 + num2;
        } else {
          num1 = _random.nextInt(10) + 1;
          num2 = _random.nextInt(num1) + 1;
          answer = num1 - num2;
        }
        break;
      case Difficulty.easy100:
        operation = _random.nextBool() ? Operation.add : Operation.subtract;
        if (operation == Operation.add) {
          num1 = _random.nextInt(50) + 1;
          num2 = _random.nextInt(100 - num1) + 1;
          answer = num1 + num2;
        } else {
          num1 = _random.nextInt(99) + 1;
          num2 = _random.nextInt(num1) + 1;
          answer = num1 - num2;
        }
        break;
      case Difficulty.easy1000:
        operation = _random.nextBool() ? Operation.add : Operation.subtract;
        if (operation == Operation.add) {
          num1 = _random.nextInt(500) + 1;
          num2 = _random.nextInt(1000 - num1) + 1;
          answer = num1 + num2;
        } else {
          num1 = _random.nextInt(999) + 1;
          num2 = _random.nextInt(num1) + 1;
          answer = num1 - num2;
        }
        break;
      case Difficulty.multiplication:
        operation = Operation.multiply;
        num1 = _random.nextInt(9) + 1;
        num2 = _random.nextInt(9) + 1;
        answer = num1 * num2;
        break;
      case Difficulty.division:
        operation = Operation.divide;
        num2 = _random.nextInt(9) + 1;
        answer = _random.nextInt(10) + 1;
        num1 = num2 * answer;
        break;
      case Difficulty.mixed:
        final ops = [Operation.add, Operation.subtract, Operation.multiply, Operation.divide];
        operation = ops[_random.nextInt(ops.length)];
        if (operation == Operation.add) {
          num1 = _random.nextInt(50) + 1;
          num2 = _random.nextInt(50) + 1;
          answer = num1 + num2;
        } else if (operation == Operation.subtract) {
          num1 = _random.nextInt(99) + 1;
          num2 = _random.nextInt(num1) + 1;
          answer = num1 - num2;
        } else if (operation == Operation.multiply) {
          num1 = _random.nextInt(12) + 1;
          num2 = _random.nextInt(12) + 1;
          answer = num1 * num2;
        } else {
          num2 = _random.nextInt(12) + 1;
          answer = _random.nextInt(12) + 1;
          num1 = num2 * answer;
        }
        break;
    }

    List<int> options = [answer];
    while (options.length < 4) {
      int wrongAnswer = answer + _random.nextInt(20) - 10;
      if (wrongAnswer >= 0 && wrongAnswer != answer && !options.contains(wrongAnswer)) {
        options.add(wrongAnswer);
      }
    }
    options.shuffle();

    return Question(
      num1: num1,
      num2: num2,
      operation: operation,
      answer: answer,
      options: options,
    );
  }

  void recordAnswer(bool isCorrect) {
    _totalQuestions++;
    if (isCorrect) {
      _correctAnswers++;
      _coins += 10;
    }
    
    _updateTaskProgress();
    _saveData();
    notifyListeners();
  }

  void _updateTaskProgress() {
    for (var task in _dailyTasks) {
      if (task.id == 'daily1' && !task.isCompleted) {
        task.current++;
        if (task.current >= task.target) {
          task.isCompleted = true;
          _coins += task.reward;
        }
      }
    }
    
    for (var task in _weeklyTasks) {
      if (task.id == 'weekly1' && !task.isCompleted) {
        task.current++;
        if (task.current >= task.target) {
          task.isCompleted = true;
          _coins += task.reward;
        }
      }
    }
  }

  void updateLevel(int level) {
    if (level > _currentLevel) {
      _currentLevel = level;
      
      for (var task in _dailyTasks) {
        if (task.id == 'daily3' && !task.isCompleted) {
          task.current++;
          if (task.current >= task.target) {
            task.isCompleted = true;
            _coins += task.reward;
          }
        }
      }
      
      for (var task in _weeklyTasks) {
        if (task.id == 'weekly2' && !task.isCompleted) {
          task.current++;
          if (task.current >= task.target) {
            task.isCompleted = true;
            _coins += task.reward;
          }
        }
      }
      
      _saveData();
      notifyListeners();
    }
  }

  String getOperationSymbol(Operation operation) {
    switch (operation) {
      case Operation.add:
        return '+';
      case Operation.subtract:
        return '-';
      case Operation.multiply:
        return '×';
      case Operation.divide:
        return '÷';
    }
  }

  String getDifficultyName(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy10:
        return '10以内加减法';
      case Difficulty.easy100:
        return '百位数加减法';
      case Difficulty.easy1000:
        return '千位数加减法';
      case Difficulty.multiplication:
        return '表内乘法';
      case Difficulty.division:
        return '表内除法';
      case Difficulty.mixed:
        return '混合运算';
    }
  }

  List<int> generate24Numbers() {
    final combinations = [
      [1, 2, 3, 4], [1, 1, 8, 8], [1, 2, 7, 7], [1, 3, 4, 6],
      [1, 4, 5, 6], [1, 5, 5, 5], [1, 6, 6, 8], [1, 6, 8, 8],
      [1, 7, 10, 10], [1, 8, 9, 10], [2, 2, 3, 3], [2, 2, 4, 10],
      [2, 2, 5, 10], [2, 2, 7, 7], [2, 3, 3, 10], [2, 3, 5, 12],
      [2, 3, 6, 6], [2, 3, 7, 9], [2, 3, 8, 13], [2, 3, 9, 12],
      [2, 4, 5, 9], [2, 4, 6, 6], [2, 4, 7, 12], [2, 4, 8, 9],
      [2, 4, 8, 10], [2, 4, 10, 10], [2, 5, 5, 10], [2, 5, 6, 10],
      [2, 5, 8, 9], [2, 5, 9, 10], [2, 6, 7, 10], [2, 6, 8, 8],
      [2, 6, 9, 9], [2, 7, 8, 8], [2, 7, 9, 10], [2, 8, 9, 12],
      [3, 3, 5, 5], [3, 3, 7, 7], [3, 3, 8, 8], [3, 3, 9, 11],
      [3, 4, 5, 6], [3, 4, 6, 10], [3, 4, 7, 8], [3, 4, 8, 10],
      [3, 4, 9, 10], [3, 5, 5, 9], [3, 5, 6, 8], [3, 5, 7, 8],
      [3, 5, 8, 9], [3, 5, 9, 10], [3, 6, 6, 8], [3, 6, 6, 9],
      [3, 6, 6, 11], [3, 6, 7, 10], [3, 6, 8, 8], [3, 6, 8, 9],
      [3, 6, 9, 10], [3, 7, 9, 10], [3, 7, 10, 12], [3, 8, 8, 10],
      [3, 8, 9, 10], [3, 8, 9, 11], [3, 8, 9, 12], [3, 8, 10, 10],
      [3, 9, 9, 11], [4, 4, 7, 7], [4, 4, 8, 10], [4, 4, 10, 10],
      [4, 5, 5, 8], [4, 5, 6, 6], [4, 5, 6, 7], [4, 5, 6, 8],
      [4, 5, 6, 9], [4, 5, 7, 10], [4, 5, 8, 10], [4, 5, 8, 11],
      [4, 5, 9, 10], [4, 6, 6, 10], [4, 6, 7, 8], [4, 6, 7, 9],
      [4, 6, 8, 10], [4, 6, 8, 12], [4, 6, 9, 10], [4, 6, 9, 12],
      [4, 6, 10, 12], [4, 7, 7, 8], [4, 7, 7, 9], [4, 7, 8, 9],
      [4, 7, 8, 10], [4, 7, 9, 10], [4, 7, 9, 12], [4, 7, 10, 12],
      [4, 8, 8, 9], [4, 8, 8, 10], [4, 8, 9, 10], [4, 8, 9, 12],
      [4, 8, 10, 12], [4, 9, 10, 12], [4, 9, 11, 12], [4, 10, 10, 12],
      [5, 5, 5, 5], [5, 5, 5, 6], [5, 5, 6, 6], [5, 5, 7, 11],
      [5, 5, 8, 8], [5, 5, 9, 10], [5, 5, 10, 10], [5, 6, 6, 8],
      [5, 6, 6, 9], [5, 6, 7, 7], [5, 6, 7, 8], [5, 6, 7, 10],
      [5, 6, 8, 8], [5, 6, 8, 10], [5, 6, 8, 12], [5, 6, 9, 12],
      [5, 6, 10, 12], [5, 7, 8, 12], [5, 7, 9, 12], [5, 7, 10, 12],
      [5, 8, 8, 10], [5, 8, 8, 12], [5, 8, 9, 10], [5, 8, 9, 12],
      [5, 8, 10, 12], [5, 9, 10, 12], [5, 9, 11, 12], [5, 10, 10, 12],
      [6, 6, 6, 6], [6, 6, 6, 8], [6, 6, 6, 9], [6, 6, 6, 10],
      [6, 6, 7, 7], [6, 6, 7, 8], [6, 6, 7, 10], [6, 6, 8, 8],
      [6, 6, 8, 10], [6, 6, 8, 12], [6, 6, 9, 12], [6, 6, 10, 12],
      [6, 7, 8, 9], [6, 7, 8, 10], [6, 7, 8, 12], [6, 7, 9, 12],
      [6, 7, 10, 12], [6, 8, 8, 9], [6, 8, 8, 10], [6, 8, 8, 12],
      [6, 8, 9, 10], [6, 8, 9, 12], [6, 8, 10, 12], [6, 9, 9, 12],
      [6, 9, 10, 12], [6, 10, 10, 12], [7, 7, 8, 10], [7, 7, 9, 12],
      [7, 7, 10, 12], [7, 8, 8, 10], [7, 8, 8, 12], [7, 8, 9, 10],
      [7, 8, 9, 12], [7, 8, 10, 12], [7, 9, 9, 12], [7, 9, 10, 12],
      [7, 10, 10, 12], [8, 8, 8, 10], [8, 8, 8, 12], [8, 8, 9, 10],
      [8, 8, 9, 12], [8, 8, 10, 12], [8, 9, 9, 12], [8, 9, 10, 12],
      [8, 10, 10, 12], [9, 9, 10, 12], [9, 10, 10, 12],
    ];
    
    final index = _random.nextInt(combinations.length);
    final numbers = List<int>.from(combinations[index]);
    numbers.shuffle();
    return numbers;
  }

  bool evaluate24Expression(String expression, List<int> numbers) {
    try {
      final usedNumbers = <int>[];
      final numPattern = RegExp(r'\d+');
      final matches = numPattern.allMatches(expression);
      
      for (var match in matches) {
        final num = int.tryParse(match.group(0) ?? '');
        if (num == null) return false;
        usedNumbers.add(num);
      }
      
      if (usedNumbers.length != numbers.length) return false;
      
      final tempNumbers = List<int>.from(numbers);
      for (var num in usedNumbers) {
        if (!tempNumbers.remove(num)) return false;
      }
      
      return _calculate24(expression) == 24;
    } catch (e) {
      return false;
    }
  }

  double _calculate24(String expression) {
    try {
      final sanitized = expression.replaceAll('×', '*').replaceAll('÷', '/');
      final result = _evaluateExpression(sanitized);
      return result;
    } catch (e) {
      return 0;
    }
  }

  double _evaluateExpression(String expr) {
    try {
      final values = <double>[];
      final operators = <String>[];
      int i = 0;
      
      while (i < expr.length) {
        final char = expr[i];
        
        if (char == ' ') {
          i++;
          continue;
        }
        
        if (char == '(') {
          operators.add(char);
          i++;
        } else if (RegExp(r'\d').hasMatch(char)) {
          String numStr = '';
          while (i < expr.length && RegExp(r'\d').hasMatch(expr[i])) {
            numStr += expr[i];
            i++;
          }
          values.add(double.parse(numStr));
        } else if (char == ')') {
          while (operators.isNotEmpty && operators.last != '(') {
            _applyOperator(values, operators);
          }
          if (operators.isNotEmpty) {
            operators.removeLast();
          }
          i++;
        } else if (['+', '-', '*', '/'].contains(char)) {
          while (operators.isNotEmpty && 
                 operators.last != '(' && 
                 _hasHigherPrecedence(operators.last, char)) {
            _applyOperator(values, operators);
          }
          operators.add(char);
          i++;
        } else {
          i++;
        }
      }
      
      while (operators.isNotEmpty) {
        _applyOperator(values, operators);
      }
      
      return values.isNotEmpty ? values.last : 0;
    } catch (e) {
      return 0;
    }
  }

  bool _hasHigherPrecedence(String op1, String op2) {
    if ((op1 == '*' || op1 == '/') && (op2 == '+' || op2 == '-')) {
      return true;
    }
    if ((op1 == '*' || op1 == '/') && (op2 == '*' || op2 == '/')) {
      return true;
    }
    if ((op1 == '+' || op1 == '-') && (op2 == '+' || op2 == '-')) {
      return true;
    }
    return false;
  }

  void _applyOperator(List<double> values, List<String> operators) {
    if (values.length < 2 || operators.isEmpty) return;
    
    final b = values.removeLast();
    final a = values.removeLast();
    final op = operators.removeLast();
    
    switch (op) {
      case '+':
        values.add(a + b);
        break;
      case '-':
        values.add(a - b);
        break;
      case '*':
        values.add(a * b);
        break;
      case '/':
        if (b == 0) {
          values.add(0);
        } else {
          values.add(a / b);
        }
        break;
    }
  }
}
