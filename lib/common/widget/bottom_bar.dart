import 'package:cureo/features/report/screens/reporttab.dart';
import 'package:cureo/features/test/screens/testtab.dart';
import 'package:flutter/material.dart';
import 'package:cureo/features/home/screens/hometab.dart';

class BottomBar extends StatefulWidget {
  static const String routeName = '/actual-home';
  const BottomBar({super.key});

  @override
  State<BottomBar> createState() => BottomBarState();
}

class BottomBarState extends State<BottomBar> with SingleTickerProviderStateMixin {
  int _page = 0;

  final PageController _pageController = PageController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  List<Widget> pages = [
    const HomePage(),
    const FormPage(),
    const AccountPage(),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
    _animationController.forward(); // Start the animation for the initial page
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void updatePage(int page) {
    setState(() {
      _page = page;
    });
    _animationController.reset();
    _animationController.forward(); 
    _pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(), 
          onPageChanged: (page) {
            setState(() {
              _page = page;
            });
            _animationController.reset();
            _animationController.forward(); 
          },
          children: pages,
        ),
      ),
      bottomNavigationBar: Container(
        height: 60, 
        decoration: const BoxDecoration(
          color: Colors.white, 
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 3,
              offset: Offset(0, -2), 
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _page,
          selectedItemColor: const Color.fromARGB(255, 0, 150, 136),
          unselectedItemColor: const Color(0xFF757575),
          backgroundColor: Colors
              .transparent, 
          iconSize: 25,
          onTap: updatePage,
          elevation: 0, 
          showSelectedLabels: true, 
          showUnselectedLabels: false, 
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal, 
          ),
          items: [
            BottomNavigationBarItem(
              icon: Center(
                child: Icon(Icons.home_outlined),
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Center(
                child: Icon(Icons.medical_services_outlined),
              ),
              label: 'Lab',
            ),
            BottomNavigationBarItem(
              icon: Center(
                child: Icon(Icons.assessment_outlined),
              ),
              label: 'Report',
            ),
          ],
        ),
      ),
    );
  }
}

