import 'dart:convert';
import 'package:cureo/constants/error_handling.dart';
import 'package:cureo/constants/global_variables.dart';
import 'package:cureo/constants/utils.dart';
import 'package:cureo/features/animation/screens/loadingpage.dart';
import 'package:cureo/features/auth/screens/signin.dart';
import 'package:cureo/models/groupuser.dart';
import 'package:cureo/models/user.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cureo/providers/user_provider.dart';



class AuthService {
void signUpUser({
  required BuildContext context,
  required String fullName,
  required String email,
  required String password,
}) async {
  try {
    User user = User(
      id: '',
      fullName: fullName,
      email: email,
      password: password,
      token: '',
    );

    http.Response res = await http.post(
      Uri.parse('$uri/api/signup'),
      body: user.toJson(),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
    );

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SignIn(),
            settings: RouteSettings(
              arguments: 'Account created! Login with the same credentials!',
            ),
          ),
        );
      },
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  }
}
void signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      http.Response res = await http.post(
        Uri.parse('$uri/api/signin'),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          Provider.of<UserProvider>(context, listen: false).setUser(res.body);

          var responseData = jsonDecode(res.body);
          if (responseData['token'] != null) {
            await prefs.setString('x-auth-token', responseData['token']);
            Navigator.pushNamedAndRemoveUntil(
              context,
              LoadingPage.routeName,
              (route) => false,
            );
          } else {
            showSnackBar(context, 'Error: Token not found in response');
          }
        },
      );
    } catch (e) {
      showSnackBar(context, e.toString());
    }
  }
  
  Future<bool> getUserData(BuildContext context) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token') ?? '';

    if (token.isEmpty) {
      prefs.setString('x-auth-token', '');
      return false; // No valid token, user needs to log in
    }

    var tokenRes = await http.post(
      Uri.parse('$uri/tokenIsValid'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );

    var response = jsonDecode(tokenRes.body);

    if (response == true) {
      // Token is valid, so now fetch user details
      http.Response userRes = await http.get(
        Uri.parse('$uri/'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );

      var userProvider = Provider.of<UserProvider>(context, listen: false);
      userProvider.setUser(userRes.body);
      return true; 
    }
    return false; 
  } catch (e) {
    return false;
  }
}
Future<void> linkExistingAccountInGroup({
  required BuildContext context,
  required String email,
  required String password,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    final res = await http.post(
      Uri.parse('$uri/api/link-existing-user'),
      headers: {
        'Content-Type': 'application/json',
        'x-auth-token': token!,
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        showSuccessSnackBar(
            context,
            'Account Linked Successfully!',
          );
      },
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  }
}

Future<void> createNewAccountInGroup({
  required BuildContext context,
  required String fullName,
  required String email,
  required String password,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    final res = await http.post(
      Uri.parse('$uri/api/create-profile-in-group'),
      headers: {
        'Content-Type': 'application/json',
        'x-auth-token': token!,
      },
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
      }),
    );

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        showSnackBar(context, 'New profile created and linked to group!');
      },
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  }
}
Future<List<GroupUser>> fetchGroupUsersInSameGroup({
  required BuildContext context,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    final res = await http.get(
      Uri.parse('$uri/api/group-members'),
      headers: {
        'Content-Type': 'application/json',
        'x-auth-token': token!,
      },
    );

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.map((json) => GroupUser.fromJson(json)).toList();
    } else {
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {},
      );
      return [];
    }
  } catch (e) {
    showSnackBar(context, e.toString());
    return [];
  }
}
Future<void> switchToProfile({
  required BuildContext context,
  required String targetUserId,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    final res = await http.post(
      Uri.parse('$uri/api/switch-profile'),
      headers: {
        'Content-Type': 'application/json',
        'x-auth-token': token!,
      },
      body: jsonEncode({'targetUserId': targetUserId}),
    );

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () async {
        final responseData = jsonDecode(res.body);

        if (responseData['token'] != null) {
          await prefs.setString('x-auth-token', responseData['token']);

          Provider.of<UserProvider>(context, listen: false)
              .setUser(jsonEncode(responseData));

          Navigator.pushNamedAndRemoveUntil(
            context,
            LoadingPage.routeName,
            (route) => false,
          );
        } else {
          showSnackBar(context, 'Error: Token not found in response');
        }
      },
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  }
}

Future<void> unlinkProfileFromGroup({
  required BuildContext context,
  required String targetUserId,
}) async {
  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('x-auth-token');

    final res = await http.post(
      Uri.parse('$uri/api/unlink-user'),
      headers: {
        'Content-Type': 'application/json',
        'x-auth-token': token!,
      },
      body: jsonEncode({'targetUserId': targetUserId}),
    );

    httpErrorHandle(
      response: res,
      context: context,
      onSuccess: () {
        showSuccessSnackBar(context, 'User removed from group successfully!');
      },
    );
  } catch (e) {
    showSnackBar(context, e.toString());
  }
}
Future<void> sendOtp({
  required BuildContext context,
  required String email,
}) async {
  try {
    final res = await http.post(
      Uri.parse('$uri/api/send-otp'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'email': email}),
    );

    if (res.statusCode == 200) {
      showSnackBar(context, 'OTP sent to your email!');
    } else if (res.statusCode == 400) {
      final body = jsonDecode(res.body);
      final msg = body['message'] ?? 'Invalid request';
      showSnackBar(context, msg); // Likely: "Email is required"
    } else if (res.statusCode == 500) {
      showSnackBar(context, 'Server error: Failed to send OTP. Please try again.');
    } else {
      showSnackBar(context, 'Unexpected error: ${res.statusCode}');
    }
  } catch (e) {
    showSnackBar(context, 'Network error: $e');
  }
}


Future<bool> verifyOtp({
  required BuildContext context,
  required String email,
  required String otp,
}) async {
  try {
    final res = await http.post(
      Uri.parse('$uri/api/verify-otp'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'email': email,
        'otp': otp,
      }),
    );

    if (res.statusCode == 200) {
      showSnackBar(context, 'OTP verified successfully!');
      return true;
    } else if (res.statusCode == 400) {
      final resBody = jsonDecode(res.body);
      String message = resBody['message'] ?? 'OTP verification failed';
      showSnackBar(context, message);
      return false;
    } else {
      showSnackBar(context, 'Unexpected error: ${res.statusCode}');
      return false;
    }
  } catch (e) {
    showSnackBar(context, 'An error occurred: $e');
    return false;
  }
}

Future<void> resetPassword({
  required BuildContext context,
  required String email,
  required String newPassword,
}) async {
  try {
    final res = await http.post(
      Uri.parse('$uri/api/reset-password'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'email': email, 'newPassword': newPassword}),
    );

    if (res.statusCode == 200) {
      showSnackBar(context, 'Password reset successful!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignIn()),
      );
    } else {
      final data = jsonDecode(res.body);
      showSnackBar(context, data['msg'] ?? 'Failed to reset password');
    }
  } catch (e) {
    showSnackBar(context, 'Network error: $e');
  }
}



}