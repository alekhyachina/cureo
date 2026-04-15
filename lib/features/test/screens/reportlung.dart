import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class ReportLung extends StatefulWidget {
  final dynamic userName;
  final dynamic updatedLungData;

  const ReportLung({
    super.key,
    required this.userName,
    required this.updatedLungData,
  });

  @override
  State<ReportLung> createState() => _ReportLungState();
}

class _ReportLungState extends State<ReportLung>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Map<String, dynamic> patientData;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
    patientData = Map<String, dynamic>.from(widget.updatedLungData);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();

    final ByteData bytes = await rootBundle.load('assets/images/cureo3.png');
    final logoImage = pw.MemoryImage(bytes.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              pw.Positioned.fill(
                child: pw.Center(
                  child: pw.Opacity(
                    opacity: 0.1, // Adjust opacity for the watermark
                    child: pw.Image(
                      logoImage,
                      width: 300, // Adjust the size of the watermark
                      height: 300,
                      fit: pw.BoxFit.cover,
                    ),
                  ),
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.only(bottom: 20),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Row(
                          children: [
                            pw.SizedBox(width: 10),
                            pw.Text(
                              "Cureo",
                              style: pw.TextStyle(
                                fontSize: 24,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        pw.Text(
                          "Date: ${DateFormat.yMMMd().format(DateTime.parse(patientData['createdAt']))}",
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  pw.Divider(color: PdfColors.grey),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(20),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(vertical: 5),
                          child: pw.Text(
                            "Patient Details",
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.blueGrey,
                            ),
                          ),
                        ),
                        _buildRow('Name', widget.userName),
                        _buildRow('Age', '${patientData['age']} years'),
                        _buildRow('Gender',
                            patientData['gender'] == 0 ? 'Male' : 'Female'),
                        _buildRow('Smoking',
                            patientData['smoking'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Yellow Fingers',
                            patientData['yellow_fingers'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Anxiety',
                            patientData['anxiety'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Peer Pressure',
                            patientData['peer_pressure'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Chronic Disease',
                            patientData['chronic_disease'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Fatique',
                            patientData['fatique'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Allergy',
                            patientData['allergy'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Wheezing',
                            patientData['wheezing'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Alcohol',
                            patientData['alcohol'] == 1 ? 'Yes' : 'No'),
                        _buildRow('Coughing',
                            patientData['coughing'] == 1 ? 'Yes' : 'No'),
                        _buildRow(
                            'Shortness of Breath',
                            patientData['shortness_of_breath'] == 1
                                ? 'Yes'
                                : 'No'),
                        _buildRow(
                            'Swallowing Difficulty',
                            patientData['swallowing_difficulty'] == 1
                                ? 'Yes'
                                : 'No'),
                        _buildRow('Chest Pain',
                            patientData['chest_pain'] == 1 ? 'Yes' : 'No'),
                      ],
                    ),
                  ),

                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: pw.Text(
                      "Prediction Results",
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey,
                      ),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 20),
                    child: pw.Text(
                      'Predicted Probability: ${patientData['predictedProbability'] ?? 'N/A'}',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 20, vertical: 5),
                    child: pw.Text(
                      'Prediction Result: ${patientData['predictionResult'] ?? 'N/A'}',
                      style: pw.TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  ),

                  pw.Spacer(),
                  pw.Divider(color: PdfColors.grey),
                  pw.Text(
                    "Cureo - Where health meets intelligence",
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey,
                    ),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Text(
            '$label: ',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isWideScreen = screenWidth > 600;
    final double padding = isWideScreen ? 24.0 : 16.0;
    final double contentFontSize = isWideScreen ? 18 : 16;

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lung-Cancer Prediction Report',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal),
                  ),
                  const Divider(),
                  Text('Patient Name: ${widget.userName}',
                      style: TextStyle(fontSize: 18)),
                  Text('Age: ${patientData['age']} years',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Gender: ${patientData['gender'] == 0 ? 'Male' : 'Female'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Smoking: ${patientData['smoking'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Yellow Fingers: ${patientData['yellow_fingers'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Anxiety: ${patientData['anxiety'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Peer Pressure: ${patientData['peer_pressure'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Chronic Disease: ${patientData['chronic_disease'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Fatique: ${patientData['fatique'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Allergy: ${patientData['allergy'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Wheezing: ${patientData['wheezing'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Alcohol: ${patientData['alcohol'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Coughing: ${patientData['coughing'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Shortness of Breath: ${patientData['shortness_of_breath'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Swallowing Difficulty: ${patientData['swallowing_difficulty'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Chest Pain: ${patientData['chest_pain'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  const Divider(),
                  if (patientData['predictedProbability'] == null &&
                      patientData['predictionResult'] == null)
                    Text(
                      'Generate your report to view this',
                      style: TextStyle(
                        fontSize: contentFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    )
                  else ...[
                    Text(
                      'Predicted Probability: ${patientData['predictedProbability'] ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: contentFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Prediction Result: ${patientData['predictionResult'] ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: contentFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: ElevatedButton(
                      onPressed: () async {
                        final pdfData = await _generatePdf();
                        await Printing.layoutPdf(onLayout: (format) => pdfData);
                      },
                      child: const Text(
                        'Generate PDF',
                        style:
                            TextStyle(color: Color.fromARGB(255, 0, 150, 136)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Done',
                        style: TextStyle(color: Colors.teal),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
