import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'home/home_screen.dart';
import 'directory/alumni_directory_screen.dart';
import 'jobs/jobs_screen.dart';
import 'events/events_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _selectedIndex;

  final List<Widget> _screens = const [
    HomeScreen(),
    AlumniDirectoryScreen(),
    JobsScreen(),
    EventsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: List<Widget>.generate(
          _screens.length,
          (i) => TickerMode(
            enabled: i == _selectedIndex,
            child: RepaintBoundary(child: _screens[i]),
          ),
          growable: false,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: AppColors.glassBorder, width: 1.0),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.skyAccent.withValues(alpha: 0.10),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          bottom: true,
          child: NavigationBar(
            height: 66,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            backgroundColor: Colors.white,
            elevation: 0,
            indicatorColor: AppColors.primaryNavy.withValues(alpha: 0.08),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, size: 23),
                selectedIcon: Icon(Icons.home, color: AppColors.royalNavyDark, size: 23),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined, size: 23),
                selectedIcon: Icon(Icons.groups, color: AppColors.royalNavyDark, size: 23),
                label: 'Directory',
              ),
              NavigationDestination(
                icon: Icon(Icons.work_outline, size: 23),
                selectedIcon: Icon(Icons.work, color: AppColors.royalNavyDark, size: 23),
                label: 'Jobs Hub',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_outlined, size: 23),
                selectedIcon: Icon(Icons.event, color: AppColors.royalNavyDark, size: 23),
                label: 'Abhyuday',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, size: 23),
                selectedIcon: Icon(Icons.person, color: AppColors.royalNavyDark, size: 23),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
