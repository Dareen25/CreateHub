
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:createhub/config/base_state/base_state.dart';
import 'package:createhub/features/chatbot/models/message.dart';

// TO DO  Connect getReply to ChatbotRepository

class ChatbotCubit extends Cubit<BaseState<List<Message>>> {
  ChatbotCubit(this.getReply)
      : super(const BaseState(data: []));

  final Future<Message> Function(String) getReply;

  // Send a message and wait for the bot response.
  Future<void> sendMessage(String text) async {
    text = text.trim();

    if (text.isEmpty || state.isLoading == true) {
      return;
    }

    final messages = List<Message>.of(state.data ?? []);

    messages.add(
      Message(
        content: text,
        isUser: true,
      ),
    );

    emit(BaseState(
      data: messages,
      isLoading: true,
    ));

    try {
      final reply = await getReply(text);

      if (isClosed) return;

      emit(BaseState(
        data: [...messages, reply],
      ));
    } catch (e) {
      if (isClosed) return;

      emit(BaseState(
        data: messages,
        errorMessage: e.toString(),
      ));
    }
  }
}
