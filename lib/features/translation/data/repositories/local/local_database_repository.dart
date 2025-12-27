import 'dart:async';
import '../../datasources/local_database_service.dart';
import '../../models/message_model.dart';

class LocalDatabaseRepository {
  final LocalDatabaseService _databaseService;

  // Stream controller pour exposer les messages
  StreamController<List<MessageModel>>? _messagesStreamController;
  StreamSubscription? _messagesSubscription;

  LocalDatabaseRepository({LocalDatabaseService? databaseService})
    : _databaseService = databaseService ?? LocalDatabaseService.instance;

  /// Initialize database
  Future<void> initialize() async {
    await _databaseService.initialize();
  }

  /// Watch all messages in real-time
  Stream<List<MessageModel>> watchMessages() {
    return _databaseService.watchAllMessages();
  }

  /// Save a message
  Future<void> saveMessage(MessageModel message) async {
    try {
      await _databaseService.saveMessage(message);
    } catch (e) {
      throw Exception('Failed to save message: ${e.toString()}');
    }
  }

  /// Save multiple messages
  Future<void> saveMessages(List<MessageModel> messages) async {
    try {
      await _databaseService.saveMessages(messages);
    } catch (e) {
      throw Exception('Failed to save messages: ${e.toString()}');
    }
  }

  /// Get all messages (one-time fetch)
  Future<List<MessageModel>> getAllMessages() async {
    try {
      return await _databaseService.getAllMessages();
    } catch (e) {
      throw Exception('Failed to get messages: ${e.toString()}');
    }
  }

  /// Get messages with pagination
  Future<List<MessageModel>> getMessagesPaginated({
    int offset = 0,
    int limit = 50,
  }) async {
    try {
      return await _databaseService.getMessagesPaginated(
        offset: offset,
        limit: limit,
      );
    } catch (e) {
      throw Exception('Failed to get paginated messages: ${e.toString()}');
    }
  }

  /// Get a message by messageId
  Future<MessageModel?> getMessageById(String messageId) async {
    try {
      return await _databaseService.getMessageById(messageId);
    } catch (e) {
      throw Exception('Failed to get message: ${e.toString()}');
    }
  }

  /// Update message status
  Future<void> updateMessageStatus(String messageId, String status) async {
    try {
      await _databaseService.updateMessageStatus(messageId, status);
    } catch (e) {
      throw Exception('Failed to update message status: ${e.toString()}');
    }
  }

  /// Update message with error
  Future<void> updateMessageError(String messageId, String errorMessage) async {
    try {
      await _databaseService.updateMessageError(messageId, errorMessage);
    } catch (e) {
      throw Exception('Failed to update message error: ${e.toString()}');
    }
  }

  /// Delete a message
  Future<bool> deleteMessage(String messageId) async {
    try {
      return await _databaseService.deleteMessage(messageId);
    } catch (e) {
      throw Exception('Failed to delete message: ${e.toString()}');
    }
  }

  /// Delete all messages
  Future<void> clearAllMessages() async {
    try {
      await _databaseService.clearAllMessages();
    } catch (e) {
      throw Exception('Failed to clear messages: ${e.toString()}');
    }
  }

  /// Get messages count
  Future<int> getMessagesCount() async {
    try {
      return await _databaseService.getMessagesCount();
    } catch (e) {
      throw Exception('Failed to get messages count: ${e.toString()}');
    }
  }

  /// Get messages by type
  Future<List<MessageModel>> getMessagesByType(String type) async {
    try {
      return await _databaseService.getMessagesByType(type);
    } catch (e) {
      throw Exception('Failed to get messages by type: ${e.toString()}');
    }
  }

  /// Get failed messages
  Future<List<MessageModel>> getFailedMessages() async {
    try {
      return await _databaseService.getFailedMessages();
    } catch (e) {
      throw Exception('Failed to get failed messages: ${e.toString()}');
    }
  }

  /// Search messages
  Future<List<MessageModel>> searchMessages(String query) async {
    try {
      return await _databaseService.searchMessages(query);
    } catch (e) {
      throw Exception('Failed to search messages: ${e.toString()}');
    }
  }

  /// Get messages by date range
  Future<List<MessageModel>> getMessagesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _databaseService.getMessagesByDateRange(startDate, endDate);
    } catch (e) {
      throw Exception('Failed to get messages by date range: ${e.toString()}');
    }
  }

  /// Dispose resources
  void dispose() {
    _messagesSubscription?.cancel();
    _messagesStreamController?.close();
  }
}
