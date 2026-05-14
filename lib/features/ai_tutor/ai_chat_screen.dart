import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
// import 'package:speech_to_text/speech_to_text.dart' as stt; // Temporarily disabled
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/api_constants.dart';

// Chat message model
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isStreaming;
  final String? subject; // Subject context for the message

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isStreaming = false,
    this.subject,
  });
}

// Chat provider
final chatMessagesProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>((ref) {
  return ChatNotifier();
});

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier() : super([]);

  void addMessage(ChatMessage message) {
    state = [...state, message];
  }

  void updateLastMessage(String text) {
    if (state.isEmpty) return;
    final messages = [...state];
    final lastMessage = messages.last;
    messages[messages.length - 1] = ChatMessage(
      id: lastMessage.id,
      text: text,
      isUser: lastMessage.isUser,
      timestamp: lastMessage.timestamp,
      isStreaming: true,
      subject: lastMessage.subject,
    );
    state = messages;
  }

  void finalizeLastMessage() {
    if (state.isEmpty) return;
    final messages = [...state];
    final lastMessage = messages.last;
    messages[messages.length - 1] = ChatMessage(
      id: lastMessage.id,
      text: lastMessage.text,
      isUser: lastMessage.isUser,
      timestamp: lastMessage.timestamp,
      isStreaming: false,
      subject: lastMessage.subject,
    );
    state = messages;
  }

  void clearMessages() {
    state = [];
  }
}

class AIChatScreen extends ConsumerStatefulWidget {
  final String? initialMessage;

  const AIChatScreen({super.key, this.initialMessage});

  @override
  ConsumerState<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends ConsumerState<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  // final stt.SpeechToText _speech = stt.SpeechToText(); // Temporarily disabled
  final FlutterTts _tts = FlutterTts();
  
  bool _isListening = false;
  bool _isSending = false;
  bool _voiceOutputEnabled = false;
  String _language = 'en'; // en or pidgin
  String? _currentSubject; // Current subject context
  StreamSubscription? _sseSubscription;

  @override
  void initState() {
    super.initState();
    // _initializeSpeech(); // Temporarily disabled
    _initializeTts();
    
    if (widget.initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messageController.text = widget.initialMessage!;
        _sendMessage();
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _sseSubscription?.cancel();
    // _speech.stop(); // Temporarily disabled
    _tts.stop();
    super.dispose();
  }

  // Temporarily disabled due to speech_to_text package issues
  // Future<void> _initializeSpeech() async {
  //   await _speech.initialize();
  // }

  Future<void> _initializeTts() async {
    await _tts.setLanguage('en-NG'); // Nigerian English
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatMessagesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedAiLearning,
                size: 20,
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Tutor',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Always here to help',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Language Toggle
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedLanguageCircle,
                size: 20,
                color: AppColors.success,
              ),
            ),
            initialValue: _language,
            onSelected: (value) {
              setState(() => _language = value);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Language switched to ${value == 'en' ? 'English' : 'Pidgin'}',
                  ),
                  duration: const Duration(seconds: 2),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'en',
                child: Row(
                  children: [
                    Text('🇬🇧'),
                    SizedBox(width: 12),
                    Text('English'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'pidgin',
                child: Row(
                  children: [
                    Text('🇳🇬'),
                    SizedBox(width: 12),
                    Text('Pidgin'),
                  ],
                ),
              ),
            ],
          ),
          // Voice Output Toggle
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _voiceOutputEnabled
                    ? AppColors.primary.withOpacity(0.1)
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: HugeIcon(
                icon: _voiceOutputEnabled
                    ? HugeIcons.strokeRoundedVolumeUp
                    : HugeIcons.strokeRoundedVolumeOff,
                size: 20,
                color: _voiceOutputEnabled ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            onPressed: () {
              setState(() => _voiceOutputEnabled = !_voiceOutputEnabled);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _voiceOutputEnabled
                        ? 'Voice output enabled'
                        : 'Voice output disabled',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          // Clear Chat
          IconButton(
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedDelete02,
              size: 20,
              color: AppColors.error,
            ),
            onPressed: () => _showClearChatDialog(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Subject Context Chip (if set)
          if (_currentSubject != null) _buildSubjectChip(),

          // Messages List
          Expanded(
            child: messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return _buildMessageBubble(messages[index])
                          .animate()
                          .fadeIn(delay: (index * 50).ms)
                          .slideY(begin: 0.2, end: 0);
                    },
                  ),
          ),

          // Input Area
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildSubjectChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HugeIcon(
                  icon: HugeIcons.strokeRoundedBook02,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  _currentSubject!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Subject context',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedCancel01,
              size: 16,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() => _currentSubject = null);
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedAiLearning,
                size: 64,
                color: AppColors.info,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Start a conversation',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Ask me anything about your studies!\nI can explain concepts in ${_language == 'pidgin' ? 'Pidgin' : 'English'}.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            _buildQuickSuggestions(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSuggestions() {
    final suggestions = [
      {'text': 'Explain a concept', 'icon': HugeIcons.strokeRoundedBulb},
      {'text': 'Solve a problem', 'icon': HugeIcons.strokeRoundedCalculate},
      {'text': 'Practice questions', 'icon': HugeIcons.strokeRoundedQuiz01},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: suggestions.map((suggestion) {
        return Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: () {
              _messageController.text = suggestion['text'] as String;
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: suggestion['icon'] as List<List<dynamic>>,
                    size: 16,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    suggestion['text'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: message.isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? AppColors.info
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomRight: message.isUser ? const Radius.circular(4) : null,
                  bottomLeft: !message.isUser ? const Radius.circular(4) : null,
                ),
                border: message.isUser
                    ? null
                    : Border.all(color: AppColors.border, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 15,
                      color: message.isUser
                          ? AppColors.textOnPrimary
                          : AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  if (message.isStreaming)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                message.isUser
                                    ? AppColors.textOnPrimary
                                    : AppColors.info,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Typing...',
                            style: TextStyle(
                              fontSize: 11,
                              color: message.isUser
                                  ? AppColors.textOnPrimary.withOpacity(0.7)
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(message.timestamp),
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                // Add to Flashcards button for AI messages
                if (!message.isUser && !message.isStreaming) ...[
                  const SizedBox(width: 8),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _addToFlashcards(message);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedNote,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Add to Flashcards',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Voice Input Button
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: _isListening
                  ? AppColors.error.withOpacity(0.1)
                  : AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: _toggleListening,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  child: HugeIcon(
                    icon: _isListening
                        ? HugeIcons.strokeRoundedMic02
                        : HugeIcons.strokeRoundedMic01,
                    size: 24,
                    color: _isListening ? AppColors.error : AppColors.info,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Text Input
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Ask me anything...',
                  hintStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Send Button
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            child: Material(
              color: _isSending
                  ? AppColors.info.withOpacity(0.5)
                  : AppColors.info,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: _isSending ? null : _sendMessage,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  child: _isSending
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(
                              AppColors.textOnPrimary,
                            ),
                          ),
                        )
                      : HugeIcon(
                          icon: HugeIcons.strokeRoundedTelegram,
                          size: 24,
                          color: AppColors.textOnPrimary,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Temporarily disabled due to speech_to_text package issues
  Future<void> _toggleListening() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.textOnPrimary),
            SizedBox(width: 12),
            Expanded(
              child: Text('Voice input temporarily unavailable'),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.warning,
      ),
    );
    // if (_isListening) {
    //   await _speech.stop();
    //   setState(() => _isListening = false);
    // } else {
    //   final available = await _speech.initialize();
    //   if (available) {
    //     setState(() => _isListening = true);
    //     await _speech.listen(
    //       onResult: (result) {
    //         setState(() {
    //           _messageController.text = result.recognizedWords;
    //         });
    //       },
    //       localeId: _language == 'pidgin' ? 'en-NG' : 'en-US',
    //     );
    //   }
    // }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      subject: _currentSubject,
    );
    ref.read(chatMessagesProvider.notifier).addMessage(userMessage);

    // Scroll to bottom
    _scrollToBottom();

    try {
      // Add AI message placeholder
      final aiMessageId = '${DateTime.now().millisecondsSinceEpoch}_ai';
      ref.read(chatMessagesProvider.notifier).addMessage(
            ChatMessage(
              id: aiMessageId,
              text: '',
              isUser: false,
              timestamp: DateTime.now(),
              isStreaming: true,
              subject: _currentSubject,
            ),
          );

      // Send to AI with SSE streaming
      await _streamAIResponse(text);

      // Finalize AI message
      ref.read(chatMessagesProvider.notifier).finalizeLastMessage();

      // Speak response if enabled
      if (_voiceOutputEnabled) {
        final messages = ref.read(chatMessagesProvider);
        final lastMessage = messages.last;
        await _tts.speak(lastMessage.text);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.textOnPrimary),
              const SizedBox(width: 12),
              Expanded(child: Text('Error: $e')),
            ],
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _streamAIResponse(String message) async {
    try {
      // TODO: Replace with actual SSE streaming
      // For now, simulate streaming
      final response = _getMockAIResponse(message);
      
      for (int i = 0; i < response.length; i++) {
        await Future.delayed(const Duration(milliseconds: 20));
        ref.read(chatMessagesProvider.notifier).updateLastMessage(
              response.substring(0, i + 1),
            );
        _scrollToBottom();
      }
    } catch (e) {
      rethrow;
    }
  }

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

  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Chat?'),
        content: const Text('This will delete all messages in this conversation.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(chatMessagesProvider.notifier).clearMessages();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.textOnPrimary,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _addToFlashcards(ChatMessage message) {
    // TODO: Implement add to flashcards functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: AppColors.textOnPrimary),
            SizedBox(width: 12),
            Text('Added to flashcards!'),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.success,
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  String _getMockAIResponse(String message) {
    if (_language == 'pidgin') {
      return 'Oya, make I explain am for you. ${message.toLowerCase().contains('algebra') ? 'Algebra na mathematics wey dey deal with symbols and rules for manipulating those symbols. E dey help us solve problems wey we no fit solve with ordinary arithmetic.' : 'I don hear your question. Make I break am down for you small small so you go understand am well well.'}';
    } else {
      return 'Let me explain that for you. ${message.toLowerCase().contains('algebra') ? 'Algebra is a branch of mathematics that deals with symbols and the rules for manipulating those symbols. It helps us solve problems that cannot be solved with ordinary arithmetic.' : 'I understand your question. Let me break it down step by step so you can understand it clearly.'}';
    }
  }
}
