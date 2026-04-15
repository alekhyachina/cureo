import 'package:flutter/material.dart';
import 'package:cureo/features/test/services/test_service.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  FormPageState createState() => FormPageState();
}

class FormPageState extends State<FormPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: Colors.teal,
          elevation: 0, // Remove shadow for a cleaner look
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: "Heart Attack"),
              Tab(text: "Diabetes"),
              Tab(text: "Lung Cancer"),
            ],
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
          ),
        ),
      ),
      body: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (OverscrollIndicatorNotification notification) {
          notification.disallowIndicator();
          return true; // Prevent default behavior
        },
        child: TabBarView(
          physics: const NeverScrollableScrollPhysics(), // Disable swipe
          controller: _tabController,
          children: const [
            MyForm(),
            AnimatedFormExample(),
            LungCancer(),
          ],
        ),
      ),
    );
  }
}

class MyForm extends StatefulWidget {
  const MyForm({super.key});
  static const String routeName = '/form';
  @override
  State<MyForm> createState() => _MyFormState();
}

class _MyFormState extends State<MyForm> {
  final _submitFormKey = GlobalKey<FormState>();
  final TestService testService = TestService();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _sysController = TextEditingController();
  final TextEditingController _diasController = TextEditingController();
  final TextEditingController _cholesterolController = TextEditingController();
  final TextEditingController _glucController = TextEditingController();
  final TextEditingController _smokeController = TextEditingController();
  final TextEditingController _alcoholController = TextEditingController();
  final TextEditingController _activController = TextEditingController();

  bool _isLoading = false;
  bool _showGenerateButton = false;

  double? _getNumFromController(TextEditingController controller) {
    if (controller.text.isNotEmpty) {
      return double.parse(controller.text);
    }
    return null;
  }

  @override
  void dispose() {
    super.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _genderController.dispose();
    _sysController.dispose();
    _diasController.dispose();
    _cholesterolController.dispose();
    _glucController.dispose();
    _smokeController.dispose();
    _alcoholController.dispose();
    _activController.dispose();
  }

  void getPredictData() async {
    setState(() {
      _isLoading = true;
    });

    await testService.getCardioPredictData(
      context: context,
    );

    setState(() {
      _isLoading = false;
    });
  }

  void getCardioData() {
    double? age = _getNumFromController(_ageController);
    double? height = _getNumFromController(_heightController);
    double? weight = _getNumFromController(_weightController);
    double? gender = _getNumFromController(_genderController);
    double? ap_hi = _getNumFromController(_sysController);
    double? ap_lo = _getNumFromController(_diasController);
    double? cholesterol = _getNumFromController(_cholesterolController);
    double? gluc = _getNumFromController(_glucController);
    double? smoke = _getNumFromController(_smokeController);
    double? alco = _getNumFromController(_alcoholController);
    double? activ = _getNumFromController(_activController);

    testService.getCardioData(
        context: context,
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
        activ: activ);
  }

  Widget _buildLoadingDialog() {
    return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1), // Start offscreen (bottom)
          end: Offset.zero, // Slide to the center
        ).animate(
          CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOut, // Smooth slide animation
          ),
        ),
        child: Container(
          width: double.infinity, // Makes the container match the screen width
          height: 100,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                spreadRadius: 1,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Image.asset(
                  "assets/images/report-unscreen.gif",
                  height: 75,
                  width: 75,
                ),
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  "Generating your report",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white54,
      body: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Form(
            key: _submitFormKey,
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // const Text(
                    //   'Enter Your Data',
                    //   style: TextStyle(
                    //     fontSize: 16,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.teal,
                    //   ),
                    // ),
                    const SizedBox(
                      height: 16.0,
                    ),

                    TextFormField(
                      controller: _ageController,
                      decoration: InputDecoration(
                        labelText: 'Age',
                        hintText: 'in years',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a valid age';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Height Field
                    TextFormField(
                      controller: _heightController,
                      decoration: InputDecoration(
                        labelText: 'Height',
                        hintText: 'in meters',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a valid height';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Weight Field
                    TextFormField(
                      controller: _weightController,
                      decoration: InputDecoration(
                        labelText: 'Weight',
                        hintText: 'in kg',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a valid weight';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Gender Field
                    DropdownButtonFormField<String>(
                      value: _genderController.text.isEmpty
                          ? null
                          : _genderController.text,
                      decoration: InputDecoration(
                        labelText: 'Gender',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Male', '2': 'Female'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _genderController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a valid gender';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Systolic Pressure Field
                    TextFormField(
                      controller: _sysController,
                      decoration: InputDecoration(
                        labelText: 'Systolic Pressure',
                        hintText: 'in mm of Hg',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a valid systolic pressure';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Diastolic Pressure Field
                    TextFormField(
                      controller: _diasController,
                      decoration: InputDecoration(
                        labelText: 'Diastolic Pressure',
                        hintText: 'in mm of Hg',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a valid diastolic pressure';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Blood Cholesterol Level Field
                    DropdownButtonFormField<String>(
                      value: _cholesterolController.text.isEmpty
                          ? null
                          : _cholesterolController.text,
                      decoration: InputDecoration(
                        labelText: 'Blood Cholesterol Level',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Normal', '2': 'High', '3': 'Above'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _cholesterolController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a valid cholesterol level';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Glucose Level Field
                    DropdownButtonFormField<String>(
                      value: _glucController.text.isEmpty
                          ? null
                          : _glucController.text,
                      decoration: InputDecoration(
                        labelText: 'Blood Sugar (Glucose) Level',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Normal', '2': 'High', '3': 'Above'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _glucController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a valid glucose level';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Smoking Field
                    DropdownButtonFormField<String>(
                      value: _smokeController.text.isEmpty
                          ? null
                          : _smokeController.text,
                      decoration: InputDecoration(
                        labelText: 'Do you smoke?',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Yes', '0': 'No'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _smokeController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select valid smoking data';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Alcohol Field
                    DropdownButtonFormField<String>(
                      value: _alcoholController.text.isEmpty
                          ? null
                          : _alcoholController.text,
                      decoration: InputDecoration(
                        labelText: 'Do you consume alcohol?',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Yes', '0': 'No'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _alcoholController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select valid alcohol data';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12.0),

                    // Regular Exercise Field
                    DropdownButtonFormField<String>(
                      value: _activController.text.isEmpty
                          ? null
                          : _activController.text,
                      decoration: InputDecoration(
                        labelText: 'Do you exercise regularly?',
                        hintText: 'Select an option',
                        hintStyle: const TextStyle(
                          fontSize: 16.0,
                          color: Color.fromARGB(255, 172, 169, 169),
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 230, 240, 250),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                          horizontal: 12.0,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                      ),
                      items: {'1': 'Yes', '0': 'No'}
                          .entries
                          .map((entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(entry.value),
                              ))
                          .toList(),
                      onChanged: (value) {
                        _activController.text = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select valid activity data';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(
                      height: 22.0,
                    ),
                    SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_submitFormKey.currentState!.validate()) {
                              getCardioData();
                              setState(() {
                                _showGenerateButton = true;
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    12), // Rounded corners
                              ),
                              backgroundColor:
                                  const Color.fromARGB(255, 255, 255, 255)),
                          child: const Text(
                            "Submit Data",
                            style: TextStyle(
                                color: Color.fromARGB(255, 0, 150, 136),
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        )),
                    const SizedBox(
                      height: 20.0,
                    ),
                    const SizedBox(
                      height: 20.0,
                    ),
                    if (_showGenerateButton)
                      SizedBox(
                        height: 50,
                        width: 190,
                        child: ElevatedButton(
                          onPressed: () async {
                            showModalBottomSheet(
                              context: context,
                              isDismissible:
                                  false, // Prevent user from dismissing the sheet
                              enableDrag: false, // Disable drag to close
                              backgroundColor: Colors.transparent,
                              builder: (BuildContext context) {
                                return _buildLoadingDialog();
                              },
                            );

                            // Call the async function
                            await testService.getCardioPredictData(
                                context: context);

                            // Close the bottom sheet after the async operation
                            Navigator.of(context).pop();

                            setState(() {
                              _showGenerateButton = false;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12), // Rounded corners
                            ),
                            backgroundColor: Colors.teal,
                          ),
                          child: const Text(
                            "Generate Report",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(
                      height: 50.0,
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}

class AnimatedFormExample extends StatefulWidget {
  const AnimatedFormExample({super.key});

  @override
  State<AnimatedFormExample> createState() => _AnimatedFormExampleState();
}

class _AnimatedFormExampleState extends State<AnimatedFormExample>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TestService testService = TestService();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _polyuriaController = TextEditingController();
  final TextEditingController _polydipsiaController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _weaknessController = TextEditingController();
  final TextEditingController _polyphagiaController = TextEditingController();
  final TextEditingController _genitalThrushController =
      TextEditingController();
  final TextEditingController _visualBlurringController =
      TextEditingController();
  final TextEditingController _itchingController = TextEditingController();
  final TextEditingController _irritabilityController = TextEditingController();
  final TextEditingController _delayedHealingController =
      TextEditingController();
  final TextEditingController _partialParesisController =
      TextEditingController();
  final TextEditingController _muscleStiffnessController =
      TextEditingController();
  final TextEditingController _alopeciaController = TextEditingController();
  final TextEditingController _obesityController = TextEditingController();

  bool _isLoading = false;
  bool _showGenerateButton = false;
  // Animation Controllers
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Fade-in animation
    _fadeInAnimation = Tween<double>(begin: 1, end: 1.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start the fade-in animation
    _animationController.forward();
  }

  double? _getFromController(TextEditingController controller) {
    if (controller.text.isNotEmpty) {
      return double.parse(
          controller.text); // Converts string to num (int or double)
    }
    return null;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _ageController.dispose();
    _genderController.dispose();
    _polyuriaController.dispose();
    _polydipsiaController.dispose();
    _weightController.dispose();
    _weaknessController.dispose();
    _polyphagiaController.dispose();
    _genitalThrushController.dispose();
    _visualBlurringController.dispose();
    _itchingController.dispose();
    _irritabilityController.dispose();
    _delayedHealingController.dispose();
    _partialParesisController.dispose();
    _muscleStiffnessController.dispose();
    _alopeciaController.dispose();
    _obesityController.dispose();
    super.dispose();
  }

  void getDiaData() {
    double? age = _getFromController(_ageController);
    double? gender = _getFromController(_genderController);
    double? polyuria = _getFromController(_polyuriaController);
    double? polydipsia = _getFromController(_polydipsiaController);
    double? sudden_weight_loss = _getFromController(_weightController);
    double? weakness = _getFromController(_weaknessController);
    double? polyphagia = _getFromController(_polyphagiaController);
    double? genital_thrush = _getFromController(_genitalThrushController);
    double? visual_blurring = _getFromController(_visualBlurringController);
    double? itching = _getFromController(_itchingController);
    double? irritablity = _getFromController(_irritabilityController);
    double? delayed_healing = _getFromController(_delayedHealingController);
    double? partial_paresis = _getFromController(_partialParesisController);
    double? muscle_stiffness = _getFromController(_muscleStiffnessController);
    double? alopecia = _getFromController(_alopeciaController);
    double? obesity = _getFromController(_obesityController);

    testService.getDiaData(
        context: context,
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
        irritability: irritablity,
        delayed_healing: delayed_healing,
        partial_paresis: partial_paresis,
        muscle_stiffness: muscle_stiffness,
        alopecia: alopecia,
        obesity: obesity);
  }

  Widget _buildLoadingDialog() {
    return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1), // Start offscreen (bottom)
          end: Offset.zero, // Slide to the center
        ).animate(
          CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOut, // Smooth slide animation
          ),
        ),
        child: Container(
          width: double.infinity, // Makes the container match the screen width
          height: 100,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                spreadRadius: 1,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Image.asset(
                  "assets/images/report-unscreen.gif",
                  height: 75,
                  width: 75,
                ),
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  "Generating your report",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(5.0),
        child: Form(
          key: _formKey,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 16.0,
                  ),
                  TextFormField(
                    controller: _ageController,
                    decoration: InputDecoration(
                      labelText: 'Age',
                      hintText: 'in years',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your Age';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter a correct Age';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Gender Field
                  DropdownButtonFormField<String>(
                    value: _genderController.text.isEmpty
                        ? null
                        : _genderController.text,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      hintText: 'Select a gender',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Female', '0': 'Male'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _genderController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select your gender';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Polyuria Field
                  DropdownButtonFormField<String>(
                    value: _polyuriaController.text.isEmpty
                        ? null
                        : _polyuriaController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you urinate frequently?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _polyuriaController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Polyuria';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Polydipsia Field
                  DropdownButtonFormField<String>(
                    value: _polydipsiaController.text.isEmpty
                        ? null
                        : _polydipsiaController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you suffer from excessive thirst?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _polydipsiaController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Polydipsia';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Weight Loss Field
                  DropdownButtonFormField<String>(
                    value: _weightController.text.isEmpty
                        ? null
                        : _weightController.text,
                    decoration: InputDecoration(
                      labelText: 'Are you facing irregular weight loss?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _weightController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Sudden Weight Loss';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Weakness Field
                  DropdownButtonFormField<String>(
                    value: _weaknessController.text.isEmpty
                        ? null
                        : _weaknessController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you feel weak?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _weaknessController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Weakness';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Polyphagia Field
                  DropdownButtonFormField<String>(
                    value: _polyphagiaController.text.isEmpty
                        ? null
                        : _polyphagiaController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you suffer from excessive hunger?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _polyphagiaController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Polyphagia';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Genital Thrush Field
                  DropdownButtonFormField<String>(
                    value: _genitalThrushController.text.isEmpty
                        ? null
                        : _genitalThrushController.text,
                    decoration: InputDecoration(
                      labelText: 'Does your genitals have itching or redness?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _genitalThrushController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Genital Thrush';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Visual Blurring Field
                  DropdownButtonFormField<String>(
                    value: _visualBlurringController.text.isEmpty
                        ? null
                        : _visualBlurringController.text,
                    decoration: InputDecoration(
                      labelText: 'Do your eyes feel blurry?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _visualBlurringController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Visual Blurring';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Itching Field
                  DropdownButtonFormField<String>(
                    value: _itchingController.text.isEmpty
                        ? null
                        : _itchingController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you feel itching?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _itchingController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Itching';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Irritability Field
                  DropdownButtonFormField<String>(
                    value: _irritabilityController.text.isEmpty
                        ? null
                        : _irritabilityController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you feel easily upset or annoyed?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _irritabilityController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Irritability';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Delayed Healing Field
                  DropdownButtonFormField<String>(
                    value: _delayedHealingController.text.isEmpty
                        ? null
                        : _delayedHealingController.text,
                    decoration: InputDecoration(
                      labelText: 'Do your cuts or wounds take long to heal?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _delayedHealingController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Delayed Healing';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Partial Paresis Field
                  DropdownButtonFormField<String>(
                    value: _partialParesisController.text.isEmpty
                        ? null
                        : _partialParesisController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you feel weak in part of your body?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _partialParesisController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Partial Paresis';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Muscle Stiffness Field
                  DropdownButtonFormField<String>(
                    value: _muscleStiffnessController.text.isEmpty
                        ? null
                        : _muscleStiffnessController.text,
                    decoration: InputDecoration(
                      labelText: 'Do your muscles feel tight or hard?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _muscleStiffnessController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Muscle Stiffness';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Alopecia Field
                  DropdownButtonFormField<String>(
                    value: _alopeciaController.text.isEmpty
                        ? null
                        : _alopeciaController.text,
                    decoration: InputDecoration(
                      labelText: 'Are you losing hair?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _alopeciaController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Alopecia';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Obesity Field
                  DropdownButtonFormField<String>(
                    value: _obesityController.text.isEmpty
                        ? null
                        : _obesityController.text,
                    decoration: InputDecoration(
                      labelText: 'Are you very overweight?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '0': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _obesityController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option for Obesity';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            getDiaData();
                            setState(() {
                              _showGenerateButton = true;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12), // Rounded corners
                            ),
                            backgroundColor:
                                const Color.fromARGB(255, 255, 255, 255)),
                        child: const Text(
                          "Submit Data",
                          style: TextStyle(
                              color: Color.fromARGB(255, 0, 150, 136),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold),
                        ),
                      )),
                  const SizedBox(
                    height: 20.0,
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  if (_showGenerateButton)
                    SizedBox(
                      height: 50,
                      width: 190,
                      child: ElevatedButton(
                        onPressed: () async {
                          showModalBottomSheet(
                            context: context,
                            isDismissible:
                                false, // Prevent user from dismissing the sheet
                            enableDrag: false, // Disable drag to close
                            backgroundColor: Colors.transparent,
                            builder: (BuildContext context) {
                              return _buildLoadingDialog();
                            },
                          );

                          // Call the async function
                          await testService.getDiaPredictData(context: context);

                          // Close the bottom sheet after the async operation
                          Navigator.of(context).pop();

                          setState(() {
                            _showGenerateButton = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12), // Rounded corners
                          ),
                          backgroundColor: Colors.teal,
                        ),
                        child: const Text(
                          "Generate Report",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(
                    height: 50.0,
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

class LungCancer extends StatefulWidget {
  const LungCancer({super.key});

  @override
  State<LungCancer> createState() => _LungCancer();
}

class _LungCancer extends State<LungCancer>
    with SingleTickerProviderStateMixin {
  final _secondformKey = GlobalKey<FormState>();
  final TestService testService = TestService();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _smokingController = TextEditingController();
  final TextEditingController _yellow_fingersController =
      TextEditingController();
  final TextEditingController _anxietyController = TextEditingController();
  final TextEditingController _peer_pressureController =
      TextEditingController();
  final TextEditingController _chronic_diseaseController =
      TextEditingController();
  final TextEditingController _fatigueController = TextEditingController();
  final TextEditingController _allergyController = TextEditingController();
  final TextEditingController _wheezingController = TextEditingController();
  final TextEditingController _alcoholController = TextEditingController();
  final TextEditingController _coughingController = TextEditingController();
  final TextEditingController _shortness_of_breathController =
      TextEditingController();
  final TextEditingController _swallowing_difficultyController =
      TextEditingController();
  final TextEditingController _chest_painController = TextEditingController();

  bool _isLoading = false;
  bool _showGenerateButton = false;
  // Animation Controllers
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Fade-in animation
    _fadeInAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start the fade-in animation
    _animationController.forward();
  }

  double? _getFromController(TextEditingController controller) {
    if (controller.text.isNotEmpty) {
      return double.parse(
          controller.text); // Converts string to num (int or double)
    }
    return null;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _genderController.dispose();
    _ageController.dispose();
    _smokingController.dispose();
    _yellow_fingersController.dispose();
    _anxietyController.dispose();
    _peer_pressureController.dispose();
    _chronic_diseaseController.dispose();
    _fatigueController.dispose();
    _allergyController.dispose();
    _wheezingController.dispose();
    _alcoholController.dispose();
    _coughingController.dispose();
    _shortness_of_breathController.dispose();
    _swallowing_difficultyController.dispose();
    _chest_painController.dispose();
    super.dispose();
  }

  void getLungData() {
    double? gender = _getFromController(_genderController);
    double? age = _getFromController(_ageController);
    double? smoking = _getFromController(_smokingController);
    double? yellow_fingers = _getFromController(_yellow_fingersController);
    double? anxiety = _getFromController(_anxietyController);
    double? peer_pressure = _getFromController(_peer_pressureController);
    double? chronic_disease = _getFromController(_chronic_diseaseController);
    double? fatigue = _getFromController(_fatigueController);
    double? allergy = _getFromController(_allergyController);
    double? wheezing = _getFromController(_wheezingController);
    double? alcohol = _getFromController(_alcoholController);
    double? coughing = _getFromController(_coughingController);
    double? shortness_of_breath =
        _getFromController(_shortness_of_breathController);
    double? swallowing_difficulty =
        _getFromController(_swallowing_difficultyController);
    double? chest_pain = _getFromController(_chest_painController);

    testService.getLungData(
        context: context,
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
        chest_pain: chest_pain);
  }

  Widget _buildLoadingDialog() {
    return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1), // Start offscreen (bottom)
          end: Offset.zero, // Slide to the center
        ).animate(
          CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.easeOut, // Smooth slide animation
          ),
        ),
        child: Container(
          width: double.infinity, // Makes the container match the screen width
          height: 100,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                spreadRadius: 1,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: Image.asset(
                  "assets/images/report-unscreen.gif",
                  height: 75,
                  width: 75,
                ),
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: Text(
                  "Generating your report",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ],
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Form(
          key: _secondformKey,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    height: 16.0,
                  ),
                  DropdownButtonFormField<String>(
                    value: _genderController.text.isEmpty
                        ? null
                        : _genderController.text,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      hintText: '1 For Male, 2 For Female',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'0': 'Male', '1': 'Female'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _genderController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select your gender';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _ageController,
                    decoration: InputDecoration(
                      labelText: 'Age',
                      hintText: 'in years',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your age';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _smokingController.text.isEmpty
                        ? null
                        : _smokingController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you smoke?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _smokingController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _yellow_fingersController.text.isEmpty
                        ? null
                        : _yellow_fingersController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have yellow fingers?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _yellow_fingersController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _anxietyController.text.isEmpty
                        ? null
                        : _anxietyController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you suffer from anxiety?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _anxietyController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _peer_pressureController.text.isEmpty
                        ? null
                        : _peer_pressureController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you suffer from peer pressure?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _peer_pressureController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _chronic_diseaseController.text.isEmpty
                        ? null
                        : _chronic_diseaseController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have any chronic diseases?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _chronic_diseaseController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _fatigueController.text.isEmpty
                        ? null
                        : _fatigueController.text,
                    decoration: InputDecoration(
                      labelText: 'Are you suffering from fatigue?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _fatigueController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _allergyController.text.isEmpty
                        ? null
                        : _allergyController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have allergies?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _allergyController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _wheezingController.text.isEmpty
                        ? null
                        : _wheezingController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have wheezing?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _wheezingController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _alcoholController.text.isEmpty
                        ? null
                        : _alcoholController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you drink alcohol?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _alcoholController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _coughingController.text.isEmpty
                        ? null
                        : _coughingController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have coughing?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _coughingController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _shortness_of_breathController.text.isEmpty
                        ? null
                        : _shortness_of_breathController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have shortness of breath?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _shortness_of_breathController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _swallowing_difficultyController.text.isEmpty
                        ? null
                        : _swallowing_difficultyController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you have difficulty swallowing?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _swallowing_difficultyController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: _chest_painController.text.isEmpty
                        ? null
                        : _chest_painController.text,
                    decoration: InputDecoration(
                      labelText: 'Do you suffer from chest pain?',
                      hintText: 'Select an option',
                      hintStyle: const TextStyle(
                        fontSize: 16.0,
                        color: Color.fromARGB(255, 172, 169, 169),
                      ),
                      filled: true,
                      fillColor: const Color.fromARGB(255, 230, 240, 250),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    items: {'1': 'Yes', '2': 'No'}
                        .entries
                        .map((entry) => DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(entry.value),
                            ))
                        .toList(),
                    onChanged: (value) {
                      _chest_painController.text = value!;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an option';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_secondformKey.currentState!.validate()) {
                            getLungData();
                            setState(() {
                              _showGenerateButton = true;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12), // Rounded corners
                            ),
                            backgroundColor:
                                const Color.fromARGB(255, 255, 255, 255)),
                        child: const Text(
                          "Submit Data",
                          style: TextStyle(
                              color: Color.fromARGB(255, 0, 150, 136),
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold),
                        ),
                      )),
                  const SizedBox(
                    height: 20.0,
                  ),
                  const SizedBox(
                    height: 20.0,
                  ),
                  if (_showGenerateButton)
                    SizedBox(
                      height: 50,
                      width: 190,
                      child: ElevatedButton(
                        onPressed: () async {
                          showModalBottomSheet(
                            context: context,
                            isDismissible:
                                false, // Prevent user from dismissing the sheet
                            enableDrag: false, // Disable drag to close
                            backgroundColor: Colors.transparent,
                            builder: (BuildContext context) {
                              return _buildLoadingDialog();
                            },
                          );

                          // Call the async function
                          await testService.getLungPredictData(context: context);

                          // Close the bottom sheet after the async operation
                          Navigator.of(context).pop();
                          setState(() {
                            _showGenerateButton = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12), // Rounded corners
                          ),
                          backgroundColor: Colors.teal,
                        ),
                        child: const Text(
                          "Generate Report",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(
                    height: 50.0,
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
