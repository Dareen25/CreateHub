import 'package:createhub/features/chatbot/data/repositories/chatbot_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/chatbot/models/message.dart';
import 'package:flutter/foundation.dart';

// cubit manages the chatbot messages, loading state, and errors
// steps:
// 1-add the user message to the current messages
// 2-show the loading state
// 3-call the repository to get the bot response
// 4-add the bot response and recommended products
// 5-handle errors if the request fails

// BaseState holds the data, loading state, and error message.

class ChatbotCubit extends Cubit<BaseState<List<Message>>> {
  ChatbotCubit(this.repository) : super(const BaseState(data: []));

  final ChatbotRepository repository;

  // this method sends a user message to the repository and updates the state with the bot response
  Future<void> sendMessage(String text) async {
    text = text.trim();

    if (text.isEmpty || state.isLoading == true) {
      return;
    }

    //copy the current messages to a new list and add the user message
    //if the user message is empty use empty list
    final messages = List<Message>.of(state.data ?? []);

    messages.add(Message(content: text, isUser: true));

    emit(BaseState(data: messages, isLoading: true));

    try {
      final reply = await repository.getReply(text);

      if (isClosed) return;

      emit(BaseState(data: [...messages, reply], isLoading: false));
    } catch (e, stackTrace) {

      // Print the error for debugging.
      debugPrint('Chatbot Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (isClosed) return;

      emit(
        BaseState(data: messages, isLoading: false, errorMessage: e.toString()),
      );
    }
  }
}