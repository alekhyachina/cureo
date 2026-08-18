import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class ReportCardio extends StatefulWidget {
  final dynamic userName;
  final dynamic updatedCardioData;

  const ReportCardio({
    super.key,
    required this.userName,
    required this.updatedCardioData,
  });

  @override
  State<ReportCardio> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportCardio>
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
    patientData = Map<String, dynamic>.from(widget.updatedCardioData);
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
                  opacity: 0.1, 
                  child: pw.Image(
                    logoImage,
                    width: 300, 
                    height: 300,
                    fit: pw.BoxFit.contain,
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
                      pw.Row(
                        children: [
                          pw.Text(
                            'Name: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${widget.userName}'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Age: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${patientData['age']} years'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Height: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${patientData['height']} cm'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Weight: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${patientData['weight']} kg'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Gender: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                              '${patientData['gender'] == 1 ? 'Male' : 'Female'}'),
                        ],
                      ),

                      // Medical Data Section
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 5),
                        child: pw.Text(
                          "Medical Data",
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blueGrey,
                          ),
                        ),
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Blood Pressure: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                              '${patientData['ap_hi']}/${patientData['ap_lo']} mmHg'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Cholesterol Level: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                              '${patientData['cholesterol'] == 1 ? 'Normal' : patientData['cholesterol'] == 2 ? 'High' : 'Above High'}'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Glucose Level: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                              '${patientData['gluc'] == 1 ? 'Normal' : patientData['gluc'] == 2 ? 'High' : 'Above High'}'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Smoking Status: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${patientData['smoke'] == 1 ? 'Yes' : 'No'}'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Alcohol Consumption: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text('${patientData['alco'] == 1 ? 'Yes' : 'No'}'),
                        ],
                      ),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Physical Activity: ',
                            style: pw.TextStyle(
                              fontSize: 14,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Text(
                              '${patientData['activ'] == 1 ? 'Active' : 'Inactive'}'),
                        ],
                      ),
                    ],
                  ),
                ),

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
                  child: pw.Text(
                    ' ${patientData['predictedProbability']}',
                  ),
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
                  child: pw.Text(
                    ' ${patientData['predictionResult']}',
                  ),
                ),

                // Footer Section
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
                    'Heart-Attack Prediction Report',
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
                  Text('Height: ${patientData['height']} cm',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text('Weight: ${patientData['weight']} kg',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Gender: ${patientData['gender'] == 1 ? ' Male' : ' Female'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Blood Pressure: ${patientData['ap_hi']}/${patientData['ap_lo']} mmHg',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Cholesterol Level: ${patientData['cholesterol'] == 1 ? 'Normal' : patientData['cholesterol'] == 2 ? 'High' : 'Above High'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Glucose Level: ${patientData['gluc'] == 1 ? 'Normal' : patientData['gluc'] == 2 ? 'High' : 'Above High'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Smoking Status: ${patientData['smoke'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Alcohol Consumption Status: ${patientData['alco'] == 1 ? 'Yes' : 'No'}',
                      style: TextStyle(fontSize: contentFontSize)),
                  Text(
                      'Physical Activity Status: ${patientData['activ'] == 1 ? 'Active' : 'Inactive'}',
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
