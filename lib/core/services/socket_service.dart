import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/api_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// WebSocket service for real-time communication
/// Handles group chat, typing indicators, and AI fact-checking
class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentUserId;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Stream controllers for real-time events
  final _messageController = StreamController<GroupMessage>.broadcast();
  final _typingController = StreamController<TypingEvent>.broadcast();
  final _connectionController = StreamController<SocketConnectionState>.broadcast();

  // Getters for streams
  Stream<GroupMessage> get messageStream => _messageController.stream;
  Stream<TypingEvent> get typingStream => _typingController.stream;
  Stream<SocketConnectionState> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;
  String? get currentUserId => _currentUserId;

  /// Initialize and connect to WebSocket server
  Future<void> connect() async {
    if (_isConnected && _socket != null) {
      debugPrint('[SocketService] Already connected');
      return;
    }

    try {
      // Get access token
      final token = await _storage.read(key: ApiConstants.accessTokenKey);
      if (token == null) {
        debugPrint('[SocketService] No access token found');
        return;
      }

      debugPrint('[SocketService] Connecting to ${ApiConstants.wsUrl}/groups');

      // Create socket connection
      _socket = IO.io(
        '${ApiConstants.wsUrl}/groups',
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .setExtraHeaders({'Authorization': 'Bearer $token'})
            .enableAutoConnect()
            .enableReconnection()
            .setReconnectionAttempts(5)
            .setReconnectionDelay(1000)
            .build(),
      );

      // Setup event listeners
      _setupEventListeners();

      // Connect
      _socket!.connect();
    } catch (e) {
      debugPrint('[SocketService] Connection error: $e');
      _connectionController.add(SocketConnectionState.error);
    }
  }

  /// Setup all socket event listeners
  void _setupEventListeners() {
    if (_socket == null) return;

    // Connection events
    _socket!.onConnect((_) {
      debugPrint('[SocketService] Connected');
      _isConnected = true;
      _connectionController.add(SocketConnectionState.connected);
    });

    _socket!.onDisconnect((_) {
      debugPrint('[SocketService] Disconnected');
      _isConnected = false;
      _connectionController.add(SocketConnectionState.disconnected);
    });

    _socket!.onConnectError((error) {
      debugPrint('[SocketService] Connection error: $error');
      _connectionController.add(SocketConnectionState.error);
    });

    _socket!.onError((error) {
      debugPrint('[SocketService] Socket error: $error');
    });

    _socket!.onReconnect((_) {
      debugPrint('[SocketService] Reconnected');
      _connectionController.add(SocketConnectionState.connected);
    });

    _socket!.onReconnectAttempt((attempt) {
      debugPrint('[SocketService] Reconnection attempt: $attempt');
      _connectionController.add(SocketConnectionState.reconnecting);
    });

    // Message events
    _socket!.on('message', (data) {
      debugPrint('[SocketService] Received message: $data');
      try {
        final message = GroupMessage.fromJson(data);
        _messageController.add(message);
      } catch (e) {
        debugPrint('[SocketService] Error parsing message: $e');
      }
    });

    // Typing events
    _socket!.on('userTyping', (data) {
      debugPrint('[SocketService] User typing: $data');
      try {
        final event = TypingEvent.fromJson(data);
        _typingController.add(event);
      } catch (e) {
        debugPrint('[SocketService] Error parsing typing event: $e');
      }
    });
  }

  /// Join a group chat room
  void joinRoom(String groupId) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot join room: not connected');
      return;
    }

    debugPrint('[SocketService] Joining room: $groupId');
    _socket!.emit('joinRoom', {'groupId': groupId});
  }

  /// Leave a group chat room
  void leaveRoom(String groupId) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot leave room: not connected');
      return;
    }

    debugPrint('[SocketService] Leaving room: $groupId');
    _socket!.emit('leaveRoom', {'groupId': groupId});
  }

  /// Send a message to a group
  void sendMessage({
    required String groupId,
    required String text,
    String? questionId,
  }) {
    if (!_isConnected || _socket == null) {
      debugPrint('[SocketService] Cannot send message: not connected');
      throw Exception('Not connected to server');
    }

    debugPrint('[SocketService] Sending message to $groupId');
    _socket!.emit('sendMessage', {
      'groupId': groupId,
      'text': text,
      if (questionId != null) 'questionId': questionId,
    });
  }

  /// Send typing indicator
  void sendTyping(String groupId) {
    if (!_isConnected || _socket == null) return;

    _socket!.emit('typing', {'groupId': groupId});
  }

  /// Disconnect from WebSocket server
  void disconnect() {
    if (_socket != null) {
      debugPrint('[SocketService] Disconnecting');
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      _connectionController.add(SocketConnectionState.disconnected);
    }
  }

  /// Dispose all resources
  void dispose() {
    disconnect();
    _messageController.close();
    _typingController.close();
    _connectionController.close();
  }
}

/// Socket connection state enum
enum SocketConnectionState {
  connected,
  disconnected,
  reconnecting,
  error,
}

/// Group message model
class GroupMessage {
  final String id;
  final String groupId;
  final MessageSender sender;
  final String content;
  final String type; // TEXT, QUESTION_CARD, AI_FACT_CHECK
  final DateTime createdAt;
  final String? replyTo;

  GroupMessage({
    required this.id,
    required this.groupId,
    required this.sender,
    required this.content,
    required this.type,
    required this.createdAt,
    this.replyTo,
  });

  factory GroupMessage.fromJson(Map<String, dynamic> json) {
    return GroupMessage(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      sender: MessageSender.fromJson(json['sender']),
      content: json['content'] as String,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      replyTo: json['replyTo'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'sender': sender.toJson(),
      'content': content,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      if (replyTo != null) 'replyTo': replyTo,
    };
  }

  bool get isAiMessage => sender.id == 'system';
  bool get isQuestionCard => type == 'QUESTION_CARD';
  bool get isFactCheck => type == 'AI_FACT_CHECK';
}

/// Message sender model
class MessageSender {
  final String id;
  final String name;
  final String? avatarUrl;

  MessageSender({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    return MessageSender(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}

/// Typing event model
class TypingEvent {
  final String userId;

  TypingEvent({required this.userId});

  factory TypingEvent.fromJson(Map<String, dynamic> json) {
    return TypingEvent(
      userId: json['userId'] as String,
    );
  }
}
