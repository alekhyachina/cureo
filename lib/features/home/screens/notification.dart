// import 'dart:convert';
// import 'package:cureo/common/widget/bottom_bar.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:cureo/providers/notification_provider.dart';

// class NotificationPage extends StatefulWidget {
//   const NotificationPage({super.key});
//   static const String routeName = '/notification';

//   @override
//   State<NotificationPage> createState() => NotificationPageState();
// }

// class NotificationPageState extends State<NotificationPage> {
//   @override
//   void initState() {
//     super.initState();
//     _loadNotificationsFromStorage();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<NotificationProvider>().markAllAsRead();
//     });
//   }

//   Future<void> _loadNotificationsFromStorage() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? savedNotifications = prefs.getString('notifications');
//     if (savedNotifications != null) {
//       final List<Map<String, dynamic>> loadedNotifications =
//           List<Map<String, dynamic>>.from(json.decode(savedNotifications));
//       // Load into provider
//       for (var notification in loadedNotifications) {
//         context.read<NotificationProvider>().addNotification(
//               notification['title'],
//               notification['description'],
//             );
//       }
//     }
//   }

//   Future<void> _saveNotificationsToStorage() async {
//     final prefs = await SharedPreferences.getInstance();
//     final notifications =
//         context.read<NotificationProvider>().notifications; // Get from provider
//     final String encodedNotifications = json.encode(notifications);
//     await prefs.setString('notifications', encodedNotifications);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final notificationProvider = context.watch<NotificationProvider>();
//     final notifications = notificationProvider.notifications;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Notifications"),
//         backgroundColor: Colors.teal,
//       ),
//       body: notifications.isEmpty
//           ? Center(
//               child: Text(
//                 "No notifications available",
//                 style: TextStyle(
//                   fontSize: 18,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//             )
//           : ListView.builder(
//               padding: const EdgeInsets.all(8.0),
//               itemCount: notifications.length,
//               itemBuilder: (context, index) {
//                 final notification = notifications[index];
//                 return Dismissible(
//                   key: Key(notification['title']! + index.toString()),
//                   direction: DismissDirection.endToStart,
//                   background: Container(
//                     color: Colors.red,
//                     alignment: Alignment.centerRight,
//                     padding: const EdgeInsets.only(right: 20),
//                     child: const Icon(Icons.delete, color: Colors.white),
//                   ),
//                   onDismissed: (direction) {
//                     notificationProvider.notifications.removeAt(index);
//                     _saveNotificationsToStorage(); // Save after removing
//                   },
//                   child: Card(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 2,
//                     margin: const EdgeInsets.symmetric(vertical: 8.0),
//                     child: ListTile(
//                       leading: notification['icon'] != null
//                           ? ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: Image.asset(
//                                 notification['icon']!,
//                                 width: 40,
//                                 height: 40,
//                                 fit: BoxFit.cover,
//                               ),
//                             )
//                           : const Icon(Icons.notifications, color: Colors.teal),
//                       title: Text(
//                         notification['title']!,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       subtitle: Text(notification['description'] ?? ''),
//                       onTap: () {
//                         Navigator.pop(context);
//                       },
//                     ),
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }

// //old working one
// import 'package:cureo/constants/utils.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:cureo/providers/notification_provider.dart';
// import 'package:cureo/features/test/services/test_service.dart';

// class NotificationPage extends StatefulWidget {
//   const NotificationPage({super.key});
//   static const String routeName = '/notification';

//   @override
//   State<NotificationPage> createState() => NotificationPageState();
// }

// class NotificationPageState extends State<NotificationPage> {
//   final TestService testService = TestService();
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<NotificationProvider>().markAllAsRead();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final notificationProvider = context.watch<NotificationProvider>();
//     final notifications = notificationProvider.notifications;

//     return Scaffold(
//       backgroundColor: const Color.fromARGB(252, 255, 255, 255),
//       appBar: AppBar(
//         title: const Text("Notifications"),
//         backgroundColor: Colors.white,
//       ),
//       body: notifications.isEmpty
//           ? Center(
//               child: Text(
//                 "No notifications available",
//                 style: TextStyle(
//                   fontSize: 18,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//             )
//           : ListView.builder(
//               padding: const EdgeInsets.all(8.0),
//               itemCount: notifications.length,
//               itemBuilder: (context, index) {
//                 final notification = notifications[index];
//                 return Dismissible(
//                   key: Key(notification['title']! + index.toString()),
//                   direction: DismissDirection.endToStart,
//                   background: Container(
//                     color: Colors.red,
//                     alignment: Alignment.centerRight,
//                     padding: const EdgeInsets.only(right: 20),
//                     child: const Icon(Icons.delete, color: Colors.white),
//                   ),
//                   onDismissed: (direction) {
//                     notificationProvider
//                         .removeNotification(index);
//                   },
//                   child: Card(
//                     color: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 1,
//                     margin: const EdgeInsets.symmetric(vertical: 8.0),
//                     child: ListTile(
//                       leading: notification['icon'] != null
//                           ? ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: Image.asset(
//                                 notification['icon']!,
//                                 width: 40,
//                                 height: 40,
//                                 fit: BoxFit.cover,
//                               ),
//                             )
//                           : const Icon(Icons.notifications, color: Colors.teal),
//                       title: Text(
//                         notification['title']!,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       subtitle: Text(
//                         notification['description'] ?? '',
//                         style: const TextStyle(
//                           fontSize: 12,
//                         ),
//                       ),
//                       onTap: () async {
//                         if (notification['description'] ==
//                             "Your latest cardiovascular analysis report is ready.") {
//                           await testService.viewCardioReport(
//                             context: context,
//                             reportId: notification['_id'] ?? '',
//                           );
//                         }
//                         else if (notification['description'] ==
//                             "Your latest diabetes analysis report is ready.") {
//                               await testService.viewDiaReport(
//                             context: context,
//                             reportId: notification['_id'] ?? '',
//                           );
//                             }
//                         else if (notification['description'] ==
//                             "Your latest lung cancer analysis report is ready.") {
//                               await testService.viewLungReport(
//                             context: context,
//                             reportId: notification['_id'] ?? '',
//                           );
//                             }
//                         else {
//                           showFailureSnackBar(context, "No Report Found");
//                         }
//                       },
//                     ),
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }

import 'package:cureo/constants/utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cureo/providers/notification_provider.dart';
import 'package:cureo/features/test/services/test_service.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});
  static const String routeName = '/notification';

  @override
  State<NotificationPage> createState() => NotificationPageState();
}

class NotificationPageState extends State<NotificationPage> {
  final TestService testService = TestService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().markAllAsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final notifications = notificationProvider.notifications;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.white,
        actions: [
          if (notifications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Clear All Notifications',
                onPressed: () {
                  _showClearAllConfirmation(context, notificationProvider);
                },
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                "No notifications available",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                final String? timestamp = notification['timestamp'];

                // Safely parse the timestamp or use the current time as a fallback
                final DateTime notificationTime = timestamp != null
                    ? DateTime.tryParse(timestamp) ?? DateTime.now()
                    : DateTime.now();

                final String relativeTime = timeago.format(notificationTime);

                return Card(
                  color: Colors.white.withOpacity(0.9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 1,
                  margin: const EdgeInsets.symmetric(vertical: 2.0),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _getNotificationIconPath(
                                  notification['description']) !=
                              null
                          ? Image.asset(
                              _getNotificationIconPath(
                                  notification['description'])!,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.notifications,
                              color: Colors.teal, size: 40),
                    ),
                    title: Text(
                      notification['title']!,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['description'] ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          relativeTime,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    onTap: () async {
                      if (notification['description'] ==
                          "Your latest cardiovascular analysis report is ready.") {
                        await testService.viewCardioReport(
                          context: context,
                          reportId: notification['_id'] ?? '',
                        );
                      } else if (notification['description'] ==
                          "Your latest diabetes analysis report is ready.") {
                        await testService.viewDiaReport(
                          context: context,
                          reportId: notification['_id'] ?? '',
                        );
                      } else if (notification['description'] ==
                          "Your latest lung cancer analysis report is ready.") {
                        await testService.viewLungReport(
                          context: context,
                          reportId: notification['_id'] ?? '',
                        );
                      } else {
                        showFailureSnackBar(context, "No Report Found");
                      }
                    },
                  ),
                );
              },
            ),
    );
  }

  /// Show confirmation dialog for clearing all notifications
  void _showClearAllConfirmation(
      BuildContext context, NotificationProvider notificationProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All Notifications'),
          content:
              const Text('Are you sure you want to clear all notifications?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Dismiss dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                notificationProvider.clearAllNotifications();
                Navigator.pop(context); // Dismiss dialog
              },
              child: const Text(
                'Clear All',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

String? _getNotificationIconPath(String? description) {
  if (description == null) {
    return null; // Use default icon
  }

  if (description.contains("cardiovascular analysis report")) {
    return 'assets/icons/heart_outlined.png';
  } else if (description.contains("diabetes analysis report")) {
    return 'assets/icons/blood_outlined.png';
  } else if (description.contains("lung cancer analysis report")) {
    return 'assets/icons/lungs_outlined.png';
  }

  return null; // No specific icon, fallback to default
}
