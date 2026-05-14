import '../network/dio_client.dart';
import '../constants/api_constants.dart';
import '../../features/practice/domain/question_models.dart';

/// Flashcards API Service
/// Handles all flashcard-related API calls
class FlashcardsApiService {
  final DioClient _client = DioClient.instance;

  /// Get flashcards due today
  Future<FlashcardsDueResponse> getFlashcardsDueToday() async {
    final response = await _client.get(ApiConstants.flashcardsDueToday);
    return FlashcardsDueResponse.fromJson(response.data);
  }

  /// Get all flashcard decks
  Future<List<FlashcardDeck>> getFlashcardDecks() async {
    final response = await _client.get(ApiConstants.flashcardsDecks);
    final List<dynamic> data = response.data;
    return data.map((json) => FlashcardDeck.fromJson(json)).toList();
  }

  /// Get a specific deck with cards
  Future<FlashcardDeck> getFlashcardDeck(String deckId) async {
    final response = await _client.get('${ApiConstants.flashcardsDecks}/$deckId');
    return FlashcardDeck.fromJson(response.data);
  }

  /// Create a new flashcard deck
  Future<FlashcardDeck> createFlashcardDeck({
    required String name,
    String? subjectId,
    bool isAiGenerated = false,
  }) async {
    final response = await _client.post(
      ApiConstants.flashcardsDecks,
      data: {
        'name': name,
        if (subjectId != null) 'subjectId': subjectId,
        'isAiGenerated': isAiGenerated,
      },
    );
    return FlashcardDeck.fromJson(response.data);
  }

  /// Create a new flashcard
  Future<Flashcard> createFlashcard(CreateFlashcardRequest request) async {
    final response = await _client.post(
      '${ApiConstants.flashcardsDecks}/${request.deckId}/cards',
      data: request.toJson(),
    );
    return Flashcard.fromJson(response.data);
  }

  /// Update flashcard review (Leitner system)
  Future<Flashcard> updateFlashcardReview(
    String cardId,
    UpdateFlashcardReviewRequest request,
  ) async {
    final response = await _client.patch(
      '/flashcards/cards/$cardId/review',
      data: request.toJson(),
    );
    return Flashcard.fromJson(response.data);
  }

  /// Delete a flashcard
  Future<void> deleteFlashcard(String cardId) async {
    await _client.delete('/flashcards/cards/$cardId');
  }

  /// Delete a flashcard deck
  Future<void> deleteFlashcardDeck(String deckId) async {
    await _client.delete('${ApiConstants.flashcardsDecks}/$deckId');
  }

  /// Add question to flashcards (creates a card from a question)
  Future<Flashcard> addQuestionToFlashcards({
    required String deckId,
    required String questionId,
  }) async {
    final response = await _client.post(
      '${ApiConstants.flashcardsDecks}/$deckId/cards/from-question',
      data: {'questionId': questionId},
    );
    return Flashcard.fromJson(response.data);
  }
}
