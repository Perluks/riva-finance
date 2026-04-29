import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/supabase_client.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/transaction_repository.dart';
import 'transaction_parser.dart';

class ChatMessageModel {
  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime createdAt;

  const ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) {
    return ChatMessageModel(
      id: map['id'] as String,
      role: map['role'] as String,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class ChatState {
  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(const ChatState()) {
    _loadHistory();
  }

  final _uuid = const Uuid();
  final _catRepo = CategoryRepository();
  final _txRepo = TransactionRepository();

  Future<void> _loadHistory() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        state = state.copyWith(isLoading: false);
        return;
      }
      final data = await supabase
          .from('chat_messages')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true)
          .limit(50);

      final messages = (data as List)
          .map((e) => ChatMessageModel.fromMap(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(messages: messages, isLoading: false);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erro ao carregar histórico. Verifique sua conexão.',
      );
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> sendMessage(String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || state.isSending) return;

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      state = state.copyWith(error: 'Usuário não autenticado. Reinicie o app.');
      return;
    }

    state = state.copyWith(isSending: true, clearError: true);

    final optimisticUserMsg = ChatMessageModel(
      id: _uuid.v4(),
      role: 'user',
      content: trimmed,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(messages: [...state.messages, optimisticUserMsg]);

    try {
      await supabase.from('chat_messages').insert({
        'user_id': userId,
        'role': 'user',
        'content': trimmed,
      });

      final parsed = parseTransaction(trimmed);
      final String reply;

      if (parsed == null) {
        reply = 'Não identifiquei um valor. Tente: "gastei 35 reais no almoço".';
      } else {
        final categoryId = await _catRepo.getCategoryId(parsed.categoryName);
        await _txRepo.insert(
          userId: userId,
          amount: parsed.amount,
          description: trimmed,
          categoryId: categoryId,
          date: parsed.date.toIso8601String().split('T').first,
        );
        reply = '✓ ${formatCurrency(parsed.amount)} em ${parsed.categoryName} registrado.';
      }

      await supabase.from('chat_messages').insert({
        'user_id': userId,
        'role': 'assistant',
        'content': reply,
      });

      final assistantMsg = ChatMessageModel(
        id: _uuid.v4(),
        role: 'assistant',
        content: reply,
        createdAt: DateTime.now(),
      );
      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isSending: false,
      );
    } catch (_) {
      state = state.copyWith(
        messages: state.messages
            .where((m) => m.id != optimisticUserMsg.id)
            .toList(),
        isSending: false,
        error: 'Falha ao salvar. Verifique sua conexão.',
      );
    }
  }
}

final chatProvider =
    StateNotifierProvider<ChatNotifier, ChatState>((_) => ChatNotifier());
