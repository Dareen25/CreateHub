
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/constants/font_manager.dart';
import 'package:createhub/core/constants/style_manager.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/chatbot/models/message.dart';
import 'package:createhub/features/chatbot/presentation/cubit/chatbot_cubit.dart';
import 'package:createhub/features/chatbot/presentation/widgets/message_bubble_widget.dart';
import 'package:createhub/features/chatbot/presentation/widgets/message_input_widget.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

// Connect to Gemini through ChatbotRepository.
// Load real recommended products.
// Connect navigation during integration.

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // Send a message.
  void sendMessage() {
    final text = controller.text.trim();
    final cubit = context.read<ChatbotCubit>();

    if (text.isEmpty || cubit.state.isLoading == true) {
      return;
    }

    controller.clear();
    cubit.sendMessage(text);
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
    final l10n = AppLocalizations.of(context)!;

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
                    l10n.chatbotTitle,
                    style: getBoldStyle(
                      fontFamily: FontConstants.balooThambi2,
                      color: colors.onSurface,
                      fontSize: FontSize.s16,
                    ),
                  ),
                  Text(
                    l10n.chatbotSubtitle,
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
        child: BlocConsumer<
            ChatbotCubit,
            BaseState<List<Message>>>(
          listener: (context, state) {
            scrollToBottom();
          },

          builder: (context, state) {
            final isLoading = state.isLoading == true;

            // Welcome message and conversation.
            final messages = [
              Message(
                content: l10n.chatbotWelcome,
                isUser: false,
              ),
              ...state.data ?? <Message>[],
            ];

            return Column(
              children: [
                // Chat messages.
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (var message in messages)
                        MessageBubbleWidget(
                          message: message,
                        ),

                      // Typing indicator.
                      if (isLoading)
                        buildTypingIndicator(),

                      // Error message.
                      if (state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(
                            l10n.chatbotError,
                            style: TextStyle(
                              color: colors.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Suggested questions.
                SizedBox(
                  height: 45,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    children: [
                      buildSuggestion(
                        l10n.chatbotGiftSuggestion,
                        isLoading,
                      ),
                      buildSuggestion(
                        l10n.chatbotOrderSuggestion,
                        isLoading,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Message input.
                MessageInputWidget(
                  controller: controller,
                  onSend: sendMessage,
                  isLoading: isLoading,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Suggested question.
  Widget buildSuggestion(String text, bool isLoading) {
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
        onPressed: isLoading
            ? null
            : () {
                controller.text = text;
                sendMessage();
              },
      ),
    );
  }

  // Display three dots while waiting for the response.
  Widget buildTypingIndicator() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        label: l10n.chatbotTyping,
        child: Container(
          padding: const EdgeInsets.all(10),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.primary
                : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark
                  ? AppColors.neutral800
                  : AppColors.cardBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < 3; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
