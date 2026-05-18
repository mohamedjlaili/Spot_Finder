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
          "Bonjour ! Je suis l'assistant IA de SpotFinder. Comment puis-je vous aider à trouver l'espace de coworking idéal aujourd'hui ?",
    },
  ];

  // Quick action chips suggested to the user
  final List<String> _suggestions = [
    "Quel est l'espace le plus proche ?",
    "Quels sont les prix en moyenne ?",
    "Comment réserver un espace ?",
    "Y a-t-il des espaces ouverts 24/7 ?",
    "Proposez-vous des salles de réunion ?",
    "Je cherche un endroit calme",
    "Quels sont les moyens de paiement ?",
    "Où trouver du bon café ?",
    "Comment annuler une réservation ?",
    "Comment devenir partenaire ?",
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
    if (input.contains("proche") || input.contains("près") || input.contains("nearest")) {
      return "D'après votre position actuelle, l'espace le plus proche est 'Level 1' (à environ 0.8 km). Il propose un tarif très abordable de 6 DT/hr et est idéal pour les startups !";
    } 
    else if (input.contains("prix") || input.contains("tarif") || input.contains("coûte") || input.contains("moyenne")) {
      return "Les prix de nos espaces partenaires varient généralement entre 4 DT/hr (comme 'The Green Box') et 10 DT/hr pour les bureaux premium (comme 'Regus Workspace'). La moyenne est autour de 5 à 6 DT/hr.";
    } 
    else if (input.contains("réserver") || input.contains("réservation") || input.contains("book")) {
      return "Pour réserver, naviguez vers l'onglet 'Explore Spaces', choisissez un espace qui vous plaît, puis cliquez sur le bouton 'Réserver'. Vous pourrez alors choisir la date et l'heure !";
    }
    else if (input.contains("24") || input.contains("nuit") || input.contains("tard") || input.contains("ouvert")) {
      return "Oui, absolument ! Des espaces comme 'Westeria Hub' sont ouverts 24h/24 et 7j/7. Parfait pour les étudiants ou les freelances qui aiment travailler tard la nuit.";
    }
    else if (input.contains("réunion") || input.contains("meeting") || input.contains("salle")) {
      return "Oui, plusieurs espaces proposent des salles de réunion privées équipées de projecteurs et de tableaux blancs. Je vous recommande '111-CoThink' ou 'Ideal Coworking' pour vos réunions d'équipe.";
    }
    else if (input.contains("calme") || input.contains("quiet") || input.contains("silence")) {
      return "Si vous avez besoin d'une concentration maximale, je vous recommande vivement 'Jasmine Hall' ou 'The Green Box' qui disposent de zones de silence strictes (Quiet Zones).";
    } 
    else if (input.contains("paiement") || input.contains("payer") || input.contains("carte")) {
      return "Les paiements sont très flexibles. Vous pouvez payer sur place à l'accueil de l'espace de coworking, ou utiliser le paiement en ligne via Carte Bancaire ou mobile payment (D17, Flouci).";
    }
    else if (input.contains("café") || input.contains("manger") || input.contains("coffee")) {
      return "Presque tous nos partenaires proposent un coin café ! Mais si vous cherchez les meilleurs espaces café intégrés pour vos pauses, 'Cogite' et 'COSER Space' sont très populaires.";
    }
    else if (input.contains("annuler") || input.contains("annulation")) {
      return "Oui, vous pouvez annuler gratuitement une réservation jusqu'à 24h à l'avance. Allez simplement sur la page d'accueil dans la section 'Vos Réservations'.";
    }
    else if (input.contains("partenaire") || input.contains("manager") || input.contains("ajouter")) {
      return "Vous possédez un espace ? Génial ! Pour devenir partenaire, il suffit de créer un nouveau compte sur SpotFinder et de sélectionner le rôle 'Manager'. Vous pourrez ensuite ajouter et gérer vos espaces.";
    }
    else if (input.contains("numéro") || input.contains("contact") || input.contains("téléphone")) {
      return "Vous pouvez contacter les gestionnaires directement depuis la page de chaque espace. Pour le support général SpotFinder, appelez le +216 22 33 44 55.";
    } 
    else if (input.contains("wifi") || input.contains("internet")) {
      return "Ne vous inquiétez pas, 100% de nos espaces partenaires (comme 'Cogite' ou '111-CoThink') offrent une connexion WiFi Haut Débit (Fibre Optique) incluse dans le prix horaire.";
    }
    else {
      return "C'est une excellente question ! Je suis encore en phase d'apprentissage, mais je peux parfaitement vous renseigner sur les prix, les salles de réunion, la réservation ou les commodités. N'hésitez pas à cliquer sur l'une des questions suggérées !";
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
                          hintText: "Demandez à l'IA...",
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
