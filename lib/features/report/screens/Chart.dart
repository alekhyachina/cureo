import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Chart extends StatelessWidget {
  final List<dynamic> cardioDataList;
  final List<dynamic> diaDataList;
  final List<dynamic> lungDataList;

  const Chart({
    super.key,
    required this.cardioDataList,
    required this.diaDataList,
    required this.lungDataList,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Prediction Charts'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            const Text(
              "Heart Attack Prediction",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: PredictionChart(
                dataList: cardioDataList,
                color: Colors.lightBlue,
                dottedLineColor: Colors.lightBlue.withOpacity(0.5),
                extraLineY: 44, // Horizontal line at 44%
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "Diabetes Prediction",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: PredictionChart(
                dataList: diaDataList,
                color: Colors.orange,
                dottedLineColor: Colors.orange.withOpacity(0.5),
                extraLineY: 65, // Horizontal line at 65%
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              "Lung Cancer Prediction",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: PredictionChart(
                dataList: lungDataList,
                color: Colors.lightGreen,
                dottedLineColor: Colors.lightGreen.withOpacity(0.5),
                extraLineY: 51.5, // Horizontal line at 51.5%
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: const Text(
                "Note: The red dotted line indicates the disease occurrence threshold",
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class PredictionChart extends StatelessWidget {
  final List<dynamic> dataList;
  final Color color;
  final Color dottedLineColor;
  final double extraLineY;

  const PredictionChart({
    super.key,
    required this.dataList,
    required this.color,
    required this.dottedLineColor,
    required this.extraLineY,
  });

  List<BarChartGroupData> transformData() {
    final List<BarChartGroupData> groups = [];
    for (var i = 0; i < dataList.length; i++) {
      final entry = dataList[i];
      double probability = 0.0;

      if (entry is Map && entry['predictedProbability'] is String) {
        final rawProbability = entry['predictedProbability'];
        probability = double.tryParse(rawProbability.replaceAll('%', '')) ?? 0.0;
      }

      groups.add(
        BarChartGroupData(
          x: i, // Use index directly to preserve latest-to-oldest order
          barRods: [
            BarChartRodData(
              fromY: 0,
              toY: probability,
              color: color,
              width: 15,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    }

    return groups;
  }

  Widget getTitlesWidget(double value, TitleMeta meta) {
    final index = value.toInt();
    if (index >= 0 && index < dataList.length) {
      final entry = dataList[index]; // Access entries in order (latest-to-oldest)
      String dateLabel = '';

      if (entry is Map && entry['createdAt'] is String) {
        dateLabel = DateFormat('MM/dd').format(
            DateTime.tryParse(entry['createdAt']) ?? DateTime.now());
      }

      return Text(
        dateLabel,
        style: const TextStyle(fontSize: 10),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final barGroups = transformData();

    return barGroups.isEmpty
        ? const Center(child: Text("No Data found", style: TextStyle(color: Colors.black54)))
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: SizedBox(
              width: MediaQuery.of(context).size.width > barGroups.length * 80
                  ? MediaQuery.of(context).size.width
                  : barGroups.length * 80,
              height: 300,
              child: BarChart(
                BarChartData(
                  maxY: 100, 
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipPadding: const EdgeInsets.all(8),
                      tooltipMargin: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${rod.toY.toStringAsFixed(1)}%',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 10, 
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: dottedLineColor,
                      strokeWidth: 0.5,
                      dashArray: [4, 4],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: getTitlesWidget,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10, 
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}%',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      left: BorderSide(color: Colors.black, width: 1),
                      bottom: BorderSide(color: Colors.black, width: 1),
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: extraLineY,
                        color: Colors.red,
                        strokeWidth: 1,
                        dashArray: [8, 4],
                      ),
                    ],
                  ),
                  barGroups: barGroups,
                ),
              ),
            ),
          );
  }
}
