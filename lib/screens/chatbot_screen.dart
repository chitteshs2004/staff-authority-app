import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    // Welcome message
    _addBotMessage(
      'Hello! 👋 I\'m your Student Guidance Assistant. I can help you with:\n\n'
      '📚 Academic queries\n'
      '🔗 Associative coordination\n'
      '📖 Library services\n'
      '🔬 Lab facilities\n'
      '🎯 Placement & career guidance\n'
      '🏢 Facilities & maintenance\n'
      '📝 Issue reporting guidance\n'
      '👥 Staff contact information\n\n'
      'How can I assist you today?',
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addBotMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSubmit(String text) {
    if (text.trim().isEmpty) return;

    _addUserMessage(text);
    _messageController.clear();

    // Simulate bot response after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      final response = _generateResponse(text.toLowerCase());
      _addBotMessage(response);
    });
  }

  String _generateResponse(String userMessage) {
    // Academic queries
    if (userMessage.contains('academic') ||
        userMessage.contains('study') ||
        userMessage.contains('exam') ||
        userMessage.contains('course')) {
      return '📚 For academic assistance, you can:\n\n'
          '• Contact Dr. A. Tamilarasi (Academic Advisor)\n'
          '• Email: detamil@kongu.ac.in\n'
          '• Phone: 9443742212\n'
          '• Department: MCA\n\n'
          'Or submit an issue report through the "Report Issue" button on the home screen.';
    }

    // Placement queries
    if (userMessage.contains('placement') ||
        userMessage.contains('job') ||
        userMessage.contains('career') ||
        userMessage.contains('internship')) {
      return '🎯 For placement and career guidance:\n\n'
          '• Contact Dr. L. Rahunathan (Placement & Training Coordinator)\n'
          '• Email: rahunathan@kongu.ac.in\n'
          '• Phone: 9095296777\n'
          '• Department: MCA\n\n'
          'You can also report placement-related queries through the issue reporting system.';
    }

    // Lab queries
    if (userMessage.contains('lab') ||
        userMessage.contains('laboratory') ||
        userMessage.contains('experiment')) {
      return '🔬 For lab-related queries:\n\n'
          '• Contact Dr. S. Hemalatha (Lab in Charge)\n'
          '• Email: hemalatha@kongu.ac.in\n'
          '• Phone: 9786266777\n'
          '• Department: MCA\n\n'
          'Report any lab issues or equipment problems through our issue reporting system.';
    }

    // Library queries
    if (userMessage.contains('library') ||
        userMessage.contains('book') ||
        userMessage.contains('reading')) {
      return '📖 For library services:\n\n'
          '• Contact Dr. P. Vijayakumar (Library in Charge)\n'
          '• Email: vijayakumar@kongu.ac.in\n'
          '• Phone: 9865668009\n'
          '• Department: MCA\n\n'
          'Library hours, book requests, and study space queries can be handled here.';
    }

    // Associative Coordinator queries
    if (userMessage.contains('associative') ||
        userMessage.contains('coordinator') ||
        userMessage.contains('association')) {
      return '🔗 For association and coordination matters:\n\n'
          '• Contact Dr. M. Pyingkodi (Association Coordinator)\n'
          '• Email: pyingkodi@kongu.ac.in\n'
          '• Phone: 9943114104\n'
          '• Department: MCA\n\n'
          'Handle student association matters, events coordination, and related queries.';
    }

    // Facilities queries
    if (userMessage.contains('facilities') ||
        userMessage.contains('building') ||
        userMessage.contains('maintenance') ||
        userMessage.contains('room')) {
      return '🏢 For facilities and maintenance:\n\n'
          '• Contact Dr. M. Jagadeesan (Facilities Coordinator)\n'
          '• Email: jagadeesan@kongu.edu\n'
          '• Phone: 9965079892\n'
          '• Department: MCA\n\n'
          'Report infrastructure issues, maintenance requests, or facility problems.';
    }

    // How to report issue
    if (userMessage.contains('report') ||
        userMessage.contains('issue') ||
        userMessage.contains('problem') ||
        userMessage.contains('complaint')) {
      return '📝 To report an issue:\n\n'
          '1. Click "Report Issue" button on home screen\n'
          '2. Select the appropriate staff member\n'
          '3. Fill in the issue details\n'
          '4. Set priority level\n'
          '5. Submit your report\n\n'
          'You\'ll receive a confirmation and the staff member will be notified.';
    }

    // Staff/contact info
    if (userMessage.contains('staff') ||
        userMessage.contains('contact') ||
        userMessage.contains('who') ||
        userMessage.contains('email')) {
      return '👥 Our available staff members:\n\n'
          '📚 Academic - Dr. A. Tamilarasi\n'
          '   📧 detamil@kongu.ac.in | 📞 9443742212\n\n'
          '🔗 Associative Coordinator - Dr. M. Pyingkodi\n'
          '   📧 pyingkodi@kongu.ac.in | 📞 9943114104\n\n'
          '📖 Library Services - Dr. P. Vijayakumar\n'
          '   📧 vijayakumar@kongu.ac.in | 📞 9865668009\n\n'
          '🔬 Lab - Dr. S. Hemalatha\n'
          '   📧 hemalatha@kongu.ac.in | 📞 9786266777\n\n'
          '🎯 Placement - Dr. L. Rahunathan\n'
          '   📧 rahunathan@kongu.ac.in | 📞 9095296777\n\n'
          '🏢 Facilities - Dr. M. Jagadeesan\n'
          '   📧 jagadeesan@kongu.edu | 📞 9965079892\n\n'
          'Use "Select Staff" for more details!';
    }

    // Help/guide
    if (userMessage.contains('help') ||
        userMessage.contains('guide') ||
        userMessage.contains('how')) {
      return '💡 I can help you with:\n\n'
          '1. Finding the right staff member for your query\n'
          '2. Understanding the issue reporting process\n'
          '3. Getting contact information\n'
          '4. Department-specific guidance\n'
          '5. Campus facilities information\n\n'
          'Just ask me about:\n'
          '📚 Academic • 🔗 Associative Coordinator\n'
          '📖 Library • 🔬 Lab\n'
          '🎯 Placement • 🏢 Facilities';
    }

    // Greetings
    if (userMessage.contains('hi') ||
        userMessage.contains('hello') ||
        userMessage.contains('hey')) {
      return '👋 Hello! How can I assist you today?\n\n'
          'You can ask me about:\n'
          '• Academic queries\n'
          '• Associative coordination\n'
          '• Library services\n'
          '• Lab facilities\n'
          '• Placement assistance\n'
          '• Facilities & maintenance\n'
          '• Staff contacts\n'
          '• How to report issues';
    }

    // Thank you
    if (userMessage.contains('thank') || userMessage.contains('thanks')) {
      return '😊 You\'re welcome! Feel free to ask if you need any more help.\n\n'
          'Have a great day!';
    }

    // Default response
    return '🤔 I\'m here to help with student guidance!\n\n'
        'Try asking about:\n'
        '• Academic support\n'
        '• Associative coordination\n'
        '• Library services\n'
        '• Lab facilities\n'
        '• Placement & careers\n'
        '• Facilities & maintenance\n'
        '• Staff contacts\n'
        '• How to report issues\n\n'
        'Or type "help" for more options.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.chat_bubble, size: 24),
            SizedBox(width: 8),
            Text('Student Guidance Bot'),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Column(
          children: [
            // Messages list
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return _buildMessageBubble(message);
                },
              ),
            ),

            // Input area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: _handleSubmit,
                        textInputAction: TextInputAction.send,
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          _handleSubmit(_messageController.text);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              backgroundColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              child: Icon(
                Icons.smart_toy,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              child: Icon(
                Icons.person,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  final String text;
  final bool isUser;
  final DateTime timestamp;
}
