import 'package:cureo/constants/utils.dart';
import 'package:cureo/features/auth/screens/signin.dart';
import 'package:cureo/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:cureo/common/widget/custom_button.dart';

class SignUp extends StatefulWidget {
  static const String routeName = '/signup-screen';
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _signUpFormKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isEmailVerified = false;

  @override
  void dispose() {
    super.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
  }

  void signUpUser() {
    authService.signUpUser(
      context: context,
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height / 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.teal.shade100,
                  Colors.teal.shade600,
                  Colors.teal.shade800
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Container(
              margin:
                  EdgeInsets.only(top: MediaQuery.of(context).size.height / 3),
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40))),
              child: const Text(""),
            ),
          ),
          SingleChildScrollView(
              child: Container(
            margin: const EdgeInsets.only(top: 60.0, left: 20.0, right: 20.0),
            child: Center(
              child: Column(children: [
                const SizedBox(
                  height: 110.0,
                ),
                Material(
                  elevation: 6.0,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Form(
                      key: _signUpFormKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 30.0),
                          const Text(
                            "Sign Up",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 25),
                          ),
                          const SizedBox(height: 30.0),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              hintText: 'Full Name',
                              hintStyle: TextStyle(fontWeight: FontWeight.bold),
                              prefixIcon: Icon(Icons.person_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'This field is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20.0),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: _emailController,
                                  decoration: const InputDecoration(
                                    hintText: 'Email',
                                    hintStyle:
                                        TextStyle(fontWeight: FontWeight.bold),
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'This field is required';
                                    }
                                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                        .hasMatch(value)) {
                                      return 'Enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 1,
                                child: SizedBox(
                                  height: 49,
                                  child: ElevatedButton(
                                    onPressed: _isEmailVerified
                                        ? null
                                        : () async {
                                            final email =
                                                _emailController.text.trim();
                                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                                .hasMatch(email)) {
                                              showSnackBar(context,
                                                  'Enter a valid email');
                                              return;
                                            }
                                            await authService.sendOtp(
                                                context: context, email: email);
                                            showModalBottomSheet(
                                              context: context,
                                              isScrollControlled:
                                                  true, 
                                              shape:
                                                  const RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.vertical(
                                                        top: Radius.circular(
                                                            20)),
                                              ),
                                              builder: (context) {
                                                final otpController =
                                                    TextEditingController();

                                                return Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 20,
                                                    right: 20,
                                                    top: 20,
                                                    bottom: MediaQuery.of(
                                                                context)
                                                            .viewInsets
                                                            .bottom +
                                                        20, 
                                                  ),
                                                  child: SafeArea(
                                                    child:
                                                        SingleChildScrollView(
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          const Text(
                                                            'Enter the OTP sent to your email',
                                                            style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold),
                                                          ),
                                                          const SizedBox(
                                                              height: 12),
                                                          TextField(
                                                            controller:
                                                                otpController,
                                                            keyboardType:
                                                                TextInputType
                                                                    .number,
                                                            decoration:
                                                                const InputDecoration(
                                                              border:
                                                                  OutlineInputBorder(),
                                                              hintText: 'OTP',
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              height: 20),
                                                          ElevatedButton(
                                                            style:
                                                                ElevatedButton
                                                                    .styleFrom(
                                                              backgroundColor:
                                                                  Colors.teal,
                                                              shape:
                                                                  RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                              ),
                                                            ),
                                                            onPressed:
                                                                () async {
                                                              final otp =
                                                                  otpController
                                                                      .text
                                                                      .trim();

                                                              if (otp.isEmpty) {
                                                                showSnackBar(
                                                                    context,
                                                                    'Please enter OTP');
                                                                return;
                                                              }

                                                              final verified =
                                                                  await authService
                                                                      .verifyOtp(
                                                                context:
                                                                    context,
                                                                email: email,
                                                                otp: otp,
                                                              );
                                                              Navigator.pop(
                                                                    context);
                                                              if (verified) {
                                                                setState(() {
                                                                  _isEmailVerified =
                                                                      true;
                                                                });
                                                              }
                                                            },
                                                            child: const Text(
                                                                'Verify OTP',
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white)),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isEmailVerified
                                          ? Colors.white
                                          : Colors.teal,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 0),
                                    ),
                                    child: _isEmailVerified
                                        ? const Icon(Icons.check_circle,
                                            color: Colors.green)
                                        : const Text('Verify',
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.white)),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20.0),
                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            decoration: InputDecoration(
                              hintText: 'Password',
                              hintStyle:
                                  const TextStyle(fontWeight: FontWeight.bold),
                              prefixIcon: const Icon(Icons.password_outlined),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible =
                                        !_isPasswordVisible; // Toggle visibility
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'This field is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 50.0),
                          CustomButton(
                            text: 'Sign Up',
                            onTap: () {
                              if (!_isEmailVerified) {
                                showSnackBar(context,
                                    'Please verify your email before signing up.');
                                return;
                              }

                              if (_signUpFormKey.currentState!.validate()) {
                                signUpUser();
                              }
                            },
                          ),
                          const SizedBox(height: 20.0),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const SignIn()),
                              );
                            },
                            child: const Text(
                              "Already have an account? Sign in",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 60.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ))
        ],
      ),
    );
  }
}
