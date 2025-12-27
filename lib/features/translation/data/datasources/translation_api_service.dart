import 'package:dio/dio.dart';
import '../../../../core/constants/constants.dart';

class TranslationApiService {
  final Dio _dio;

  TranslationApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConstants.translationApiBaseUrl,
              connectTimeout: AppConstants.connectTimeout,
              receiveTimeout: AppConstants.receiveTimeout,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ) {
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add authentication token if needed
          // options.headers['Authorization'] = 'Bearer YOUR_TOKEN';

          print('REQUEST[${options.method}] => PATH: ${options.path}');
          print('REQUEST DATA: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('RESPONSE[${response.statusCode}] => DATA: ${response.data}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print(
            'ERROR[${error.response?.statusCode}] => MESSAGE: ${error.message}',
          );
          return handler.next(error);
        },
      ),
    );
  }

  /// Translate text from source language to target language
  Future<Map<String, dynamic>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.translateEndpoint,
        data: {
          'text': text,
          'source_language': sourceLanguage,
          'target_language': targetLanguage,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'translatedText':
              response.data['translated_text'] ?? response.data['translation'],
          'sourceText': text,
          'sourceLanguage': sourceLanguage,
          'targetLanguage': targetLanguage,
        };
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Translation failed with status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      return _handleError(e);
    } catch (e) {
      return {'success': false, 'error': 'Unexpected error: ${e.toString()}'};
    }
  }

  /// Batch translate multiple texts
  Future<Map<String, dynamic>> batchTranslate({
    required List<String> texts,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final response = await _dio.post(
        '/api/batch-translate',
        data: {
          'texts': texts,
          'source_language': sourceLanguage,
          'target_language': targetLanguage,
        },
      );

      if (response.statusCode == 200) {
        return {'success': true, 'translations': response.data['translations']};
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  /// Get supported languages
  Future<Map<String, dynamic>> getSupportedLanguages() async {
    try {
      final response = await _dio.get('/api/languages');

      if (response.statusCode == 200) {
        return {'success': true, 'languages': response.data['languages']};
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      return _handleError(e);
    }
  }

  /// Handle Dio errors
  Map<String, dynamic> _handleError(DioException error) {
    String errorMessage;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMessage =
            'Connection timeout. Please check your internet connection.';
        break;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode != null) {
          if (statusCode >= 500) {
            errorMessage = 'Server error. Please try again later.';
          } else if (statusCode >= 400) {
            errorMessage =
                error.response?.data['message'] ??
                error.response?.data['error'] ??
                'Bad request. Please check your input.';
          } else {
            errorMessage = 'Unexpected error occurred.';
          }
        } else {
          errorMessage = 'Network error. Please check your connection.';
        }
        break;

      case DioExceptionType.cancel:
        errorMessage = 'Request cancelled.';
        break;

      case DioExceptionType.connectionError:
        errorMessage =
            'Connection failed. Please check your internet connection.';
        break;

      case DioExceptionType.badCertificate:
        errorMessage = 'Security certificate error.';
        break;

      case DioExceptionType.unknown:
      // ignore: unreachable_switch_default
      default:
        if (error.message?.contains('SocketException') ?? false) {
          errorMessage = 'No internet connection.';
        } else {
          errorMessage = 'An unexpected error occurred. Please try again.';
        }
        break;
    }

    return {
      'success': false,
      'error': errorMessage,
      'errorType': error.type.toString(),
      'statusCode': error.response?.statusCode,
    };
  }

  /// Cancel ongoing requests
  void cancelRequests() {
    _dio.close(force: true);
  }
}
