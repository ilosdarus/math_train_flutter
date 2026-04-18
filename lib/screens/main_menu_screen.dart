import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'level_selection_screen.dart';
import 'daily_tasks_screen.dart';
import 'weekly_tasks_screen.dart';
import 'multiplayer_screen.dart';
import 'game24_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              const Expanded(
                flex: 2,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '口算大师',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 10.0,
                              color: Colors.black45,
                              offset: Offset(2.0, 2.0),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        '每天进步一点点，数学变得更简单',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: GridView.count(
                    padding: const EdgeInsets.all(20),
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    children: [
                      _buildMenuButton(
                        context,
                        icon: Icons.gamepad,
                        title: '关卡闯关',
                        subtitle: '多种难度等你挑战',
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LevelSelectionScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.today,
                        title: '每日任务',
                        subtitle: '完成任务获得奖励',
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const DailyTasksScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.calendar_view_week,
                        title: '每周任务',
                        subtitle: '周目标达成挑战',
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const WeeklyTasksScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.people,
                        title: '双人对战',
                        subtitle: '和朋友一起PK',
                        color: Colors.purple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MultiplayerScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.extension,
                        title: '算24点',
                        subtitle: '经典数学游戏',
                        color: Colors.red,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Game24Screen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuButton(
                        context,
                        icon: Icons.person,
                        title: '我的信息',
                        subtitle: '查看个人数据',
                        color: Colors.teal,
                        onTap: () {
                          _showUserInfo(context);
                        },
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

  Widget _buildMenuButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUserInfo(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('我的信息'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('总答题数: ${gameProvider.totalQuestions}'),
            Text('正确率: ${gameProvider.accuracyRate.toStringAsFixed(1)}%'),
            Text('当前关卡: ${gameProvider.currentLevel}'),
            Text('金币: ${gameProvider.coins}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }
}
