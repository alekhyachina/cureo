import 'package:flutter/material.dart';

class AppInstructionsDialog extends StatelessWidget {
  const AppInstructionsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 500,
        child: const InstructionPages(),
      ),
    );
  }
}

class InstructionPages extends StatefulWidget {
  const InstructionPages({super.key});

  @override
  _InstructionPagesState createState() => _InstructionPagesState();
}

class _InstructionPagesState extends State<InstructionPages> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Widget> _pages = [
    const _InstructionPage(
      image: "assets/images/home.gif",
      title: "Welcome to Cureo!",
      description:
          "Explore features to manage and monitor your health effectively.",
    ),
    const _InstructionPage(
      image: "assets/images/report.gif",
      title: "Track Your Health",
      description: "Get disease prediction and personalized reports.",
    ),
    const _InstructionPage(
      image: "assets/images/lab.gif",
      title: "Health Predictions",
      description:
          "Machine Learning models predict and prevent potential risks.",
    ),
    const _InstructionPage(
      image: "assets/images/checklist.gif",
      title: "Stay Connected",
      description:
          "Share your reports and updates with your healthcare provider.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            physics: const NeverScrollableScrollPhysics(),
            children: _pages,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Previous button
              TextButton(
                onPressed: _currentPage > 0
                    ? () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    : null,
                child: const Text("Back"),
              ),
              // Page indicator
              Row(
                children: List.generate(
                  _pages.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 15 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? Colors.teal : Colors.grey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              // Next or Done button
              TextButton(
                onPressed: _currentPage < _pages.length - 1
                    ? () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    : () {
                        Navigator.pop(context); // Close the dialog on Done
                      },
                child: Text(
                  _currentPage < _pages.length - 1 ? "Next" : "Done",
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InstructionPage extends StatelessWidget {
  final String image;
  final String title;
  final String description;

  const _InstructionPage({
    required this.image,
    required this.title,
    required this.description,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Image.asset(
              image,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
