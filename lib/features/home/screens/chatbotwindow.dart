// // // import 'package:flutter/material.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'dart:convert';
// // // import 'package:cureo/features/test/services/test_service.dart';

// // // class ChatbotWindow extends StatefulWidget {
// // //   const ChatbotWindow({super.key});

// // //   @override
// // //   _ChatbotWindowState createState() => _ChatbotWindowState();
// // // }

// // // class _ChatbotWindowState extends State<ChatbotWindow> {
// // //   final TestService testService = TestService();
// // //   final TextEditingController _chatController = TextEditingController();
// // //   List<Map<String, dynamic>> _messages = [];
// // //   bool _isSending = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadChatHistory();
// // //   }

// // //   Future<void> _loadChatHistory() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     final historyString = prefs.getString('chatbot_history');
// // //     if (historyString != null) {
// // //       setState(() {
// // //         _messages = List<Map<String, dynamic>>.from(json.decode(historyString));
// // //       });
// // //     }
// // //   }

// // //   Future<void> _saveChatHistory() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     await prefs.setString('chatbot_history', json.encode(_messages));
// // //   }

// // //   void _sendMessage() async {
// // //     final input = _chatController.text.trim();
// // //     if (input.isEmpty) return;

// // //     setState(() {
// // //       _messages.add({'role': 'user', 'message': input});
// // //       _chatController.clear();
// // //       _isSending = true;
// // //     });

// // //     await _saveChatHistory();

// // //     try {
// // //       final response = await testService.getChatbotResponse(
// // //         context: context,
// // //         message: input,
// // //       );

// // //       setState(() {
// // //         _messages.add({
// // //           'role': 'bot',
// // //           'message': _cleanMessage(response?['reply'] ?? "No response")
// // //         });
// // //       });
// // //     } catch (e) {
// // //       setState(() {
// // //         _messages.add({'role': 'bot', 'message': 'Error: ${e.toString()}'});
// // //       });
// // //     } finally {
// // //       _isSending = false;
// // //       await _saveChatHistory();
// // //     }
// // //   }

// // //   String _cleanMessage(String message) {
// // //     return message
// // //         .replaceAll('**', '')     
// // //         .replaceAll('* ', '- ')   
// // //         .replaceAll('*', '')     
// // //         .replaceAll('–', '-');    
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _chatController.dispose();
// // //     super.dispose();
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return AlertDialog(
// // //       contentPadding: EdgeInsets.zero,
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// // //       content: SizedBox(
// // //         width: MediaQuery.of(context).size.width * 0.9,
// // //         height: MediaQuery.of(context).size.height * 0.7,
// // //         child: Column(
// // //           children: [
// // //             Container(
// // //               padding: const EdgeInsets.all(12),
// // //               decoration: BoxDecoration(
// // //                 color: Colors.teal.shade300,
// // //                 borderRadius:
// // //                     const BorderRadius.vertical(top: Radius.circular(20)),
// // //               ),
// // //               child: const Center(
// // //                 child: Text(
// // //                   'Cureo Chatbot',
// // //                   style: TextStyle(fontFamily: 'OpenSans',fontWeight: FontWeight.bold, fontSize: 18,color: Colors.white),
// // //                 ),
// // //               ),
// // //             ),
// // //             Expanded(
// // //               child: ListView.builder(
// // //                 padding: const EdgeInsets.all(10),
// // //                 itemCount: _messages.length,
// // //                 itemBuilder: (context, index) {
// // //                   final msg = _messages[index];
// // //                   final isUser = msg['role'] == 'user';
// // //                   return Align(
// // //                     alignment:
// // //                         isUser ? Alignment.centerRight : Alignment.centerLeft,
// // //                     child: Container(
// // //                       margin: const EdgeInsets.symmetric(vertical: 4),
// // //                       padding: const EdgeInsets.all(10),
// // //                       constraints: BoxConstraints(
// // //                         maxWidth: MediaQuery.of(context).size.width * 0.7,
// // //                       ),
// // //                       decoration: BoxDecoration(
// // //                         color: isUser
// // //                             ? Colors.teal.shade200
// // //                             : Colors.grey.shade300,
// // //                         borderRadius: BorderRadius.circular(12),
// // //                       ),
// // //                       child: Text(
// // //                         msg['message'],
// // //                         style: const TextStyle(fontSize: 14),
// // //                       ),
// // //                     ),
// // //                   );
// // //                 },
// // //               ),
// // //             ),
// // //             Padding(
// // //               padding: const EdgeInsets.all(10),
// // //               child: Row(
// // //                 children: [
// // //                   Expanded(
// // //                     child: TextField(
// // //                       controller: _chatController,
// // //                       decoration: InputDecoration(
// // //                         hintText: 'Type your message...',
// // //                         contentPadding:
// // //                             const EdgeInsets.symmetric(horizontal: 16),
// // //                         border: OutlineInputBorder(
// // //                           borderRadius: BorderRadius.circular(20),
// // //                         ),
// // //                       ),
// // //                       onSubmitted: (_) => _sendMessage(),
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 10),
// // //                   IconButton(
// // //                     onPressed: _isSending ? null : _sendMessage,
// // //                     icon: Icon(
// // //                       Icons.send,
// // //                       color: _isSending ? Colors.grey : Colors.teal,
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             )
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'dart:convert';
// // import 'package:cureo/features/test/services/test_service.dart';

// // class ChatbotWindow extends StatefulWidget {
// //   const ChatbotWindow({super.key});

// //   @override
// //   _ChatbotWindowState createState() => _ChatbotWindowState();
// // }

// // class _ChatbotWindowState extends State<ChatbotWindow> {
// //   final TestService testService = TestService();
// //   final TextEditingController _chatController = TextEditingController();
// //   List<Map<String, dynamic>> _messages = [];
// //   bool _isSending = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadChatHistory();
// //   }

// //   Future<void> _loadChatHistory() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final historyString = prefs.getString('chatbot_history');
// //     if (historyString != null) {
// //       setState(() {
// //         _messages = List<Map<String, dynamic>>.from(json.decode(historyString));
// //       });
// //     }
// //   }

// //   Future<void> _saveChatHistory() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     await prefs.setString('chatbot_history', json.encode(_messages));
// //   }

// //   Future<void> _clearChatHistory() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     await prefs.remove('chatbot_history');
// //     setState(() {
// //       _messages.clear();
// //     });
// //   }

// //   void _sendMessage() async {
// //     final input = _chatController.text.trim();
// //     if (input.isEmpty) return;

// //     setState(() {
// //       _messages.add({'role': 'user', 'message': input});
// //       _chatController.clear();
// //       _isSending = true;
// //     });

// //     await _saveChatHistory();

// //     try {
// //       final response = await testService.getChatbotResponse(
// //         context: context,
// //         message: input,
// //       );

// //       setState(() {
// //         _messages.add({
// //           'role': 'bot',
// //           'message': _cleanMessage(response?['reply'] ?? "No response")
// //         });
// //       });
// //     } catch (e) {
// //       setState(() {
// //         _messages.add({'role': 'bot', 'message': 'Error: ${e.toString()}'});
// //       });
// //     } finally {
// //       _isSending = false;
// //       await _saveChatHistory();
// //     }
// //   }

// //   String _cleanMessage(String message) {
// //     return message
// //         .replaceAll('**', '')
// //         .replaceAll('* ', '- ')
// //         .replaceAll('*', '')
// //         .replaceAll('–', '-');
// //   }

// //   @override
// //   void dispose() {
// //     _chatController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return AlertDialog(
// //       contentPadding: EdgeInsets.zero,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
// //       content: SizedBox(
// //         width: MediaQuery.of(context).size.width * 0.9,
// //         height: MediaQuery.of(context).size.height * 0.7,
// //         child: Column(
// //           children: [
// //             Container(
// //               padding: const EdgeInsets.all(12),
// //               decoration: BoxDecoration(
// //                 color: Colors.teal.shade300,
// //                 borderRadius:
// //                     const BorderRadius.vertical(top: Radius.circular(20)),
// //               ),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   const Text(
// //                     '  Cureo Chatbot',
// //                     style: TextStyle(
// //                       fontFamily: 'OpenSans',
// //                       fontWeight: FontWeight.bold,
// //                       fontSize: 18,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                   TextButton.icon(
// //                     onPressed: _clearChatHistory,
// //                     icon: const Icon(Icons.delete_outline, color: Colors.white, size: 18),
// //                     label: const Text(
// //                       '',
// //                       style: TextStyle(color: Colors.white),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //             Expanded(
// //               child: ListView.builder(
// //                 padding: const EdgeInsets.all(10),
// //                 itemCount: _messages.length,
// //                 itemBuilder: (context, index) {
// //                   final msg = _messages[index];
// //                   final isUser = msg['role'] == 'user';
// //                   return Align(
// //                     alignment:
// //                         isUser ? Alignment.centerRight : Alignment.centerLeft,
// //                     child: Container(
// //                       margin: const EdgeInsets.symmetric(vertical: 4),
// //                       padding: const EdgeInsets.all(10),
// //                       constraints: BoxConstraints(
// //                         maxWidth: MediaQuery.of(context).size.width * 0.7,
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: isUser
// //                             ? Colors.teal.shade200
// //                             : Colors.grey.shade300,
// //                         borderRadius: BorderRadius.circular(12),
// //                       ),
// //                       child: Text(
// //                         msg['message'],
// //                         style: const TextStyle(fontSize: 14),
// //                       ),
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),
// //             Padding(
// //               padding: const EdgeInsets.all(10),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: TextField(
// //                       controller: _chatController,
// //                       decoration: InputDecoration(
// //                         hintText: 'Type your message...',
// //                         contentPadding:
// //                             const EdgeInsets.symmetric(horizontal: 16),
// //                         border: OutlineInputBorder(
// //                           borderRadius: BorderRadius.circular(20),
// //                         ),
// //                       ),
// //                       onSubmitted: (_) => _sendMessage(),
// //                     ),
// //                   ),
// //                   const SizedBox(width: 10),
// //                   IconButton(
// //                     onPressed: _isSending ? null : _sendMessage,
// //                     icon: Icon(
// //                       Icons.send,
// //                       color: _isSending ? Colors.grey : Colors.teal,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';
// import 'package:cureo/features/test/services/test_service.dart';

// class ChatbotWindow extends StatefulWidget {
//   const ChatbotWindow({super.key});

//   @override
//   _ChatbotWindowState createState() => _ChatbotWindowState();
// }

// class _ChatbotWindowState extends State<ChatbotWindow>
//     with SingleTickerProviderStateMixin {
//   final TestService testService = TestService();
//   final TextEditingController _chatController = TextEditingController();
//   List<Map<String, dynamic>> _messages = [];
//   bool _isSending = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadChatHistory();
//   }

//   Future<void> _loadChatHistory() async {
//     final prefs = await SharedPreferences.getInstance();
//     final historyString = prefs.getString('chatbot_history');
//     if (historyString != null) {
//       setState(() {
//         _messages = List<Map<String, dynamic>>.from(json.decode(historyString));
//       });
//     }
//   }

//   Future<void> _saveChatHistory() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('chatbot_history', json.encode(_messages));
//   }

//   Future<void> _clearChatHistory() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('chatbot_history');
//     setState(() {
//       _messages.clear();
//     });
//   }

//   void _sendMessage() async {
//     final input = _chatController.text.trim();
//     if (input.isEmpty) return;

//     setState(() {
//       _messages.add({'role': 'user', 'message': input});
//       _chatController.clear();
//       _isSending = true;
//       _messages.add({'role': 'bot', 'loading': true});
//     });

//     await _saveChatHistory();

//     try {
//       final response = await testService.getChatbotResponse(
//         context: context,
//         message: input,
//       );

//       setState(() {
//         _messages.removeWhere((msg) => msg['loading'] == true);
//         _messages.add({
//           'role': 'bot',
//           'message': _cleanMessage(response?['reply'] ?? "No response"),
//         });
//       });
//     } catch (e) {
//       setState(() {
//         _messages.removeWhere((msg) => msg['loading'] == true);
//         _messages.add({'role': 'bot', 'message': 'Error: ${e.toString()}'});
//       });
//     } finally {
//       _isSending = false;
//       await _saveChatHistory();
//     }
//   }

//   String _cleanMessage(String message) {
//     return message
//         .replaceAll('**', '')
//         .replaceAll('* ', '- ')
//         .replaceAll('*', '')
//         .replaceAll('–', '-');
//   }

//   @override
//   void dispose() {
//     _chatController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       contentPadding: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       content: SizedBox(
//         width: MediaQuery.of(context).size.width * 0.9,
//         height: MediaQuery.of(context).size.height * 0.7,
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.teal.shade300,
//                 borderRadius:
//                     const BorderRadius.vertical(top: Radius.circular(20)),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text(
//                     '  Cureo Chatbot',
//                     style: TextStyle(
//                       fontFamily: 'OpenSans',
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                       color: Colors.white,
//                     ),
//                   ),
//                   TextButton.icon(
//                     onPressed: _clearChatHistory,
//                     icon: const Icon(Icons.delete_outline,
//                         color: Colors.white, size: 18),
//                     label: const Text(
//                       '',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: ListView.builder(
//                 padding: const EdgeInsets.all(10),
//                 itemCount: _messages.length,
//                 itemBuilder: (context, index) {
//                   final msg = _messages[index];
//                   final isUser = msg['role'] == 'user';

//                   if (msg['loading'] == true) {
//                     return Align(
//                       alignment: Alignment.centerLeft,
//                       child: Container(
//                         margin: const EdgeInsets.symmetric(vertical: 4),
//                         padding: const EdgeInsets.all(10),
//                         constraints: BoxConstraints(
//                           maxWidth: MediaQuery.of(context).size.width * 0.7,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade300,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const LoadingDots(),
//                       ),
//                     );
//                   }

//                   return Align(
//                     alignment:
//                         isUser ? Alignment.centerRight : Alignment.centerLeft,
//                     child: Container(
//                       margin: const EdgeInsets.symmetric(vertical: 4),
//                       padding: const EdgeInsets.all(10),
//                       constraints: BoxConstraints(
//                         maxWidth: MediaQuery.of(context).size.width * 0.7,
//                       ),
//                       decoration: BoxDecoration(
//                         color: isUser
//                             ? Colors.teal.shade200
//                             : Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         msg['message'],
//                         style: const TextStyle(fontSize: 14),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(10),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _chatController,
//                       decoration: InputDecoration(
//                         hintText: 'Type your message...',
//                         contentPadding:
//                             const EdgeInsets.symmetric(horizontal: 16),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                       ),
//                       onSubmitted: (_) => _sendMessage(),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   IconButton(
//                     onPressed: _isSending ? null : _sendMessage,
//                     icon: Icon(
//                       Icons.send,
//                       color: _isSending ? Colors.grey : Colors.teal,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

// class LoadingDots extends StatefulWidget {
//   const LoadingDots({super.key});

//   @override
//   _LoadingDotsState createState() => _LoadingDotsState();
// }

// class _LoadingDotsState extends State<LoadingDots>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<int> _dotsAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _controller =
//         AnimationController(duration: const Duration(seconds: 1), vsync: this)
//           ..repeat();
//     _dotsAnimation = StepTween(begin: 1, end: 3).animate(_controller);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _dotsAnimation,
//       builder: (context, child) {
//         final dots = '.' * _dotsAnimation.value;
//         return Text('Typing$dots', style: const TextStyle(fontSize: 14));
//       },
//     );
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:cureo/features/test/services/test_service.dart';

class ChatbotWindow extends StatefulWidget {
  const ChatbotWindow({super.key});

  @override
  _ChatbotWindowState createState() => _ChatbotWindowState();
}

class _ChatbotWindowState extends State<ChatbotWindow>
    with SingleTickerProviderStateMixin {
  final TestService testService = TestService();
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadChatHistory().then((_) => _scrollToBottom());
  }

  Future<void> _loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyString = prefs.getString('chatbot_history');
    if (historyString != null) {
      setState(() {
        _messages = List<Map<String, dynamic>>.from(json.decode(historyString));
      });
    }
  }

  Future<void> _saveChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chatbot_history', json.encode(_messages));
  }

  Future<void> _clearChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chatbot_history');
    setState(() {
      _messages.clear();
    });
    _scrollToBottom();
  }

  void _sendMessage() async {
    final input = _chatController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'message': input});
      _chatController.clear();
      _isSending = true;
      _messages.add({'role': 'bot', 'loading': true});
    });
    _scrollToBottom();
    await _saveChatHistory();

    try {
      final response = await testService.getChatbotResponse(
        context: context,
        message: input,
      );

      setState(() {
        _messages.removeWhere((msg) => msg['loading'] == true);
        _messages.add({
          'role': 'bot',
          'message': _cleanMessage(response?['reply'] ?? "No response"),
        });
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.removeWhere((msg) => msg['loading'] == true);
        _messages.add({'role': 'bot', 'message': 'Error: ${e.toString()}'});
      });
      _scrollToBottom();
    } finally {
      _isSending = false;
      await _saveChatHistory();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _cleanMessage(String message) {
    return message
        .replaceAll('**', '')
        .replaceAll('* ', '- ')
        .replaceAll('*', '')
        .replaceAll('–', '-');
  }

  @override
  void dispose() {
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.shade300,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '  Cureo Chatbot',
                    style: TextStyle(
                      fontFamily: 'OpenSans',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _clearChatHistory,
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.white, size: 18),
                    label: const Text(
                      '',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(10),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';

                  if (msg['loading'] == true) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const LoadingDots(),
                      ),
                    );
                  }

                  return Align(
                    alignment:
                        isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Colors.teal.shade200
                            : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg['message'],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: _isSending ? null : _sendMessage,
                    icon: Icon(
                      Icons.send,
                      color: _isSending ? Colors.grey : Colors.teal,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  _LoadingDotsState createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _dotsAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(duration: const Duration(seconds: 1), vsync: this)
          ..repeat();
    _dotsAnimation = StepTween(begin: 1, end: 3).animate(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dotsAnimation,
      builder: (context, child) {
        final dots = '.' * _dotsAnimation.value;
        return Text('Typing$dots', style: const TextStyle(fontSize: 14));
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
