import 'package:flutter/material.dart';

class LungPredictionCard extends StatelessWidget {
  final String userName;
  final Map<String, dynamic> updatedLungData;

  const LungPredictionCard({
    super.key,
    required this.userName,
    required this.updatedLungData,
  });

  @override
  Widget build(BuildContext context) {
    final String predictionResult =
        updatedLungData['predictionResult'] ?? 'N/A';
    final String predictedProbability =
        updatedLungData['predictedProbability'] ?? '0.0%';

    // Determine the gradient colors based on predictionResult
    List<Color> getGradientColors(String result) {
      switch (result.toLowerCase()) {
        case 'no lung cancer risk':
          return [Colors.green.shade400, Colors.green.shade800];
        case 'medium risk':
          return [Colors.orange.shade400, Colors.orange.shade600];
        case 'lung cancer risk':
          return [Colors.red.shade400, Colors.red.shade600];
        default:
          return [Colors.grey.shade400, Colors.grey.shade600];
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(
          horizontal: 4.0, vertical: 4.0), // Reduced margin
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: getGradientColors(predictionResult),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 12.0, vertical: 10.0), // Adjusted padding
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Centered Text Content
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Compact card size
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      predictedProbability, // Highlighting percentage
                      style: TextStyle(
                        fontSize: 36, // Large font size for emphasis
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            offset: Offset(1, 1),
                            blurRadius: 3,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      predictionResult,
                      style: TextStyle(
                        fontSize: 20, // Medium font size for result text
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            offset: Offset(1, 1),
                            blurRadius: 2,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Image on the Right-hand Side
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(8), // Optional border radius
                child: Image.asset(
                  'assets/icons/lungs_colored_outlined.png', // Path to your asset
                  width: 50, // Adjust the size of the image
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
