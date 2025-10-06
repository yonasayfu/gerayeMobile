import 'package:injectable/injectable.dart';

enum ConflictStrategy { serverWins, clientWins, lastWriteWins, merge, manual }

@singleton
class ConflictResolutionService {
  Future<Map<String, dynamic>> resolveConflict(
    Map<String, dynamic> localData,
    Map<String, dynamic> serverData,
    ConflictStrategy strategy,
  ) async {
    switch (strategy) {
      case ConflictStrategy.serverWins:
        return serverData;
      case ConflictStrategy.clientWins:
        return localData;
      case ConflictStrategy.lastWriteWins:
        final localUpdated = _safeParseDate(
          localData['updated_at'] ?? localData['updatedAt'],
        );
        final serverUpdated = _safeParseDate(
          serverData['updated_at'] ?? serverData['updatedAt'],
        );
        return serverUpdated.isAfter(localUpdated) ? serverData : localData;
      case ConflictStrategy.merge:
        return _mergeData(localData, serverData);
      case ConflictStrategy.manual:
        await _storeConflictForManualResolution(localData, serverData);
        return serverData;
    }
  }

  Map<String, dynamic> _mergeData(
    Map<String, dynamic> localData,
    Map<String, dynamic> serverData,
  ) {
    final merged = Map<String, dynamic>.from(serverData);
    localData.forEach((key, value) {
      if (!serverData.containsKey(key) || serverData[key] == null) {
        merged[key] = value;
      }
    });
    return merged;
  }

  Future<void> _storeConflictForManualResolution(
    Map<String, dynamic> localData,
    Map<String, dynamic> serverData,
  ) async {
    // TODO: persist conflict for manual handling if required by UI
  }

  DateTime _safeParseDate(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.fromMillisecondsSinceEpoch(0);
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
