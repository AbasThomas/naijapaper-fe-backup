import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'socket_service.dart';

/// Socket service provider
final socketServiceProvider = Provider<SocketService>((ref) {
  final service = SocketService();
  
  // Dispose when provider is disposed
  ref.onDispose(() {
    service.dispose();
  });
  
  return service;
});

/// Connection state provider
final socketConnectionProvider = StreamProvider<SocketConnectionState>((ref) {
  final socketService = ref.watch(socketServiceProvider);
  return socketService.connectionStream;
});

/// Messages stream provider for a specific group
final groupMessagesStreamProvider = StreamProvider.family<GroupMessage, String>((ref, groupId) {
  final socketService = ref.watch(socketServiceProvider);
  return socketService.messageStream.where((message) => message.groupId == groupId);
});

/// Typing events stream provider for a specific group
final groupTypingStreamProvider = StreamProvider.family<TypingEvent, String>((ref, groupId) {
  final socketService = ref.watch(socketServiceProvider);
  return socketService.typingStream;
});

/// Connection status as a simple boolean
final isSocketConnectedProvider = Provider<bool>((ref) {
  final connectionState = ref.watch(socketConnectionProvider);
  return connectionState.when(
    data: (state) => state == SocketConnectionState.connected,
    loading: () => false,
    error: (_, __) => false,
  );
});
