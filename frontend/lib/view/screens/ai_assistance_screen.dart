import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/core/constants/app_color.dart';
import 'package:google_fonts/google_fonts.dart';

class AIAssistanceScreen extends StatefulWidget {
  const AIAssistanceScreen({super.key});

  @override
  State<AIAssistanceScreen> createState() => _AIAssistanceScreenState();
}

class _AIAssistanceScreenState extends State<AIAssistanceScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<Map<String, String>> _messages = [
    {
      "role": "ai",
      "text":
          "Hello! I am the SpotFinder AI assistant. How can I help you find the ideal coworking space today?",
    },
  ];

  // Quick action chips suggested to the user
  final List<String> _suggestions = [
    "What is the nearest space?",
    "What are the average prices?",
    "How do I book a space?",
    "Are there 24/7 open spaces?",
    "Do you offer meeting rooms?",
    "I am looking for a quiet place",
    "What are the payment methods?",
    "Where to find good coffee?",
    "How to cancel a reservation?",
    "How to become a partner?",
  ];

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

  void _sendMessage([String? predefinedText]) {
    final text = predefinedText ?? _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _messageController.clear();
    });
    
    _scrollToBottom();

    // Simulate AI thinking and contextual response
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _messages.add({
            "role": "ai",
            "text": _generateAIResponse(text.toLowerCase()),
          });
        });
        _scrollToBottom();
      }
    });
  }

  // Simple hardcoded NLP for demonstration based on the app's context
  String _generateAIResponse(String input) {
    if (input.contains("nearest") || input.contains("close") || input.contains("proche")) {
      return "Based on your current location, the nearest space is 'Level 1' (about 0.8 km away). It offers a very affordable rate of 6 DT/hr and is ideal for startups!";
    } 
    else if (input.contains("price") || input.contains("rate") || input.contains("cost") || input.contains("average")) {
      return "The prices of our partner spaces generally vary between 4 DT/hr (like 'The Green Box') and 10 DT/hr for premium offices (like 'Regus Workspace'). The average is around 5 to 6 DT/hr.";
    } 
    else if (input.contains("book") || input.contains("reservation") || input.contains("réserver")) {
      return "To book, navigate to the 'Explore Spaces' tab, choose a space you like, then click on the 'Book Now' button. You can then choose the date and time!";
    }
    else if (input.contains("24") || input.contains("night") || input.contains("late") || input.contains("open")) {
      return "Yes, absolutely! Spaces like 'Westeria Hub' are open 24/7. Perfect for students or freelancers who like to work late at night.";
    }
    else if (input.contains("meeting") || input.contains("room") || input.contains("salle")) {
      return "Yes, several spaces offer private meeting rooms equipped with projectors and whiteboards. I recommend '111-CoThink' or 'Ideal Coworking' for your team meetings.";
    }
    else if (input.contains("quiet") || input.contains("silent") || input.contains("calme")) {
      return "If you need maximum concentration, I highly recommend 'Jasmine Hall' or 'The Green Box' which have strict silence zones (Quiet Zones).";
    } 
    else if (input.contains("payment") || input.contains("pay") || input.contains("card")) {
      return "Payments are very flexible. You can pay on-site at the coworking space reception, or use online payment via credit card or mobile payment (D17, Flouci).";
    }
    else if (input.contains("coffee") || input.contains("food") || input.contains("café")) {
      return "Almost all of our partners offer a coffee corner! But if you are looking for the best integrated coffee spaces for your breaks, 'Cogite' and 'COSER Space' are very popular.";
    }
    else if (input.contains("cancel") || input.contains("cancellation")) {
      return "Yes, you can cancel a reservation for free up to 24 hours in advance. Simply go to the home page in the 'Your Reservations' section.";
    }
    else if (input.contains("partner") || input.contains("manager") || input.contains("add")) {
      return "Do you own a space? Great! To become a partner, simply create a new account on SpotFinder and select the 'Manager' role. You can then add and manage your spaces.";
    }
    else if (input.contains("number") || input.contains("contact") || input.contains("phone")) {
      return "You can contact the managers directly from the page of each space. For general SpotFinder support, call +216 22 33 44 55.";
    } 
    else if (input.contains("wifi") || input.contains("internet")) {
      return "Don't worry, 100% of our partner spaces (like 'Cogite' or '111-CoThink') offer high-speed WiFi connection (Fiber Optic) included in the hourly rate.";
    }
    else {
      return "That's an excellent question! I am still in the learning phase, but I can easily inform you about prices, meeting rooms, booking, or amenities. Feel free to click on one of the suggested questions!";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.getBackgroundDecoration(),
      child: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColor.buttonSecondaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'SpotFinder AI',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            
            // ── Chat Messages ──
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final isUser = message["role"] == "user";
                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: isUser
                            ? const LinearGradient(
                                colors: [
                                  AppColor.buttonPrimaryColor,
                                  AppColor.buttonSecondaryColor,
                                ],
                              )
                            : null,
                        color: isUser ? null : AppColor.inputFillColor,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(20),
                          topRight: const Radius.circular(20),
                          bottomLeft: Radius.circular(isUser ? 20 : 0),
                          bottomRight: Radius.circular(isUser ? 0 : 20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Text(
                        message["text"]!,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // ── Suggestions Chips ──
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ActionChip(
                    backgroundColor: AppColor.buttonPrimaryColor.withOpacity(0.2),
                    side: BorderSide(color: AppColor.buttonPrimaryColor.withOpacity(0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    label: Text(
                      _suggestions[index],
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                    onPressed: () => _sendMessage(_suggestions[index]),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── Input Field ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColor.inputFillColor,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 20),
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: "Ask AI...",
                          hintStyle: GoogleFonts.poppins(color: Colors.white54, fontSize: 14),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColor.buttonPrimaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
                        onPressed: () => _sendMessage(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80), // Padding for bottom nav bar
          ],
        ),
      ),
    );
  }
}
