import 'package:endgin/features/translation/data/datasources/translation_api_service.dart';

class TranslationApiRepository {
  final TranslationApiService _apiService;

  TranslationApiRepository({TranslationApiService? apiService})
    : _apiService = apiService ?? TranslationApiService();

  /// Translate text
  Future<Map<String, dynamic>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final result = await _apiService.translateText(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      return result;
    } catch (e) {
      return {'success': false, 'error': 'Translation failed: ${e.toString()}'};
    }
  }

  /// Batch translate multiple texts
  Future<Map<String, dynamic>> batchTranslate({
    required List<String> texts,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final result = await _apiService.batchTranslate(
        texts: texts,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );

      return result;
    } catch (e) {
      return {
        'success': false,
        'error': 'Batch translation failed: ${e.toString()}',
      };
    }
  }

  /// Get supported languages
  Future<Map<String, dynamic>> getSupportedLanguages() async {
    try {
      final result = await _apiService.getSupportedLanguages();
      return result;
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to get languages: ${e.toString()}',
      };
    }
  }

  /// Cancel ongoing requests
  void cancelRequests() {
    _apiService.cancelRequests();
  }
}
