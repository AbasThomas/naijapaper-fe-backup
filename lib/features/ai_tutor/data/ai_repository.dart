import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../domain/ai_chat.dart';
import '../domain/ai_message.dart';

// Repository provider
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository();
});

/// AiRepository — Handles AI Tutor operations with SSE streaming
class AiRepository {
  final DioClient _dioClient;

  AiRepository({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient.instance;

  /// Create a new AI chat session
  Future<AiChat> createChat({
    required String title,
    String? context,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.aiChats,
      data: {
        'title': title,
        if (context != null) 'context': context,
      },
    );

    return AiChat.fromJson(response.data);
  }

  /// Get all user's chat sessions
  Future<List<AiChat>> getChats({int limit = 20}) async {
    final response = await _dioClient.get(
      ApiConstants.aiChats,
      queryParameters: {'limit': limit},
    );

    return (response.data as List)
        .map((json) => AiChat.fromJson(json))
        .toList();
  }

  /// Get a specific chat session with messages
  Future<AiChat> getChat(String chatId) async {
    final response = await _dioClient.get('${ApiConstants.aiChats}/$chatId');
    return AiChat.fromJson(response.data);
  }

  /// Delete a chat session
  Future<void> deleteChat(String chatId) async {
    await _dioClient.delete('${ApiConstants.aiChats}/$chatId');
  }

  /// Send a message and stream the AI response using SSE
  /// 
  /// Returns a Stream<String> that emits chunks of the AI response as they arrive.
  /// The caller should accumulate these chunks to build the complete response.
  /// 
  /// Example usage:
  /// ```dart
  /// await for (final chunk in repository.sendMessageStream(chatId, message)) {
  ///   // Update UI with chunk
  ///   currentResponse += chunk;
  /// }
  /// ```
  Stream<String> sendMessageStream({
    required String chatId,
    required String message,
    String language = 'en',
  }) async* {
    try {
      final response = await _dioClient.dio.post(
        '${ApiConstants.aiChats}/$chatId/messages',
        data: {
          'message': message,
          'language': language,
        },
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
          },
        ),
      );

      // Parse SSE stream
      await for (final chunk in _parseSSEStream(response.data.stream)) {
        yield chunk;
      }
    } catch (e) {
      throw AiException('Failed to send message: $e');
    }
  }

  /// Parse Server-Sent Events (SSE) stream
  Stream<String> _parseSSEStream(Stream<List<int>> stream) async* {
    final buffer = StringBuffer();
    
    await for (final bytes in stream) {
      final text = utf8.decode(bytes);
      buffer.write(text);
      
      // Process complete lines
      final lines = buffer.toString().split('\n');
      buffer.clear();
      
      // Keep incomplete line in buffer
      if (!text.endsWith('\n')) {
        buffer.write(lines.last);
        lines.removeLast();
      }
      
      for (final line in lines) {
        if (line.isEmpty) continue;
        
        // SSE format: "data: {json}" or "data: [DONE]"
        if (line.startsWith('data: ')) {
          final data = line.substring(6).trim();
          
          // Check for stream end
          if (data == '[DONE]') {
            return;
          }
          
          try {
            // Parse JSON chunk
            final json = jsonDecode(data) as Map<String, dynamic>;
            final content = json['content'] as String?;
            
            if (content != null && content.isNotEmpty) {
              yield content;
            }
          } catch (e) {
            // If not JSON, yield raw data
            if (data.isNotEmpty) {
              yield data;
            }
          }
        }
      }
    }
  }

  /// Send a message without streaming (for simple requests)
  Future<AiMessage> sendMessage({
    required String chatId,
    required String message,
    String language = 'en',
  }) async {
    final response = await _dioClient.post(
      '${ApiConstants.aiChats}/$chatId/messages',
      data: {
        'message': message,
        'language': language,
        'stream': false,
      },
    );

    return AiMessage.fromJson(response.data);
  }

  /// Get AI explanation for a specific question
  Future<String> getQuestionExplanation({
    required String questionId,
    String? userAnswer,
    String language = 'en',
  }) async {
    final response = await _dioClient.post(
      '/ai/explain/$questionId',
      data: {
        if (userAnswer != null) 'userAnswer': userAnswer,
        'language': language,
      },
    );

    return response.data['explanation'] as String;
  }

  /// Get AI explanation with streaming
  Stream<String> getQuestionExplanationStream({
    required String questionId,
    String? userAnswer,
    String language = 'en',
  }) async* {
    try {
      final response = await _dioClient.dio.post(
        '/ai/explain/$questionId',
        data: {
          if (userAnswer != null) 'userAnswer': userAnswer,
          'language': language,
          'stream': true,
        },
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
          },
        ),
      );

      await for (final chunk in _parseSSEStream(response.data.stream)) {
        yield chunk;
      }
    } catch (e) {
      throw AiException('Failed to get explanation: $e');
    }
  }

  /// Generate flashcards from topics using AI
  Future<List<Map<String, dynamic>>> generateFlashcards({
    required List<String> topicIds,
    int count = 10,
  }) async {
    final response = await _dioClient.post(
      ApiConstants.aiFlashcardsGenerate,
      data: {
        'topicIds': topicIds,
        'count': count,
      },
    );

    return (response.data['flashcards'] as List)
        .map((json) => json as Map<String, dynamic>)
        .toList();
  }

  /// Check AI quota remaining
  Future<AiQuota> getAiQuota() async {
    final response = await _dioClient.get(ApiConstants.userAiQuota);
    return AiQuota.fromJson(response.data);
  }
}

// ─── Domain Models ────────────────────────────────────────────────────────

/// AI Quota information
class AiQuota {
  final int remaining;
  final int total;
  final DateTime? resetsAt;
  final bool isPremium;

  AiQuota({
    required this.remaining,
    required this.total,
    this.resetsAt,
    required this.isPremium,
  });

  factory AiQuota.fromJson(Map<String, dynamic> json) {
    return AiQuota(
      remaining: json['remaining'] as int,
      total: json['total'] as int,
      resetsAt: json['resetsAt'] != null
          ? DateTime.parse(json['resetsAt'] as String)
          : null,
      isPremium: json['isPremium'] as bool? ?? false,
    );
  }

  bool get hasQuota => remaining > 0 || isPremium;
  double get percentageUsed => total > 0 ? ((total - remaining) / total) * 100 : 0;
}

// ─── Exceptions ───────────────────────────────────────────────────────────

class AiException implements Exception {
  final String message;
  AiException(this.message);

  @override
  String toString() => message;
}
