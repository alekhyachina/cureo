import 'package:card_loading/card_loading.dart';
import 'package:cureo/common/widget/bottom_bar.dart';
import 'package:cureo/constants/global_variables.dart';
import 'package:cureo/features/auth/screens/signin.dart';
import 'package:cureo/features/auth/services/auth_service.dart';
import 'package:cureo/features/home/screens/app_instructions.dart';
import 'package:cureo/features/home/screens/chatbotwindow.dart';
import 'package:cureo/features/home/screens/diapredictioncard.dart';
import 'package:cureo/features/home/screens/lungpredictioncard.dart';
import 'package:cureo/features/home/screens/notification.dart';
import 'package:cureo/features/home/screens/cardiopredictioncard.dart';
import 'package:cureo/features/test/services/test_service.dart';
import 'package:cureo/models/groupuser.dart';
import 'package:cureo/providers/notification_provider.dart';
import 'package:cureo/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:cureo/models/user.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:badges/badges.dart' as badges;

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  static const String routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TestService testService = TestService();
  Map<String, dynamic>? cardioReport;
  Map<String, dynamic>? diaReport;
  Map<String, dynamic>? lungReport;
  bool isLoading = true;
  int notificationCount = 0;

  final TextEditingController _chatController = TextEditingController();
  String _chatbotReply = '';

  @override
  void initState() {
    super.initState();
    _fetchCardioReport();
    _fetchDiaReport();
    _fetchLungReport();
    _loadAvatar();
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  final AuthService authService = AuthService();
  String? _avatarImage;

  final List<String> _assetImages = [
    'assets/images/avatar1-removebg-preview.png',
    'assets/images/avatar2-removebg-preview.png',
    'assets/images/avatar3-removebg-preview.png',
    'assets/images/avatar4-removebg-preview.png',
    'assets/images/avatar5-removebg-preview.png',
    'assets/images/avatar6-removebg-preview.png'
  ];

  Future<void> _loadAvatar() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _avatarImage = prefs.getString('avatarImage');
    });
  }

  Future<void> _saveAvatar(String avatarPath) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('avatarImage', avatarPath);
  }

  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('x-auth-token');
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SignIn()),
      (route) => false,
    );
  }

  void openDrawer(BuildContext context, User user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 40),
                const Text(
                  "Profile",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                    showDialog(
                      context: context,
                      builder: (context) => const AppInstructionsDialog(),
                    );
                  },
                  icon: const Icon(Icons.info_outline,
                      size: 25, color: Colors.black45),
                ),
              ],
            ),

            // User Info Card
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 1, 120, 108),
                    Color.fromARGB(255, 8, 213, 179)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Avatar
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          backgroundImage: _avatarImage != null
                              ? AssetImage(_avatarImage!)
                              : null,
                          child: _avatarImage == null
                              ? const Icon(Icons.person,
                                  size: 40, color: Colors.black)
                              : null,
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).pop();
                              _selectAvatar(context);
                            },
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.white.withOpacity(0.9),
                              child: const Icon(Icons.edit,
                                  size: 18, color: Colors.teal),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // User Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            user.email,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () => logout(context),
                            icon: const Icon(Icons.logout, size: 18),
                            label: const Text("Logout"),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.teal,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              textStyle: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Linked Accounts',
              style: TextStyle(
                fontFamily: 'OpenSans',
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),

            FutureBuilder<List<GroupUser>>(
              future:
                  AuthService().fetchGroupUsersInSameGroup(context: context),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: CircularProgressIndicator(strokeWidth: 5),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const Text('Failed to load group members.');
                }

                final groupUsers = snapshot.data!;

                return SizedBox(
                  height: 130,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Add Account button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () => _showLinkOptionsDialog(context),
                                child: CircleAvatar(
                                  radius: 35,
                                  backgroundColor: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.add,
                                    size: 35,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const SizedBox(
                                width: 80,
                                child: Text(
                                  "Link \n Account",
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                              const SizedBox(
                                width: 80,
                                child: Text(
                                  "+",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Linked group users
                        ...groupUsers
                            .where((member) => member.id != user.id)
                            .map((member) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: GestureDetector(
                              onTap: () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(16)),
                                  ),
                                  builder: (context) {
                                    return SafeArea(
                                      child: Wrap(
                                        children: [
                                          ListTile(
                                            leading: const Icon(Icons.login),
                                            title: const Text('Login'),
                                            onTap: () async {
                                              await AuthService()
                                                  .switchToProfile(
                                                context: context,
                                                targetUserId: member.id,
                                              );
                                              Navigator.pop(context);
                                            },
                                          ),
                                          ListTile(
                                            leading:
                                                const Icon(Icons.person_remove),
                                            title: const Text('Remove'),
                                            onTap: () async {
                                              final confirm =
                                                  await showDialog<bool>(
                                                context: context,
                                                builder: (context) =>
                                                    AlertDialog(
                                                  title: const Text(
                                                      'Confirm Removal'),
                                                  content: const Text(
                                                    'Are you sure you want to remove this profile from your linked accounts?',
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context, false),
                                                      child:
                                                          const Text('Cancel'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                              context, true),
                                                      child: const Text(
                                                        'Remove',
                                                        style: TextStyle(
                                                            color: Colors.red),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );

                                              if (confirm == true) {
                                                Navigator.pop(
                                                    context); // Close the action sheet first
                                                await AuthService()
                                                    .unlinkProfileFromGroup(
                                                  context: context,
                                                  targetUserId: member.id,
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Column(
                                children: [
                                  const CircleAvatar(
                                    radius: 35,
                                    backgroundColor: Colors.teal,
                                    child: Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      member.fullName,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      member.email,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLinkOptionsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Link Account",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        content: const Text(
          "Choose an option to link another account",
          style: TextStyle(fontSize: 16),
        ),
        actionsPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  _showLinkExistingAccountDialog(context);
                },
                icon: const Icon(Icons.link),
                label: const Text("Link Existing Account"),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  _showCreateNewAccountDialog(context);
                },
                icon: const Icon(Icons.person_add),
                label: const Text("Create New Account"),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.teal,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLinkExistingAccountDialog(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Link Existing Account"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              await AuthService().linkExistingAccountInGroup(
                context: context,
                email: email,
                password: password,
              );
              Navigator.of(context).pop(); // Close the dialog
            },
            child: const Text("Link"),
          ),
        ],
      ),
    );
  }

  void _showCreateNewAccountDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Create New Account"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final email = emailController.text.trim();
              final password = passwordController.text.trim();

              await AuthService().createNewAccountInGroup(
                context: context,
                fullName: name,
                email: email,
                password: password,
              );
              Navigator.of(context).pop(); // Close the dialog
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  Future<void> _selectAvatar(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _assetImages.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () async {
                  final selectedImage = _assetImages[index];
                  setState(() {
                    _avatarImage = selectedImage;
                  });
                  await _saveAvatar(
                      selectedImage); // Save avatar to persistence
                  Navigator.pop(context); // Close the modal
                },
                child: CircleAvatar(
                  backgroundImage: AssetImage(_assetImages[index]),
                  radius: 50,
                ),
              );
            },
          ),
        );
      },
    );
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
        });
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  bool showFeelingSelection = true;
  @override
  Widget build(BuildContext context) {
    UserProvider userProvider = Provider.of<UserProvider>(context);
    User? user = userProvider.user;
    final unreadCount = context.watch<NotificationProvider>().unreadCount;

    final List<String> imagePaths = [
      // 'assets/images/medical1.png',
      'assets/images/medical2.jpg',
      // 'assets/images/medical3.png',
      'assets/images/medical4.jpg',
      // 'assets/images/medical5.png',
      'assets/images/medical6.jpeg',
    ];

    return Scaffold(
      backgroundColor: Colors.teal, // Teal background for the top part
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: Column(children: [
                  // Top part of the screen (teal background)
                  Container(
                    color: Colors.teal, // Background color for the top section
                    child: Stack(
                      children: [
                        // Circular background designs
                        Positioned(
                          right: -70,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.tealAccent.withOpacity(0.2),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -30,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.tealAccent.withOpacity(0.1),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -50,
                          right: 10,
                          bottom: -100,
                          child: Container(
                            width: 250,
                            height: 250,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.tealAccent.withOpacity(0.3),
                            ),
                          ),
                        ),
                        // Content
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Welcome Section
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 5),
                                      Text(
                                        "Welcome Back 👋,",
                                        style: TextStyle(
                                          fontFamily: 'OpenSans',
                                          fontSize: 10.0,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        user.fullName,
                                        style: TextStyle(
                                          fontFamily: 'OpenSans',
                                          fontSize: 16.0,
                                          fontWeight: FontWeight.normal,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          Navigator.pushNamed(context,
                                              NotificationPage.routeName);
                                        },
                                        icon: badges.Badge(
                                          badgeContent: Text(
                                            unreadCount > 0
                                                ? unreadCount.toString()
                                                : '',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12),
                                          ),
                                          showBadge: unreadCount > 0,
                                          badgeStyle: badges.BadgeStyle(
                                            badgeColor: Colors.red,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 4.0, vertical: 4.0),
                                          ),
                                          child: const Icon(
                                              Iconsax.notification5,
                                              color: Colors.white,
                                              size: 22),
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      GestureDetector(
                                        onTap: () => openDrawer(context, user),
                                        child: CircleAvatar(
                                          radius: 22,
                                          backgroundImage: _avatarImage != null
                                              ? AssetImage(_avatarImage!)
                                              : null,
                                          // backgroundColor: Colors.white,
                                          child: _avatarImage == null
                                              ? const Icon(
                                                  Icons.person,
                                                  color: Colors.black,
                                                  size: 25,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Carousel Section
                            CarouselSlider(
                              options: CarouselOptions(
                                height: 220.0,
                                autoPlay: true,
                                enlargeCenterPage: true,
                                aspectRatio: 1.0,
                                enableInfiniteScroll: true,
                                autoPlayInterval: const Duration(seconds: 3),
                                autoPlayAnimationDuration:
                                    const Duration(milliseconds: 1000),
                                autoPlayCurve: Curves.fastOutSlowIn,
                                pauseAutoPlayOnTouch: true,
                                viewportFraction: 0.9,
                              ),
                              items: imagePaths.map((path) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return Container(
                                      width: MediaQuery.of(context).size.width,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 5.0),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                        border: Border.all(
                                          color: Colors.white, // Border color
                                          width: 0.5, // Border width
                                        ),

                                        // boxShadow: [
                                        //   BoxShadow(
                                        //     color: Colors.black
                                        //         .withOpacity(0.3), // Shadow color
                                        //     offset: const Offset(
                                        //         0, 4), // Offset of shadow
                                        //     blurRadius: 8.0, // Blur radius
                                        //   ),
                                        // ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                        child: Image.asset(
                                          path,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            if (showFeelingSelection)
                              FeelingSelection(
                                onSelectionDone: () {
                                  showFeelingSelection = false;
                                  (context as Element).markNeedsBuild();
                                },
                              ),
                            const SizedBox(height: 0),
                          ],
                        ),
                      ],
                    ),
                  ),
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
                          // Disease Categories Section
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 23.0),
                            child: Text(
                              'Disease categories',
                              style: TextStyle(
                                fontFamily: 'OpenSans',
                                fontSize: 18.0,
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Heart Attack
                              Column(
                                children: [
                                  Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) =>
                                              const CustomBottomDialog1(),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Image.asset(
                                          'assets/icons/heart_colored_outlined.png',
                                          width: 30,
                                          height: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Heart Attack',
                                    style: TextStyle(
                                      fontFamily: 'OpenSans',
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              // Diabetes
                              Column(
                                children: [
                                  Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) =>
                                              const CustomBottomDialog2(),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Image.asset(
                                          'assets/icons/blood_colored_outlined.png',
                                          width: 30,
                                          height: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Diabetes',
                                    style: TextStyle(
                                      fontFamily: 'OpenSans',
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              // Lung Cancer
                              Column(
                                children: [
                                  Card(
                                    color: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) =>
                                              const CustomBottomDialog3(),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Image.asset(
                                          'assets/icons/lungs_colored_outlined.png',
                                          width: 30,
                                          height: 30,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Lung Cancer',
                                    style: TextStyle(
                                      fontFamily: 'OpenSans',
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.normal,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 50),
                          Center(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.teal.shade200,
                                    Colors.teal.shade600,
                                    Colors.teal.shade800,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  final bottomBarState =
                                      context.findAncestorStateOfType<
                                          BottomBarState>();
                                  if (bottomBarState != null) {
                                    bottomBarState.updatePage(1);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 15, horizontal: 30),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Start Prediction',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Icon(
                                        Icons.chevron_right,
                                        color: Colors.white,
                                        size: 25,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: PhysicalModel(
                              color: Colors.white,
                              elevation: 1,
                              borderRadius: BorderRadius.circular(12),
                              shadowColor: Colors.black,
                              child: Material(
                                color:
                                    Colors.transparent, // Enables ripple effect
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    final bottomBarState =
                                        context.findAncestorStateOfType<
                                            BottomBarState>();
                                    if (bottomBarState != null) {
                                      bottomBarState.updatePage(2);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10.0),
                                              child: Text(
                                                'Your Recent Reports',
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
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 20.0),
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
                                              horizontal: 10.0),
                                          child: Text(
                                            'Last 3 reports',
                                            style: TextStyle(
                                              fontFamily: 'OpenSans',
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.normal,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 15),
                                        // Cardio Report Section
                                        if (isLoading)
                                          CardLoading(
                                            height: 100,
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(12)),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4.0, vertical: 4.0),
                                          )
                                        else if (cardioReport != null)
                                          CardioPredictionCard(
                                            userName: cardioReport!['userName'],
                                            updatedCardioData: cardioReport![
                                                'updatedCardioData'],
                                          )
                                        else
                                          const CardioPredictionCard(
                                            userName: '',
                                            updatedCardioData: {},
                                          ),
                                        const SizedBox(height: 15),

                                        // Dia Report Section
                                        if (isLoading)
                                          CardLoading(
                                            height: 100,
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(12)),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4.0, vertical: 4.0),
                                          )
                                        else if (diaReport != null)
                                          DiaPredictionCard(
                                            userName: diaReport!['userName'],
                                            updatedDiaData:
                                                diaReport!['updatedDiaData'],
                                          )
                                        else
                                          const DiaPredictionCard(
                                            userName: '',
                                            updatedDiaData: {},
                                          ),
                                        const SizedBox(height: 15),

                                        // Lung Report Section
                                        if (isLoading)
                                          CardLoading(
                                            height: 100,
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(12)),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4.0, vertical: 4.0),
                                          )
                                        else if (lungReport != null)
                                          LungPredictionCard(
                                            userName: lungReport!['userName'],
                                            updatedLungData:
                                                lungReport!['updatedLungData'],
                                          )
                                        else
                                          const LungPredictionCard(
                                            userName: '',
                                            updatedLungData: {},
                                          ),
                                        const SizedBox(height: 15),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.extended(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => const ChatbotWindow(),
                    );
                  },
                  label: const Text(
                    'Chat',
                    style: TextStyle(
                      fontFamily: 'OpenSans',
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  icon: const Icon(Icons.chat_sharp, color: Colors.white),
                  backgroundColor: Colors.teal),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomBottomDialog1 extends StatelessWidget {
  const CustomBottomDialog1({super.key});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.8, // Covers half of the screen
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(25.0), // Curved top edges
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Heart Attack',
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
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.close,
                              size: 20.0,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        '(Risk prediction)',
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 12.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    // const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        'Cardiovascular diseases (CVDs), including heart attacks, strokes, and hypertension, are major global causes of death linked to poor lifestyle choices like unhealthy diets, smoking, and inactivity. Prevention requires a healthy lifestyle, regular exercise, and medical check-ups.',
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 16.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Image.asset(
                      "assets/images/heartpump.gif",
                      height: 100,
                      width: 100,
                    ),

                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomBottomDialog2 extends StatelessWidget {
  const CustomBottomDialog2({super.key});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.8, // Covers half of the screen
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(25.0), // Curved top edges
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Diabetes',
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
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.close,
                              size: 20.0,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        '(Risk prediction)',
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 12.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    // const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        "Diabetes is a chronic condition that occurs when the body either doesn't produce enough insulin or cannot effectively use the insulin it produces. Our diabetes prediction leverages Machine Learning to analyze user-provided data such as age, BMI, glucose levels, blood pressure, etc. and calculates the likelihood of developing diabetes. This empowers users to take preventive measures, seek medical advice.",
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 16.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Image.asset(
                      "assets/images/diabetestest.gif",
                      height: 120,
                      width: 120,
                    ),

                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomBottomDialog3 extends StatelessWidget {
  const CustomBottomDialog3({super.key});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.8,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(25.0), // Curved top edges
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: Text(
                            'Lung Cancer',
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
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.close,
                              size: 20.0,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        '(Risk prediction)',
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 12.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    // const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: const Text(
                        "Lung cancer is a serious condition characterized by uncontrolled cell growth in the lungs, often linked to smoking or genetic factors. Our lung cancer prediction leverages Machine Learning to analyze user-provided data such as age, smoking history, etc. and calculates the likelihood of developing lung cancer. This helps users identify risks early and seek medical advice promptly.",
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontSize: 16.0,
                          fontWeight: FontWeight.normal,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    Image.asset(
                      "assets/images/lungspump.gif",
                      height: 120,
                      width: 120,
                    ),

                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FeelingSelection extends StatefulWidget {
  final VoidCallback onSelectionDone;

  const FeelingSelection({super.key, required this.onSelectionDone});

  @override
  _FeelingSelectionState createState() => _FeelingSelectionState();
}

class _FeelingSelectionState extends State<FeelingSelection> {
  int _selectedFeelingIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadSelectedFeeling();
  }

  void _loadSelectedFeeling() async {
    final prefs = await SharedPreferences.getInstance();
    final lastShownDate = prefs.getString('lastShownDate');
    final now = DateTime.now();

    if (lastShownDate != null && DateTime.parse(lastShownDate).day == now.day) {
      setState(() {
        _selectedFeelingIndex = prefs.getInt('selectedFeelingIndex') ?? -1;
      });
    } else {
      await prefs.setString('lastShownDate', now.toIso8601String());
      setState(() {
        _selectedFeelingIndex = -1;
      });
    }
  }

  void _saveSelectedFeeling(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedFeelingIndex', index);
    await prefs.setString('lastShownDate', DateTime.now().toIso8601String());

    setState(() {
      _selectedFeelingIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final feelings = [
      {'icon': Icons.sentiment_very_satisfied, 'label': 'Happy'},
      {'icon': Icons.sentiment_satisfied, 'label': 'Normal'},
      {'icon': Icons.sentiment_neutral, 'label': 'Neutral'},
      {'icon': Icons.sentiment_dissatisfied, 'label': 'Sad'},
      {'icon': Icons.sentiment_very_dissatisfied, 'label': 'Awful'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(feelings.length, (index) {
              return GestureDetector(
                onTap: () {
                  _saveSelectedFeeling(index);
                },
                child: Column(
                  children: [
                    Icon(
                      feelings[index]['icon'] as IconData,
                      size: 30,
                      color: _selectedFeelingIndex == index
                          ? Colors.teal.shade700
                          : Colors.grey,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      feelings[index]['label'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        color: _selectedFeelingIndex == index
                            ? Colors.teal.shade700
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
