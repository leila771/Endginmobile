import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/message_model.dart';

class LocalDatabaseService {
  static LocalDatabaseService? _instance;
  static Isar? _isar;

  LocalDatabaseService._();

  static LocalDatabaseService get instance {
    _instance ??= LocalDatabaseService._();
    return _instance!;
  }

  /// Initialize Isar database
  Future<void> initialize() async {
    if (_isar != null && _isar!.isOpen) {
      return; // Already initialized
    }

    final dir = await getApplicationDocumentsDirectory();

    _isar = await Isar.open(
      [MessageModelSchema],
      directory: dir.path,
      name: 'pidgin_translator_db',
    );
  }

  /// Get Isar instance
  Isar get isar {
    if (_isar == null || !_isar!.isOpen) {
      throw Exception('Database not initialized. Call initialize() first.');
    }
    return _isar!;
  }

  /// Save a message to database
  Future<void> saveMessage(MessageModel message) async {
    await isar.writeTxn(() async {
      await isar.messageModels.put(message);
    });
  }

  /// Save multiple messages
  Future<void> saveMessages(List<MessageModel> messages) async {
    await isar.writeTxn(() async {
      await isar.messageModels.putAll(messages);
    });
  }

  /// Get all messages ordered by timestamp
  Future<List<MessageModel>> getAllMessages() async {
    return await isar.messageModels.where().sortByTimestamp().findAll();
  }

  /// Get messages with pagination
  Future<List<MessageModel>> getMessagesPaginated({
    int offset = 0,
    int limit = 50,
  }) async {
    return await isar.messageModels
        .where()
        .sortByTimestampDesc()
        .offset(offset)
        .limit(limit)
        .findAll();
  }

  /// Get a message by messageId
  Future<MessageModel?> getMessageById(String messageId) async {
    return await isar.messageModels
        .filter()
        .messageIdEqualTo(messageId)
        .findFirst();
  }

  /// Update message status
  Future<void> updateMessageStatus(String messageId, String status) async {
    final message = await getMessageById(messageId);
    if (message != null) {
      message.status = status;
      await isar.writeTxn(() async {
        await isar.messageModels.put(message);
      });
    }
  }

  /// Update message with error
  Future<void> updateMessageError(String messageId, String errorMessage) async {
    final message = await getMessageById(messageId);
    if (message != null) {
      message.status = 'failed';
      message.errorMessage = errorMessage;
      await isar.writeTxn(() async {
        await isar.messageModels.put(message);
      });
    }
  }

  /// Delete a message
  Future<bool> deleteMessage(String messageId) async {
    final message = await getMessageById(messageId);
    if (message != null) {
      return await isar.writeTxn(() async {
        return await isar.messageModels.delete(message.id);
      });
    }
    return false;
  }

  /// Delete all messages
  Future<void> clearAllMessages() async {
    await isar.writeTxn(() async {
      await isar.messageModels.clear();
    });
  }

  /// Get messages count
  Future<int> getMessagesCount() async {
    return await isar.messageModels.count();
  }

  /// Get messages by type (user or bot)
  Future<List<MessageModel>> getMessagesByType(String type) async {
    return await isar.messageModels
        .filter()
        .typeEqualTo(type)
        .sortByTimestamp()
        .findAll();
  }

  /// Get failed messages
  Future<List<MessageModel>> getFailedMessages() async {
    return await isar.messageModels
        .filter()
        .statusEqualTo('failed')
        .sortByTimestamp()
        .findAll();
  }

  /// Watch all messages (real-time updates)
  Stream<List<MessageModel>> watchAllMessages() {
    return isar.messageModels.where().sortByTimestamp().watch(
      fireImmediately: true,
    );
  }

  /// Search messages by text
  Future<List<MessageModel>> searchMessages(String query) async {
    return await isar.messageModels
        .filter()
        .textContains(query, caseSensitive: false)
        .or()
        .translatedTextContains(query, caseSensitive: false)
        .sortByTimestampDesc()
        .findAll();
  }

  /// Get messages in date range
  Future<List<MessageModel>> getMessagesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await isar.messageModels
        .filter()
        .timestampBetween(startDate, endDate)
        .sortByTimestamp()
        .findAll();
  }

  /// Close database
  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
