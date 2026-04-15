import 'package:cureo/common/widget/bottom_bar.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});
  static const String routeName = '/loading-screen';

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  final List<String> _messages = [
    "🔍 Analyzing Your Data... Predicting Your Health Risk 🧠",
    "🤖 Our ML-powered system is crunching the numbers to give you an accurate health risk assessment 📊",
    "⏳ Please Wait While We Process Your Health Data... ",
    "🧬 Cureo uses advanced machine learning to evaluate your health and predict potential risks 🚀",
    "📈 Assessing Your Health... Give us a moment ⏱️",
    "🤝 Using machine learning, Cureo predicts the risk of heart attack, diabetes, and lung cancer",
    "🌟 Gathering Your Health Insights... ",
    "🔬 Cureo analyzes your inputs to predict potential health risks like heart attack, lung cancer, and diabetes 🌡️",
    "🌄 Your Health Journey Begins Now...",
    "🛠️ Let us evaluate your data and provide predictions for better health insights 📖",
    "🚦 Evaluating your risk... Just a few more seconds ⏳",
    "📊 Cureo leverages machine learning to calculate your disease risk based on your data 🔗",
    "💡 Smart Prediction in Progress... ",
    "🩺 Cureo uses ML models to predict health risks like heart attack, diabetes, and lung cancer"
  ];
  final List<String> _gifPaths = [
    "assets/animations/health-report (1).gif",
    "assets/animations/free-animated-icon-heartbeat-6449707.gif",
    "assets/animations/free-animated-icon-microscope-6449641.gif",
    "assets/animations/free-animated-icon-stethoscope-6449661.gif",
    "assets/animations/free-animated-icon-checklist-6416398.gif",
  ];

  late String _displayedMessage;
  late String _selectedGif;
  late double _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _displayedMessage = (_messages..shuffle()).first;
    _selectedGif = (_gifPaths..shuffle()).first;
    _progress = 0.0;
    _controller.forward();

    Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_progress < 1.0) {
        setState(() {
          _progress += 0.02;
        });
      } else {
        timer.cancel();
      }
    });

    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const BottomBar()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Colors.white,
          ),
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 200),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Image.asset(
                    _selectedGif,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 75.0),
                  child: Text(
                    _displayedMessage,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 50),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80.0),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
