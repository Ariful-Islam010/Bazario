import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../auth/providers/auth_provider.dart';
import '../models/chat_model.dart';

final chatConversationsProvider =
    StateNotifierProvider<ChatConversationsNotifier, List<ChatConversation>>(
  (ref) => ChatConversationsNotifier(ref),
);

final unreadChatCountProvider = Provider<int>((ref) {
  final convs = ref.watch(chatConversationsProvider);
  return convs.fold<int>(0, (sum, c) => sum + c.unreadCount);
});

class ChatConversationsNotifier extends StateNotifier<List<ChatConversation>> {
  final Ref _ref;

  ChatConversationsNotifier(this._ref) : super([]) {
    loadConversations();
  }

  Future<void> loadConversations() async {
    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        final res = await client
            .from('conversations')
            .select()
            .or('customer_id.eq.${user.id},seller_id.eq.${user.id}')
            .order('last_message_time', ascending: false);
        if (res.isNotEmpty) {
          final dbConvs = res.map((c) => ChatConversation(
            id: c['id'] as String,
            name: (c['seller_name'] as String?)?.isNotEmpty == true
                ? c['seller_name'] as String
                : 'সেলার',
            avatarUrl: c['avatar_url'] as String? ?? '',
            lastMessage: c['last_message'] as String? ?? '',
            lastMessageTime: DateTime.tryParse(c['last_message_time'] as String? ?? '') ?? DateTime.now(),
            unreadCount: 0,
            isOnline: true,
            role: 'seller',
          )).toList();

          state = dbConvs;
        } else {
          state = [];
        }
      } catch (_) {
        state = [];
      }
    } else {
      state = [];
    }
  }

  String getOrCreateConversationForSeller({
    required String sellerId,
    required String sellerName,
    String? avatarUrl,
  }) {
    final existingIndex = state.indexWhere(
      (c) => c.id == 'conv-$sellerId' || c.name.toLowerCase() == sellerName.toLowerCase(),
    );
    if (existingIndex != -1) {
      return state[existingIndex].id;
    }
    final newConvId = 'conv-$sellerId';
    final newConv = ChatConversation(
      id: newConvId,
      name: sellerName,
      avatarUrl: avatarUrl ?? '',
      lastMessage: 'কথোপকথন শুরু হয়েছে',
      lastMessageTime: DateTime.now(),
      unreadCount: 0,
      isOnline: true,
      role: 'seller',
    );
    state = [newConv, ...state];
    return newConvId;
  }

  void updateLastMessage(String conversationId, String message) {
    final index = state.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      state = state.map((c) {
        if (c.id == conversationId) {
          return c.copyWith(
            lastMessage: message,
            lastMessageTime: DateTime.now(),
            unreadCount: 0,
          );
        }
        return c;
      }).toList();
    } else {
      final newConv = ChatConversation(
        id: conversationId,
        name: conversationId == 'conv-1' ? 'Bazario কাস্টমার কেয়ার' : 'সেলার',
        avatarUrl: '',
        lastMessage: message,
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        isOnline: true,
        role: conversationId == 'conv-1' ? 'support' : 'seller',
      );
      state = [newConv, ...state];
    }
  }
}

// Messages for a specific conversation
final chatMessagesProvider = StateNotifierProvider.family<
    ChatMessagesNotifier, List<ChatMessage>, String>(
  (ref, conversationId) => ChatMessagesNotifier(conversationId, ref),
);

class ChatMessagesNotifier extends StateNotifier<List<ChatMessage>> {
  final String conversationId;
  final Ref ref;
  RealtimeChannel? _subscription;

  ChatMessagesNotifier(this.conversationId, this.ref) : super([]) {
    _loadMessages();
    _subscribeRealtime();
  }

  void _subscribeRealtime() {
    try {
      final client = ref.read(supabaseClientProvider);
      _subscription = client
          .channel('public:messages:$conversationId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'messages',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'conversation_id',
              value: conversationId,
            ),
            callback: (payload) {
              final newRow = payload.newRecord;
              final user = ref.read(currentUserProvider);
              if (newRow.isNotEmpty) {
                final newId = newRow['id'] as String? ?? '';
                if (!state.any((m) => m.id == newId)) {
                  final msg = ChatMessage(
                    id: newId,
                    senderId: newRow['sender_id'] as String? ?? '',
                    text: newRow['text'] as String? ?? '',
                    imageUrl: newRow['image_url'] as String?,
                    timestamp: DateTime.tryParse(
                            newRow['created_at'] as String? ?? '') ??
                        DateTime.now(),
                    isMe: (newRow['sender_id'] == user?.id),
                  );
                  state = [...state, msg];
                }
              }
            },
          )
          .subscribe();
    } catch (e) {
      debugPrint('Realtime chat subscription note: $e');
    }
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = ref.read(supabaseClientProvider);
        final res = await client
            .from('messages')
            .select()
            .eq('conversation_id', conversationId)
            .order('created_at');
        if (res.isNotEmpty) {
          state = res.map((m) => ChatMessage(
            id: m['id'] as String,
            senderId: m['sender_id'] as String,
            text: m['text'] as String? ?? '',
            imageUrl: m['image_url'] as String?,
            timestamp: DateTime.tryParse(m['created_at'] as String? ?? '') ?? DateTime.now(),
            isMe: (m['sender_id'] == user.id),
          )).toList();
          return;
        }
      } catch (e) {
        debugPrint('Load messages note: $e');
      }
    }
    state = [];
  }

  Future<void> sendMessage(String text, {String? imageUrl}) async {
    if (text.trim().isEmpty && (imageUrl == null || imageUrl.isEmpty)) return;
    final user = ref.read(currentUserProvider);
    final msgId = 'msg-${DateTime.now().millisecondsSinceEpoch}';
    final senderId = user?.id ?? 'me';

    final newMessage = ChatMessage(
      id: msgId,
      senderId: senderId,
      text: text.trim(),
      imageUrl: imageUrl,
      timestamp: DateTime.now(),
      isMe: true,
    );

    state = [...state, newMessage];
    final displayMsg = imageUrl != null && imageUrl.isNotEmpty
        ? (text.trim().isNotEmpty ? 'ছবি: $text' : 'ছবি')
        : text.trim();
    ref
        .read(chatConversationsProvider.notifier)
        .updateLastMessage(conversationId, displayMsg);

    // Persist to Supabase if user is logged in
    if (user != null) {
      try {
        final client = ref.read(supabaseClientProvider);
        // Ensure conversation exists in DB
        await client.from('conversations').upsert({
          'id': conversationId,
          'customer_id': user.id,
          'last_message': displayMsg,
          'last_message_time': DateTime.now().toIso8601String(),
        });

        // Insert message
        await client.from('messages').insert({
          'id': msgId,
          'conversation_id': conversationId,
          'sender_id': user.id,
          'text': text.trim(),
          'image_url': imageUrl ?? '',
          'is_me': true,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('SendMessage remote sync note: $e');
      }
    }
  }
}
