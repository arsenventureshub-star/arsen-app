import 'package:flutter/material.dart';
import 'package:fantansia/screens/matches_screen.dart';
import 'package:fantansia/screens/profile_screen.dart';
import 'package:fantansia/screens/chat_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _logoAnimationController;
  late Animation<double> _logoRotation;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const MatchesScreen(),
      const ChatListScreen(),
      const ProfileScreen(),
    ];

    _logoAnimationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _logoRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimationController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            AnimatedBuilder(
              animation: _logoRotation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _logoRotation.value * 2 * 3.14159,
                  child: Image.asset(
                    'assets/logo/Fantansia.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            const Text('Fantansia'),
          ],
        ),
        elevation: 0,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Matches',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
