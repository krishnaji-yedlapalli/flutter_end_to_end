import 'dart:convert';

import 'package:equatable/equatable.dart';

enum SyncOperationType { upsert, delete }

enum SyncOperationStatus { pending, failed }

class SyncOperation extends Equatable {
  const SyncOperation({
    this.id,
    required this.featureId,
    required this.entity,
    required this.entityId,
    required this.type,
    this.payload,
    this.context,
    this.priority = 0,
    this.attempts = 0,
    this.status = SyncOperationStatus.pending,
    this.lastError,
    required this.createdAt,
    this.nextAttemptAt,
  });

  final int? id;
  final String featureId;
  final String entity;
  final String entityId;
  final SyncOperationType type;
  final Map<String, dynamic>? payload;
  final Map<String, dynamic>? context;
  final int priority;
  final int attempts;
  final SyncOperationStatus status;
  final String? lastError;
  final DateTime createdAt;
  final DateTime? nextAttemptAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'featureId': featureId,
        'entity': entity,
        'entityId': entityId,
        'type': type.name,
        'payload': payload == null ? null : jsonEncode(payload),
        'context': context == null ? null : jsonEncode(context),
        'priority': priority,
        'attempts': attempts,
        'status': status.name,
        'lastError': lastError,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'nextAttemptAt': nextAttemptAt?.millisecondsSinceEpoch,
      };

  factory SyncOperation.fromMap(Map<String, Object?> row) => SyncOperation(
        id: row['id'] as int?,
        featureId: row['featureId'] as String,
        entity: row['entity'] as String,
        entityId: row['entityId'] as String,
        type: SyncOperationType.values.byName(row['type'] as String),
        payload: row['payload'] == null
            ? null
            : Map<String, dynamic>.from(
                jsonDecode(row['payload'] as String) as Map),
        context: row['context'] == null
            ? null
            : Map<String, dynamic>.from(
                jsonDecode(row['context'] as String) as Map),
        priority: row['priority'] as int,
        attempts: row['attempts'] as int,
        status: SyncOperationStatus.values.byName(row['status'] as String),
        lastError: row['lastError'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(row['createdAt'] as int),
        nextAttemptAt: row['nextAttemptAt'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row['nextAttemptAt'] as int),
      );

  @override
  List<Object?> get props => [
        id,
        featureId,
        entity,
        entityId,
        type,
        payload,
        context,
        priority,
        attempts,
        status,
        lastError,
        createdAt,
        nextAttemptAt,
      ];
}
