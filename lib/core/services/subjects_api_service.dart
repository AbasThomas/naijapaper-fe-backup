import 'package:dio/dio.dart';
import '../network/dio_client.dart';

/// API service for subjects and topics
class SubjectsApiService {
  final DioClient _dioClient;

  SubjectsApiService(this._dioClient);

  /// Get all subjects with topics, exam types, and metadata
  /// 
  /// Returns list of subjects with:
  /// - id, name, icon
  /// - examTypes (WAEC, JAMB, NECO, etc.)
  /// - topics array
  /// - questionCount
  /// - downloadSize (for offline bundles)
  /// - versionHash
  Future<List<Subject>> getAllSubjects() async {
    try {
      final response = await _dioClient.get('/subjects');
      
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Subject.fromJson(json))
            .toList();
      }
      
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get offline bundle metadata for a subject
  /// 
  /// Returns:
  /// - downloadUrl: Presigned R2 URL for ZIP file
  /// - size: Bundle size in bytes
  /// - version: Version hash
  /// - expiresAt: URL expiration timestamp
  Future<SubjectBundle> getBundle(String subjectId) async {
    try {
      final response = await _dioClient.get('/subjects/$subjectId/bundle');
      return SubjectBundle.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 404) {
      return Exception('Subject not found');
    }
    return Exception(e.message ?? 'Failed to fetch subjects');
  }
}

/// Subject model
class Subject {
  final String id;
  final String name;
  final String icon;
  final List<String> examTypes;
  final List<Topic> topics;
  final int questionCount;
  final int? downloadSize;
  final String? versionHash;

  Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.examTypes,
    required this.topics,
    required this.questionCount,
    this.downloadSize,
    this.versionHash,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '📚',
      examTypes: (json['examTypes'] as List?)?.cast<String>() ?? [],
      topics: (json['topics'] as List?)
              ?.map((t) => Topic.fromJson(t))
              .toList() ??
          [],
      questionCount: json['questionCount'] as int? ?? 0,
      downloadSize: json['downloadSize'] as int?,
      versionHash: json['versionHash'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'examTypes': examTypes,
      'topics': topics.map((t) => t.toJson()).toList(),
      'questionCount': questionCount,
      if (downloadSize != null) 'downloadSize': downloadSize,
      if (versionHash != null) 'versionHash': versionHash,
    };
  }
}

/// Topic model
class Topic {
  final String id;
  final String name;
  final int questionCount;

  Topic({
    required this.id,
    required this.name,
    required this.questionCount,
  });

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      name: json['name'] as String,
      questionCount: json['questionCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'questionCount': questionCount,
    };
  }
}

/// Subject bundle model (for offline downloads)
class SubjectBundle {
  final String downloadUrl;
  final int size;
  final String version;
  final DateTime expiresAt;

  SubjectBundle({
    required this.downloadUrl,
    required this.size,
    required this.version,
    required this.expiresAt,
  });

  factory SubjectBundle.fromJson(Map<String, dynamic> json) {
    return SubjectBundle(
      downloadUrl: json['downloadUrl'] as String,
      size: json['size'] as int,
      version: json['version'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'downloadUrl': downloadUrl,
      'size': size,
      'version': version,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
