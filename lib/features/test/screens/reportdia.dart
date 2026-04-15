import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class ReportDia extends StatefulWidget {
  final dynamic userName;
  final dynamic updatedDiaData;

  const ReportDia({
    super.key,
    required this.userName,
    required this.updatedDiaData,
  });

  @override
  State<ReportDia> createState() => _ReportDiaState();
}

class _ReportDiaState extends State<ReportDia>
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
    patientData = Map<String, dynamic>.from(widget.updatedDiaData);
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
              child: pw.Opacity(
                opacity: 0.1, // Set watermark transparency
                child: pw.Center(
                  child: pw.Image(
                    logoImage,
                    width: 300, // Adjust the size of the watermark
                    height: 300,
                    fit: pw.BoxFit.contain,
                  ),
                ),
              ),
            ),
           
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header with Logo and Clinic Name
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
                      // Rows for each patient detail
                      ...[
                        {'label': 'Name', 'value': widget.userName},
                        {'label': 'Age', 'value': '${patientData['age']} years'},
                        {
                          'label': 'Gender',
                          'value': patientData['gender'] == 0 ? 'Male' : 'Female'
                        },
                        {'label': 'Polyuria', 'value': patientData['polyuria'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Polydipsia', 'value': patientData['polydipsia'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Sudden Weight Loss', 'value': patientData['sudden_weight_loss'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Weakness', 'value': patientData['weakness'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Polyphagia', 'value': patientData['polyphagia'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Genital Thrush', 'value': patientData['genital_thrush'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Visual Blurring', 'value': patientData['visual_blurring'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Itching', 'value': patientData['itching'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Irritability', 'value': patientData['irritability'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Delayed Healing', 'value': patientData['delayed_healing'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Partial Paresis', 'value': patientData['partial_paresis'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Muscle Stiffness', 'value': patientData['muscle_stiffness'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Alopecia', 'value': patientData['alopecia'] == 1 ? 'Yes' : 'No'},
                        {'label': 'Obesity', 'value': patientData['obesity'] == 1 ? 'Yes' : 'No'},
                      ].map(
                        (detail) => pw.Row(
                          children: [
                            pw.Text(
                              '${detail['label']}: ',
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                            pw.Text('${detail['value']}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Prediction Section
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                    'Predicted Probability:- ',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: pw.Text(' ${patientData['predictedProbability']}'),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 20),
                  child: pw.Text(
                    'Prediction Result:- ',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: pw.Text(' ${patientData['predictionResult']}'),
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
                    'Diabetes Prediction Report',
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
                  Text(
                      'Polyuria: ${patientData['polyuria'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Polydipsia: ${patientData['polydipsia'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Sudden Weight Loss: ${patientData['sudden_weight_loss'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Weakness: ${patientData['weakness'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Polyphagia: ${patientData['polyphagia'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Genital Thrush: ${patientData['genital_thrush'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Visual Blurring: ${patientData['visual_blurring'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Itching: ${patientData['itching'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Irritability: ${patientData['irritability'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Delayed Healing: ${patientData['delayed_healing'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Partial Paresis: ${patientData['partial_paresis'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Muscle Stiffness: ${patientData['muscle_stiffness'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Alopecia: ${patientData['alopecia'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Obesity: ${patientData['obesity'] == 1 ? 'Yes' : 'No'}',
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
