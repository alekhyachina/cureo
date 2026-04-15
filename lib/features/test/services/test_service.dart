import 'dart:convert';
import 'package:cureo/constants/error_handling.dart';
import 'package:cureo/constants/global_variables.dart';
import 'package:cureo/constants/utils.dart';
import 'package:cureo/features/report/screens/Chart.dart';
import 'package:cureo/features/home/screens/notification.dart';
import 'package:cureo/features/report/screens/CardioList.dart';
import 'package:cureo/features/report/screens/DiaList.dart';
import 'package:cureo/features/report/screens/LungList.dart';
import 'package:cureo/features/test/screens/reportlung.dart';
import 'package:cureo/models/cardiodata.dart';
import 'package:cureo/models/diadata.dart';
import 'package:cureo/models/lungdata.dart';
import 'package:cureo/providers/notification_provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cureo/features/test/screens/reportcardio.dart';
import 'package:cureo/features/test/screens/reportdia.dart';

class TestService {
  final GlobalKey<NotificationPageState> notificationPageKey =
      GlobalKey<NotificationPageState>();
//get data
  void getCardioData(
      {required BuildContext context,
      required double? age,
      required double? height,
      required double? weight,
      required double? gender,
      required double? ap_hi,
      required double? ap_lo,
      required double? cholesterol,
      required double? gluc,
      required double? smoke,
      required double? alco,
      required double? activ}) async {
    try {
      // Retrieve the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      // Check if the token exists
      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }

      CardioData userdata = CardioData(
        id: '',
        age: age,
        height: height,
        weight: weight,
        gender: gender,
        ap_hi: ap_hi,
        ap_lo: ap_lo,
        cholesterol: cholesterol,
        gluc: gluc,
        smoke: smoke,
        alco: alco,
        activ: activ,
        predictionResult: '',
        predictedProbability: '',
      );

      http.Response res = await http.post(
        Uri.parse('$uri/api/cardiodata'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token, // Add token to the headers
        },
        body: userdata.toJson(),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          showSuccessSnackBar(
            context,
            'Successfully Submitted Your Data! Generate Your Report',
          );
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

//get dia data
  void getDiaData(
      {required BuildContext context,
      required double? age,
      required double? gender,
      required double? polyuria,
      required double? polydipsia,
      required double? sudden_weight_loss,
      required double? weakness,
      required double? polyphagia,
      required double? genital_thrush,
      required double? visual_blurring,
      required double? itching,
      required double? irritability,
      required double? delayed_healing,
      required double? partial_paresis,
      required double? muscle_stiffness,
      required double? alopecia,
      required double? obesity}) async {
    try {
      // Retrieve the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      // Check if the token exists
      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }

      DiaData userdata = DiaData(
        id: '',
        age: age,
        gender: gender,
        polyuria: polyuria,
        polydipsia: polydipsia,
        sudden_weight_loss: sudden_weight_loss,
        weakness: weakness,
        polyphagia: polyphagia,
        genital_thrush: genital_thrush,
        visual_blurring: visual_blurring,
        itching: itching,
        irritability: irritability,
        delayed_healing: delayed_healing,
        partial_paresis: partial_paresis,
        muscle_stiffness: muscle_stiffness,
        alopecia: alopecia,
        obesity: obesity,
        predictionResult: '',
        predictedProbability: '',
      );

      http.Response res = await http.post(
        Uri.parse('$uri/api/diadata'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token, // Add token to the headers
        },
        body: userdata.toJson(),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          showSuccessSnackBar(
            context,
            'Successfully Data Submitted! Generate Your Report',
          );
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

//get lung data
  void getLungData({
    required BuildContext context,
    required double? age,
    required double? gender,
    required double? smoking,
    required double? yellow_fingers,
    required double? anxiety,
    required double? peer_pressure,
    required double? chronic_disease,
    required double? fatigue,
    required double? allergy,
    required double? wheezing,
    required double? alcohol,
    required double? coughing,
    required double? shortness_of_breath,
    required double? swallowing_difficulty,
    required double? chest_pain,
  }) async {
    try {
      // Retrieve the token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      // Check if the token exists
      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }

      LungData userdata = LungData(
        id: '',
        gender: gender,
        age: age,
        smoking: smoking,
        yellow_fingers: yellow_fingers,
        anxiety: anxiety,
        peer_pressure: peer_pressure,
        chronic_disease: chronic_disease,
        fatigue: fatigue,
        allergy: allergy,
        wheezing: wheezing,
        alcohol: alcohol,
        coughing: coughing,
        shortness_of_breath: shortness_of_breath,
        swallowing_difficulty: swallowing_difficulty,
        chest_pain: chest_pain,
        predictionResult: '',
        predictedProbability: '',
      );

      http.Response res = await http.post(
        Uri.parse('$uri/api/lungdata'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token, // Add token to the headers
        },
        body: userdata.toJson(),
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          showSuccessSnackBar(
            context,
            'Successfully Data Submitted! Generate Your Report',
          );
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }

// get chat bot response
  Future<Map<String, dynamic>?> getChatbotResponse({
    required BuildContext context,
    required String message,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return null;
      }

      final Uri url =
          Uri.parse('$uri/chatbot-health'); // Make sure $uri is defined
      final Map<String, String> headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      };
      final Map<String, dynamic> requestBody = {
        'message': message,
      };

      final http.Response res = await http.post(
        url,
        headers: headers,
        body: jsonEncode(requestBody),
      );

      final statusCode = res.statusCode;

      if (statusCode == 200) {
        final data = jsonDecode(res.body);
        final reply = data['reply'];
        if (reply != null && reply.toString().isNotEmpty) {
          return {'reply': reply};
        } else {
          showSnackBar(context, 'Chatbot returned an empty response.');
        }
      } else {
        final errData = jsonDecode(res.body);
        final msg = errData['reply'] ?? 'Unknown error occurred.';
        showSnackBar(context, 'Chatbot error: $msg');
      }
    } catch (e) {
      showSnackBar(context, 'Chatbot request failed: ${e.toString()}');
    }
    return null;
  }

// get cardio prediction data
  Future<Map<String, dynamic>?> getCardioPredictData({
    required BuildContext context,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
      }

      // Make the POST request to your backend
      http.Response res = await http.post(
        Uri.parse('$uri/cardio-predict'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token!, // Add token to the headers
        },
      );

      
      var data = jsonDecode(res.body);

      
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          var userName = data['userName'];
          var updatedCardioData = data['updatedCardioData'];

          context.read<NotificationProvider>().addNotification(
                updatedCardioData['_id'],
                "New Report Available",
                "Your latest cardiovascular analysis report is ready.",
              );
          showSuccessSnackBar(
            context,
            'Successfully Generated Your Report!',
          );

          return {
            'userName': userName,
            'updatedCardioData': updatedCardioData,
          };
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
    return null;
  }

//dia prediction
  Future<Map<String, dynamic>?> getDiaPredictData(
      {required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
      }

      // Make the POST request to your backend
      http.Response res = await http.post(
        Uri.parse('$uri/dia-predict'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token! // Add token to the headers
        },
      );
      
      var data = jsonDecode(res.body);
     
      httpErrorHandle(
          response: res,
          context: context,
          onSuccess: () {
            var updatedDiaData = data['updatedDiaData'];
            var userName = data['userName'];
            context.read<NotificationProvider>().addNotification(
                  updatedDiaData['_id'],
                  "New Report Available",
                  "Your latest diabetes analysis report is ready.",
                );
            showSuccessSnackBar(
              context,
              'Successfully Generated Your Report!',
            );
            
            return {
              'userName': userName,
              'updatedDiaData': updatedDiaData,
            };
          });
    } catch (e) {
      showSnackBar(context, e.toString());
    }
    return null;
  }

//Lung prediction
  Future<Map<String, dynamic>?> getLungPredictData(
      {required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
      }

      
      http.Response res = await http.post(
        Uri.parse('$uri/lung-predict'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token! 
        },
      );
      
      var data = jsonDecode(res.body);
      
      httpErrorHandle(
          response: res,
          context: context,
          onSuccess: () {
            var updatedLungData = data['updatedLungData'];
            var userName = data['userName'];
            context.read<NotificationProvider>().addNotification(
                  updatedLungData['_id'],
                  "New Report Available",
                  "Your latest lung cancer analysis report is ready.",
                );
            showSuccessSnackBar(
              context,
              'Successfully Generated Your Report!',
            );
            return {
              'userName': userName,
              'updatedLungData': updatedLungData,
            };
          });
    } catch (e) {
      showSnackBar(context, e.toString());
    }
    return null;
  }

//view cardio data
  Future<Map<String, dynamic>?> viewCardioReport({
    required BuildContext context,
    required String reportId,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return null;
      }

      http.Response res = await http.post(
        Uri.parse('$uri/view-cardio-report'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
        body: jsonEncode({'reportId': reportId}),
      );

      var data = jsonDecode(res.body);

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          var updatedCardioData = data['cardiodata'];
          var userName = data['userName'];

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ReportCardio(
                userName: userName,
                updatedCardioData: updatedCardioData,
              );
            },
          );

          return {
            'userName': userName,
            'updatedCardioData': updatedCardioData,
          };
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
    return null;
  }

  Future<Map<String, dynamic>?> viewAllCardioReports({
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    if (token == null) {
      showSnackBar(context, 'Token is missing, please login again.');
      return null;
    }

    http.Response res = await http.post(
      Uri.parse('$uri/cardio-report-list'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );

    var data = jsonDecode(res.body);

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        List<dynamic> cardioDataList = data['cardioDataList'];
        String userName = data['userName'];

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return CardioList(
              userName: userName,
              cardioDataList: cardioDataList,
            );
          },
        );
        return {
          'userName': userName,
          'cardioDataList': cardioDataList,
        };
      },
    );
    return null;
  }

  Future<void> deleteCardioReport(String reportId,
      {required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }
      http.Response res = await http.delete(
        Uri.parse('$uri/delete-cardio-report/$reportId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {},
      );
    } catch (e) {
      showSnackBar(context, 'Error: ${e.toString()}');
    }
  }

//view chart
  Future<List<dynamic>?> fetchCardioChartData({
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    if (token == null) {
      showSnackBar(context, 'Token is missing, please login again.');
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('$uri/all-report-list'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token,
        },
      );

      var data = jsonDecode(response.body);

      httpErrorHandle(
        response: response,
        context: context,
        onSuccess: () {
          List<dynamic> cardioDataList = data['cardioDataList'];
          List<dynamic> diaDataList = data['diaDataList'];
          List<dynamic> lungDataList = data['lungDataList'];
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Chart(
                  cardioDataList: cardioDataList,
                  diaDataList: diaDataList,
                  lungDataList: lungDataList),
            ),
          );
        },
      );
    } catch (error) {
      showSnackBar(context, 'An error occurred while fetching data.');
      return null;
    }

    return null;
  }

//view diabetes report
  Future<Map<String, dynamic>?> viewDiaReport({
    required BuildContext context,
    required String reportId, // Accept the reportId as a parameter
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return null;
      }

      // Make the POST request to your backend
      http.Response res = await http.post(
        Uri.parse('$uri/view-dia-report'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token, // Add token to the headers
        },
        body:
            jsonEncode({'reportId': reportId}), // Include reportId in the body
      );

     
      var data = jsonDecode(res.body);

     
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          
          var updatedDiaData = data['diadata'];
          var userName = data['userName'];

          
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ReportDia(
                userName: userName,
                updatedDiaData: updatedDiaData,
              );
            },
          );

          
          return {
            'userName': userName,
            'updatedDiaData': updatedDiaData,
          };
        },
      );
    } catch (e) {
      // Handle any errors
      showSnackBar(context, e.toString());
    }
    return null;
  }

  Future<Map<String, dynamic>?> viewAllDiaReports({
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    if (token == null) {
      showSnackBar(context, 'Token is missing, please login again.');
      return null;
    }

    http.Response res = await http.post(
      Uri.parse('$uri/dia-report-list'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );

 
    var data = jsonDecode(res.body);

   
    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        
        List<dynamic> diaDataList = data['diaDataList'];
        String userName = data['userName'];

       
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return DiaList(
              userName: userName,
              diaDataList: diaDataList,
            );
          },
        );
      
        return {
          'userName': userName,
          'diaDataList': diaDataList,
        };
      },
    );
    return null;
  }

  Future<void> deleteDiaReport(String reportId,
      {required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }

            http.Response res = await http.delete(
        Uri.parse('$uri/delete-dia-report/$reportId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {},
      );
    } catch (e) {
      showSnackBar(context, 'Error: ${e.toString()}');
    }
  }

//view lungs report
  Future<Map<String, dynamic>?> viewLungReport({
    required BuildContext context,
    required String reportId, // Accept the reportId as a parameter
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return null;
      }

     
      http.Response res = await http.post(
        Uri.parse('$uri/view-lung-report'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token, // Add token to the headers
        },
        body:
            jsonEncode({'reportId': reportId}), // Include reportId in the body
      );

      var data = jsonDecode(res.body);

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          
          var updatedLungData = data['lungdata'];
          var userName = data['userName'];

          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ReportLung(
                userName: userName,
                updatedLungData: updatedLungData,
              );
            },
          );

         
          return {
            'userName': userName,
            'updatedLungData': updatedLungData,
          };
        },
      );
    } catch (e) {
  
      showSnackBar(context, e.toString());
    }
    return null;
  }

  Future<Map<String, dynamic>?> viewAllLungReports({
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    if (token == null) {
      showSnackBar(context, 'Token is missing, please login again.');
      return null;
    }

   
    http.Response res = await http.post(
      Uri.parse('$uri/lung-report-list'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );

    
    var data = jsonDecode(res.body);

   
    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
       
        List<dynamic> lungDataList = data['lungDataList'];
        String userName = data['userName'];

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return LungList(
              userName: userName,
              lungDataList: lungDataList,
            );
          },
        );
       
        return {
          'userName': userName,
          'lungDataList': lungDataList,
        };
      },
    );
    return null;
  }

  Future<void> deleteLungReport(String reportId,
      {required BuildContext context}) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null) {
        showSnackBar(context, 'Token is missing, please login again.');
        return;
      }

      http.Response res = await http.delete(
        Uri.parse('$uri/delete-lung-report/$reportId'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

    
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {},
      );
    } catch (e) {
      showSnackBar(context, 'Error: ${e.toString()}');
    }
  }
}
