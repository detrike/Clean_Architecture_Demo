import 'package:flutter/material.dart';
import '../../../../core/services/native_navigation_service.dart';
import '../../../posts/presentation/pages/posts_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 0;
  late NativeNavigationService _navigationService;

  final List<Widget> _pages = [
    const PostsPage(),
    const Center(child: Text('Search Page', style: TextStyle(fontSize: 24))),
    const Center(child: Text('Profile Page', style: TextStyle(fontSize: 24))),
  ];

  @override
  void initState() {
    super.initState();
    _navigationService = NativeNavigationService(
      onTabSelected: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
    );
    // Tell native side to show the bar
    _navigationService.showNavBar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      // No BottomNavigationBar here, it's native!
    );
  }
}
