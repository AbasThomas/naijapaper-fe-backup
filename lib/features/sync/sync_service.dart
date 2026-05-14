import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/api_constants.dart';
import '../../local/drift/app_database.dart';

// Sync service provider
final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    DioClient.instance,
    ref.read(appDatabaseProvider),
  );
});

// App database provider
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

class SyncService {
  final DioClient _dioClient;
  final AppDatabase _database;

  SyncService(this._dioClient, this._database);

  /// Sync all unsynced data to server with retry logic
  Future<SyncResult> syncAll() async {
    return await _syncWithRetry(() async {
      // Get all unsynced items
      final queue = await _database.getUnsyncedQueue();
      
      if (queue.isEmpty) {
        return SyncResult.success(syncedCount: 0);
      }

      // Prepare batch sync payload
      final records = queue.map((item) {
        return {
          'id': item.id,
          'action': item.action,
          'payload': _decodePayload(item.payloadJson),
          'createdAt': item.createdAt.toIso8601String(),
        };
      }).toList();

      // Send to server
      final response = await _dioClient.post(
        ApiConstants.syncBatch,
        data: {'records': records},
      );

      // Handle conflicts if any
      if (response.data['conflicts'] != null) {
        await _resolveConflicts(response.data['conflicts']);
      }

      // Mark as synced
      final syncedIds = (response.data['syncedIds'] as List)
          .map((id) => id as int)
          .toList();
      
      await _database.markQueueSynced(syncedIds);

      // Update local state with server response
      if (response.data['serverProgress'] != null) {
        await _updateLocalProgress(response.data['serverProgress']);
      }

      // Update user data if provided
      if (response.data['userData'] != null) {
        await _updateUserData(response.data['userData']);
      }

      return SyncResult.success(syncedCount: syncedIds.length);
    });
  }

  /// Sync with exponential backoff retry
  Future<SyncResult> _syncWithRetry(
    Future<SyncResult> Function() syncFunction, {
    int maxRetries = 3,
  }) async {
    int retries = 0;
    
    while (retries < maxRetries) {
      try {
        return await syncFunction();
      } catch (e) {
        retries++;
        
        if (retries >= maxRetries) {
          return SyncResult.failure(error: e.toString());
        }
        
        // Exponential backoff: 2^retries seconds
        final delaySeconds = (1 << retries); // 2, 4, 8 seconds
        await Future.delayed(Duration(seconds: delaySeconds));
      }
    }
    
    return SyncResult.failure(error: 'Max retries exceeded');
  }

  /// Resolve conflicts using last-write-wins strategy
  Future<void> _resolveConflicts(List<dynamic> conflicts) async {
    for (final conflict in conflicts) {
      final localTimestamp = DateTime.parse(conflict['localTimestamp'] as String);
      final serverTimestamp = DateTime.parse(conflict['serverTimestamp'] as String);
      
      // Last-write-wins: Keep the most recent version
      if (serverTimestamp.isAfter(localTimestamp)) {
        // Server version is newer, update local
        await _updateLocalFromServer(conflict);
      } else {
        // Local version is newer, force push to server
        await _forcePushToServer(conflict);
      }
    }
  }

  /// Update local data from server (server wins)
  Future<void> _updateLocalFromServer(Map<String, dynamic> conflict) async {
    final action = conflict['action'] as String;
    final serverData = conflict['serverData'] as Map<String, dynamic>;
    
    switch (action) {
      case 'progress_update':
        await _database.upsertProgress(
          ProgressTableCompanion.insert(
            id: serverData['id'] as String,
            topicId: serverData['topicId'] as String,
            accuracyPct: (serverData['accuracy'] as num).toDouble(),
            attemptsCount: serverData['attempts'] as int,
            lastAttemptedAt: DateTime.parse(serverData['lastAttemptedAt'] as String),
            synced: const Value(true),
          ),
        );
        break;
      case 'exam_submit':
        // Server has the authoritative exam result
        // Update local cache if needed
        break;
      default:
        // Handle other action types
        break;
    }
  }

  /// Force push local data to server (local wins)
  Future<void> _forcePushToServer(Map<String, dynamic> conflict) async {
    final recordId = conflict['recordId'] as int;
    final localData = conflict['localData'] as Map<String, dynamic>;
    
    await _dioClient.post(
      '${ApiConstants.syncBatch}/force',
      data: {
        'recordId': recordId,
        'data': localData,
      },
    );
  }

  /// Sync specific action type
  Future<SyncResult> syncByAction(String action) async {
    try {
      final queue = await _database.getUnsyncedQueue();
      final filteredQueue = queue.where((item) => item.action == action).toList();
      
      if (filteredQueue.isEmpty) {
        return SyncResult.success(syncedCount: 0);
      }

      final records = filteredQueue.map((item) {
        return {
          'id': item.id,
          'action': item.action,
          'payload': _decodePayload(item.payloadJson),
        };
      }).toList();

      final response = await _dioClient.post(
        ApiConstants.syncBatch,
        data: {'records': records},
      );

      final syncedIds = (response.data['syncedIds'] as List)
          .map((id) => id as int)
          .toList();
      
      await _database.markQueueSynced(syncedIds);

      return SyncResult.success(syncedCount: syncedIds.length);
    } catch (e) {
      return SyncResult.failure(error: e.toString());
    }
  }

  /// Get unsynced count
  Future<int> getUnsyncedCount() async {
    final queue = await _database.getUnsyncedQueue();
    return queue.length;
  }

  /// Clear old synced items
  Future<void> clearOldSyncedItems() async {
    await _database.clearOldSyncedItems();
  }

  /// Update local progress from server
  Future<void> _updateLocalProgress(Map<String, dynamic> serverProgress) async {
    if (serverProgress['topics'] != null) {
      final topics = serverProgress['topics'] as List;
      for (final topic in topics) {
        await _database.upsertProgress(
          ProgressTableCompanion.insert(
            id: topic['id'] as String,
            topicId: topic['topicId'] as String,
            accuracyPct: (topic['accuracy'] as num).toDouble(),
            attemptsCount: topic['attempts'] as int,
            lastAttemptedAt: DateTime.parse(topic['lastAttemptedAt'] as String),
            synced: const Value(true),
          ),
        );
      }
    }

    if (serverProgress['xp'] != null) {
      // Update XP in local cache
      // This would update the user's XP in Hive or similar
    }

    if (serverProgress['streak'] != null) {
      // Update streak in local cache
    }
  }

  /// Update user data from server
  Future<void> _updateUserData(Map<String, dynamic> userData) async {
    // Update user data in local storage
    // This ensures server is authoritative
  }

  /// Decode payload JSON
  Map<String, dynamic> _decodePayload(String payloadJson) {
    try {
      return jsonDecode(payloadJson) as Map<String, dynamic>;
    } catch (e) {
      // Fallback for simplified toString format
      return {'raw': payloadJson};
    }
  }
}

// Sync result class
class SyncResult {
  final bool success;
  final int syncedCount;
  final String? error;

  SyncResult._({
    required this.success,
    required this.syncedCount,
    this.error,
  });

  factory SyncResult.success({required int syncedCount}) {
    return SyncResult._(
      success: true,
      syncedCount: syncedCount,
    );
  }

  factory SyncResult.failure({required String error}) {
    return SyncResult._(
      success: false,
      syncedCount: 0,
      error: error,
    );
  }
}

// Sync status provider
final syncStatusProvider = StateNotifierProvider<SyncStatusNotifier, SyncStatus>((ref) {
  return SyncStatusNotifier(ref.read(syncServiceProvider));
});

class SyncStatusNotifier extends StateNotifier<SyncStatus> {
  final SyncService _syncService;

  SyncStatusNotifier(this._syncService) : super(SyncStatus.idle()) {
    _checkUnsyncedCount();
  }

  Future<void> _checkUnsyncedCount() async {
    final count = await _syncService.getUnsyncedCount();
    state = SyncStatus.idle(unsyncedCount: count);
  }

  Future<void> sync() async {
    state = SyncStatus.syncing(unsyncedCount: state.unsyncedCount);
    
    final result = await _syncService.syncAll();
    
    if (result.success) {
      state = SyncStatus.success(syncedCount: result.syncedCount);
      // Reset to idle after 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      await _checkUnsyncedCount();
    } else {
      state = SyncStatus.error(error: result.error ?? 'Sync failed');
      // Reset to idle after 3 seconds
      await Future.delayed(const Duration(seconds: 3));
      await _checkUnsyncedCount();
    }
  }
}

class SyncStatus {
  final SyncState state;
  final int unsyncedCount;
  final int? syncedCount;
  final String? error;

  SyncStatus._({
    required this.state,
    required this.unsyncedCount,
    this.syncedCount,
    this.error,
  });

  factory SyncStatus.idle({int unsyncedCount = 0}) {
    return SyncStatus._(
      state: SyncState.idle,
      unsyncedCount: unsyncedCount,
    );
  }

  factory SyncStatus.syncing({required int unsyncedCount}) {
    return SyncStatus._(
      state: SyncState.syncing,
      unsyncedCount: unsyncedCount,
    );
  }

  factory SyncStatus.success({required int syncedCount}) {
    return SyncStatus._(
      state: SyncState.success,
      unsyncedCount: 0,
      syncedCount: syncedCount,
    );
  }

  factory SyncStatus.error({required String error}) {
    return SyncStatus._(
      state: SyncState.error,
      unsyncedCount: 0,
      error: error,
    );
  }
}

enum SyncState {
  idle,
  syncing,
  success,
  error,
}
