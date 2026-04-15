import 'package:flutter/material.dart';

class BottomOverlayDialog extends StatelessWidget {
  const BottomOverlayDialog({super.key});
  static const String routeName = '/bottomtab';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true, // Allows for a larger dialog
              backgroundColor: Colors.transparent, // Makes background transparent
              builder: (context) => const CustomBottomDialog(),
            );
          },
          child: const Text("Show Overlay Dialog"),
        ),
      ),
    );
  }
}

class CustomBottomDialog extends StatelessWidget {
  const CustomBottomDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.5, // Covers half of the screen
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(25.0), // Curved top edges
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 15),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Overlay Dialog Title",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "This is the content of the dialog. Add your information, inputs, or actions here.",
                      style: TextStyle(fontSize: 16),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text("Close Dialog"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}