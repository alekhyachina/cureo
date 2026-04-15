import 'dart:convert';
import 'package:cureo/constants/global_variables.dart';
import 'package:cureo/features/report/screens/CardioList.dart';
import 'package:cureo/features/report/screens/DiaList.dart';
import 'package:cureo/features/report/screens/LungList.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import 'package:cureo/features/test/services/test_service.dart';
import 'package:cureo/providers/user_provider.dart';
import 'package:cureo/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final TestService testService = TestService();
  Map<String, dynamic>? cardioReport;
  Map<String, dynamic>? diaReport;
  Map<String, dynamic>? lungReport;
  bool isLoading = true;
  double cardioProbability = 0.0;
  double diaProbability = 0.0;
  double lungProbability = 0.0;
  bool _showHint = false;

  @override
  void initState() {
    super.initState();
    _fetchCardioReport();
    _fetchDiaReport();
    _fetchLungReport();
    Future.delayed(Duration(seconds: 1), () {
      setState(() {
        _showHint = true;
      });
      Future.delayed(Duration(seconds: 5), () {
        setState(() {
          _showHint = false;
        });
      });
    });
  }

  Future<void> _fetchCardioReport() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      http.Response res = await http.post(
        Uri.parse('$uri/view-cardio-card'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token
        },
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        setState(() {
          cardioReport = {
            'userName': data['userName'],
            'updatedCardioData': data['cardiodata'],
          };
          cardioProbability = double.tryParse(data['cardiodata']
                          ['predictedProbability']
                      ?.replaceAll('%', '') ??
                  '0') ??
              0.0;
          cardioProbability /= 100;
        });
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _fetchDiaReport() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      http.Response res = await http.post(
        Uri.parse('$uri/view-dia-card'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token
        },
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        setState(() {
          diaReport = {
            'userName': data['userName'],
            'updatedDiaData': data['diadata'],
          };
          diaProbability = double.tryParse(data['diadata']
                          ['predictedProbability']
                      ?.replaceAll('%', '') ??
                  '0') ??
              0.0;
          diaProbability /= 100;
        });
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _fetchLungReport() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        setState(() {
          isLoading = false;
        });
        return;
      }

      http.Response res = await http.post(
        Uri.parse('$uri/view-lung-card'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token
        },
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        setState(() {
          lungReport = {
            'userName': data['userName'],
            'updatedLungData': data['lungdata'],
          };
          lungProbability = double.tryParse(data['lungdata']
                          ['predictedProbability']
                      ?.replaceAll('%', '') ??
                  '0') ??
              0.0;
          lungProbability /= 100;
        });
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    UserProvider userProvider = Provider.of<UserProvider>(context);
    User user = userProvider.user;
    return Scaffold(
      backgroundColor: Colors.teal.shade600,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                color: Colors.teal.shade600,
                child: Stack(
                  children: [
                    Positioned(
                      right: -110,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.tealAccent.withOpacity(0.13),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -50,
                      top: 20,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.tealAccent.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -80,
                      top: 60,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.tealAccent.withOpacity(0.08),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -50,
                      bottom: 100,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.tealAccent.withOpacity(0.1),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Material(
                      color: Colors.transparent, 
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                            120.0),
                        onTap: () async {
                          await testService.fetchCardioChartData(
                              context: context);
                        },
                        child: Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 120.0,
                                    height: 120.0,
                                    decoration: BoxDecoration(
                                      color: Colors.teal.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Positioned(
                                    top: 20.0,
                                    child: Text(
                                      "${(cardioProbability * 100).toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.lightBlue,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 25.0,
                                    left: 25.0,
                                    child: Text(
                                      "${(diaProbability * 100).toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 25.0,
                                    right: 25.0,
                                    child: Text(
                                      "${(lungProbability * 100).toStringAsFixed(0)}%",
                                      style: TextStyle(
                                        fontSize: 14.0,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.lightGreen,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              CircularPercentIndicator(
                                radius: 75.0,
                                lineWidth: 7.0,
                                percent: cardioProbability,
                                center: Text(""),
                                progressColor: Colors.lightBlue,
                                backgroundColor:
                                    Colors.lightBlue.withOpacity(0.3),
                                circularStrokeCap: CircularStrokeCap.round,
                                animation: true,
                                animationDuration: 1000,
                              ),
                              CircularPercentIndicator(
                                radius: 90.0,
                                lineWidth: 7.0,
                                percent: diaProbability,
                                center: Text(""),
                                progressColor: Colors.orange,
                                backgroundColor: Colors.orange.withOpacity(0.3),
                                circularStrokeCap: CircularStrokeCap.round,
                                animation: true,
                                animationDuration: 1000,
                              ),
                              CircularPercentIndicator(
                                radius: 105.0,
                                lineWidth: 7.0,
                                percent: lungProbability,
                                center: Text(""),
                                progressColor: Colors.lightGreen,
                                backgroundColor:
                                    Colors.lightGreen.withOpacity(0.3),
                                circularStrokeCap: CircularStrokeCap.round,
                                animation: true,
                                animationDuration: 1000,
                              ),
                              Positioned(
                                top: 35,
                                child: AnimatedOpacity(
                                  opacity: _showHint ? 1.0 : 0.0,
                                  duration: Duration(milliseconds: 500),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10.0, vertical: 5.0),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.7),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                    child: Text(
                                      "Click here to view",
                                      style: TextStyle(
                                        color: Colors.teal,
                                        fontSize: 12.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            "assets/icons/heart_inverted_outlined.png",
                            width: 20.0,
                            height: 20.0,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            "Heart Attack",
                            style: TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 10.0,
                              fontWeight: FontWeight.normal,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2.0),
                      Container(
                        width: 30.0,
                        height: 3.0,
                        decoration: BoxDecoration(
                          color: Colors.lightBlue,
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 25.0),
                  Column(
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            "assets/icons/blood_inverted_outlined.png",
                            width: 20.0,
                            height: 20.0,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            "Diabetes",
                            style: TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 10.0,
                              fontWeight: FontWeight.normal,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2.0),
                      Container(
                        width: 30.0,
                        height: 3.0,
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 25.0),
                  Column(
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            "assets/icons/lungs_inverted_outlined.png",
                            width: 20.0,
                            height: 20.0,
                          ),
                          const SizedBox(width: 8.0),
                          Text(
                            "Lung Cancer",
                            style: TextStyle(
                              fontFamily: 'OpenSans',
                              fontSize: 10.0,
                              fontWeight: FontWeight.normal,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2.0),
                      Container(
                        width: 30.0,
                        height: 3.0,
                        decoration: BoxDecoration(
                          color: Colors.lightGreen,
                          borderRadius: BorderRadius.circular(2.0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 50),
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25.0),
                  topRight: Radius.circular(25.0),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(252, 255, 255, 255),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 25),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 23.0),
                        child: Text(
                          'Reports',
                          style: TextStyle(
                            fontFamily: 'OpenSans',
                            fontSize: 18.0,
                            fontWeight: FontWeight.normal,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () async {
                          var response = await testService.viewAllCardioReports(
                              context: context);
                          if (response != null) {
                            CardioList(
                              userName: user.fullName,
                              cardioDataList: response['cardioDataList'],
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: PhysicalModel(
                            color: Colors.white,
                            elevation: 1,
                            borderRadius: BorderRadius.circular(12),
                            shadowColor: Colors.black,
                            child: Material(
                              color: Colors
                                  .transparent, // Needed for ripple effect
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                    12), // Match the card's border
                                onTap: () async {
                                  var response = await testService
                                      .viewAllCardioReports(context: context);
                                  if (response != null) {
                                    CardioList(
                                      userName: user.fullName,
                                      cardioDataList:
                                          response['cardioDataList'],
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5.0),
                                            child: Text(
                                              'Cardiovascular Reports',
                                              style: TextStyle(
                                                fontFamily: 'OpenSans',
                                                fontSize: 18.0,
                                                fontWeight: FontWeight.normal,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                          Spacer(),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10.0),
                                            child: Icon(
                                              Icons.chevron_right,
                                              size: 24.0,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5.0),
                                        child: Text(
                                          'All reports',
                                          style: TextStyle(
                                            fontFamily: 'OpenSans',
                                            fontSize: 12.0,
                                            fontWeight: FontWeight.normal,
                                            color: Colors.black45,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Image.asset(
                                        "assets/icons/heart_outlined.png",
                                        width: 24.0,
                                        height: 24.0,
                                      ),
                                      const SizedBox(height: 10),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: PhysicalModel(
                          color: Colors.white,
                          elevation: 1,
                          borderRadius: BorderRadius.circular(12),
                          shadowColor: Colors.black,
                          child: Material(
                            color:
                                Colors.transparent, 
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                  12), 
                              onTap: () async {
                                var response = await testService
                                    .viewAllDiaReports(context: context);
                                if (response != null) {
                                  DiaList(
                                    userName: user.fullName,
                                    diaDataList: response['diaDataList'],
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 5.0),
                                          child: Text(
                                            'Diabetes Reports',
                                            style: TextStyle(
                                              fontFamily: 'OpenSans',
                                              fontSize: 18.0,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Spacer(),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          child: Icon(
                                            Icons.chevron_right,
                                            size: 24.0,
                                            color: Colors.black45,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5.0),
                                      child: Text(
                                        'All reports',
                                        style: TextStyle(
                                          fontFamily: 'OpenSans',
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.black45,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Image.asset(
                                      "assets/icons/blood_outlined.png",
                                      width: 24.0,
                                      height: 24.0,
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      // Padding(
                      //   padding: const EdgeInsets.all(12),
                      //   child: GestureDetector(
                      //     onTap: () async {
                      //       var response = await testService.viewAllLungReports(
                      //           context: context);
                      //       if (response != null) {
                      //         LungList(
                      //           userName: user.fullName,
                      //           lungDataList: response['lungDataList'],
                      //         );
                      //       }
                      //     },
                      //     child: PhysicalModel(
                      //       color: Colors.white,
                      //       elevation: 1,
                      //       borderRadius: BorderRadius.circular(12),
                      //       shadowColor: Colors.black,
                      //       child: Container(
                      //         padding: const EdgeInsets.all(20.0),
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             Row(
                      //               children: [
                      //                 Padding(
                      //                   padding: const EdgeInsets.symmetric(
                      //                       horizontal: 5.0),
                      //                   child: Text(
                      //                     'Lung Cancer Reports',
                      //                     style: TextStyle(
                      //                       fontFamily: 'OpenSans',
                      //                       fontSize: 18.0,
                      //                       fontWeight: FontWeight.normal,
                      //                       color: Colors.black87,
                      //                     ),
                      //                   ),
                      //                 ),
                      //                 Spacer(),
                      //                 Padding(
                      //                   padding: const EdgeInsets.symmetric(
                      //                       horizontal: 10.0),
                      //                   child: Icon(
                      //                     Icons.chevron_right,
                      //                     size: 24.0,
                      //                     color: Colors.black45,
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //             Padding(
                      //               padding: const EdgeInsets.symmetric(
                      //                   horizontal: 5.0),
                      //               child: Text(
                      //                 'All reports',
                      //                 style: TextStyle(
                      //                   fontFamily: 'OpenSans',
                      //                   fontSize: 12.0,
                      //                   fontWeight: FontWeight.normal,
                      //                   color: Colors.black45,
                      //                 ),
                      //               ),
                      //             ),
                      //             const SizedBox(height: 20),
                      //             Image.asset(
                      //               "assets/icons/lungs_outlined.png",
                      //               width: 24.0,
                      //               height: 24.0,
                      //             ),
                      //             const SizedBox(height: 10),
                      //           ],
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: PhysicalModel(
                          color: Colors.white,
                          elevation: 1,
                          borderRadius: BorderRadius.circular(12),
                          shadowColor: Colors.black,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () async {
                                var response = await testService
                                    .viewAllLungReports(context: context);
                                if (response != null) {
                                  LungList(
                                    userName: user.fullName,
                                    lungDataList: response['lungDataList'],
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 5.0),
                                          child: Text(
                                            'Lung Cancer Reports',
                                            style: TextStyle(
                                              fontFamily: 'OpenSans',
                                              fontSize: 18.0,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Spacer(),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10.0),
                                          child: Icon(
                                            Icons.chevron_right,
                                            size: 24.0,
                                            color: Colors.black45,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5.0),
                                      child: Text(
                                        'All reports',
                                        style: TextStyle(
                                          fontFamily: 'OpenSans',
                                          fontSize: 12.0,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.black45,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Image.asset(
                                      "assets/icons/lungs_outlined.png",
                                      width: 24.0,
                                      height: 24.0,
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
