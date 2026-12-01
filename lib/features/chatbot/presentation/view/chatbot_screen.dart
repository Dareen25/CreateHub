
import 'package:createhub/features/chatbot/presentation/widgets/message_bubble_widget.dart';
import 'package:createhub/features/chatbot/presentation/widgets/message_input_widget.dart';
import 'package:flutter/material.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/features/chatbot/models/message.dart';

// TODO: Connect to ChatbotCubit.
// TODO: Connect to Gemini.
// TODO: Load real recommended products.
// TODO: Add localization.
// TODO: Connect navigation during integration.

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // Temporary messages.
  List<Message> messages = [
    const Message(
      content: 'Ahlan! Looking for art supplies, a beginner DIY kit, '
          'or a handmade gift in Egypt? Ask me anything.',
      isUser: false,
    ),
  ];

  // Send a message.
  void sendMessage() {
    final text = controller.text.trim();

    if (text.isEmpty) {
      return;
    }

    setState(() {
      messages.add(
        Message(
          content: text,
          isUser: true,
        ),
      );

      // Temporary bot response.
      messages.add(
        const Message(
          content: 'Sure! I can help you with that.',
          isUser: false,
        ),
      );
    });

    controller.clear();
    scrollToBottom();
  }

  // Scroll to the last message.
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark
            ? AppColors.primary
            : AppColors.white,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: IconButton.outlined(
            onPressed: () {
              Navigator.maybePop(context);
            },
            icon: const BackButtonIcon(),
            iconSize: 20,
            style: IconButton.styleFrom(
              side: BorderSide(
                color: isDark
                    ? AppColors.neutral800
                    : AppColors.cardBorder,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: isDark
                  ? AppColors.neutral800
                  : AppColors.lavender,
              child: Icon(
                Icons.smart_toy_outlined,
                color: isDark
                    ? AppColors.lavender
                    : AppColors.primary,
                size: 20,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CreateHub AI',
                    style: getBoldStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurface,
                      fontSize: FontSize.s16,
                    ),
                  ),
                  Text(
                    'Creative & Order Assistant',
                    style: getRegularStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurfaceVariant,
                      fontSize: FontSize.s11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Chat messages.
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return MessageBubbleWidget(
                    message: messages[index],
                  );
                },
              ),
            ),

            // Suggested questions.
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  buildSuggestion('Gift ideas under EGP 500'),
                  buildSuggestion('Track my last order'),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Message input.
            MessageInputWidget(
              controller: controller,
              onSend: sendMessage,
            ),
          ],
        ),
      ),
    );
  }

  // Reusable suggested question.
  Widget buildSuggestion(String text) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ActionChip(
        label: Text(text),
        backgroundColor: isDark
            ? AppColors.primary
            : AppColors.white,
        side: BorderSide(
          color: isDark
              ? AppColors.neutral800
              : AppColors.cardBorder,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: getRegularStyle(
          fontFamily: FontConstants.balooThambi2,
          color: colors.onSurface,
          fontSize: FontSize.s11,
        ),
        onPressed: () {
          controller.text = text;
          sendMessage();
        },
      ),
    );
  }
}
