import 'package:flutter/material.dart';
import 'new_project_screen.dart';
import 'projects_screen.dart';
import '../models/project.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  Project? _selectedProject;
  PageController _pageController = PageController();

  void onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
      _selectedProject = null;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onProjectSelected(Project project) {
    setState(() {
      _currentIndex = 0;
      _selectedProject = project;
    });
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ALU CALCULATOR',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            Text(
              'By Royal Touch Aluminium',
              style: TextStyle(color: Colors.white, fontSize: 8),
            ),
          ],
        ),
        backgroundColor: Colors.teal,
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          NewProjectScreen(project: _selectedProject),
          ProjectsScreen(onProjectSelected: _onProjectSelected),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: onTabTapped,
        currentIndex: _currentIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Nouveau projet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Projets',
          ),
        ],
      ),
    );
  }
}
