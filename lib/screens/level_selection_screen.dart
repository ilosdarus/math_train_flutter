import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'game_play_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('关卡选择'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  '选择难度开始挑战',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.easy10,
                      title: '10以内加减法',
                      subtitle: '适合初学者',
                      icon: Icons.child_care,
                      color: Colors.green,
                      isUnlocked: true,
                      isCompleted: gameProvider.currentLevel > 1,
                    ),
                    const SizedBox(height: 16),
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.easy100,
                      title: '百位数加减法',
                      subtitle: '挑战两位数运算',
                      icon: Icons.school,
                      color: Colors.blue,
                      isUnlocked: gameProvider.currentLevel >= 1,
                      isCompleted: gameProvider.currentLevel > 2,
                    ),
                    const SizedBox(height: 16),
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.easy1000,
                      title: '千位数加减法',
                      subtitle: '进阶运算挑战',
                      icon: Icons.business,
                      color: Colors.orange,
                      isUnlocked: gameProvider.currentLevel >= 2,
                      isCompleted: gameProvider.currentLevel > 3,
                    ),
                    const SizedBox(height: 16),
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.multiplication,
                      title: '表内乘法',
                      subtitle: '九九乘法表',
                      icon: Icons.clear,
                      color: Colors.purple,
                      isUnlocked: gameProvider.currentLevel >= 3,
                      isCompleted: gameProvider.currentLevel > 4,
                    ),
                    const SizedBox(height: 16),
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.division,
                      title: '表内除法',
                      subtitle: '除法入门',
                      icon: Icons.horizontal_split,
                      color: Colors.teal,
                      isUnlocked: gameProvider.currentLevel >= 4,
                      isCompleted: gameProvider.currentLevel > 5,
                    ),
                    const SizedBox(height: 16),
                    _buildLevelCard(
                      context,
                      difficulty: Difficulty.mixed,
                      title: '混合运算',
                      subtitle: '综合能力测试',
                      icon: Icons.all_inclusive,
                      color: Colors.red,
                      isUnlocked: gameProvider.currentLevel >= 5,
                      isCompleted: gameProvider.currentLevel > 6,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard(
    BuildContext context, {
    required Difficulty difficulty,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isUnlocked,
    required bool isCompleted,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: isUnlocked
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GamePlayScreen(difficulty: difficulty),
                  ),
                );
              }
            : null,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: isUnlocked ? Colors.white : Colors.grey[300],
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isUnlocked ? color.withOpacity(0.1) : Colors.grey[400],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isUnlocked ? icon : Icons.lock,
                  size: 36,
                  color: isUnlocked ? color : Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? Colors.black87 : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: isUnlocked ? Colors.grey[600] : Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
              if (isCompleted)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 32,
                ),
              if (!isCompleted && isUnlocked)
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
