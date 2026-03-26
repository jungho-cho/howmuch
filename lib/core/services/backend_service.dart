import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../../features/search/data/models/ocr_result.dart';
import '../../features/search/data/models/price_result.dart';

class BackendService {
  late final Dio _dio;

  BackendService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.backendBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout) {
            // Retry once on timeout
            try {
              final response = await _dio.fetch(error.requestOptions);
              handler.resolve(response);
              return;
            } catch (_) {
              // Fall through to original error
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<OcrResult> recognizeProduct(Uint8List imageBytes) async {
    try {
      final base64Image = base64Encode(imageBytes);
      final response = await _dio.post<Map<String, dynamic>>(
        '/ocr',
        data: {'image': base64Image},
      );
      final data = response.data!;
      return OcrResult(
        productName: data['productName'] as String?,
        confidence: (data['confidence'] as num).toDouble(),
      );
    } on DioException catch (e) {
      throw Exception('OCR 요청 실패: ${e.message}');
    }
  }

  Future<PriceSearchResult> searchPrices(String query) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/search',
        data: {'query': query},
      );
      final data = response.data!;
      return PriceSearchResult.fromJson(data);
    } on DioException catch (e) {
      throw Exception('가격 검색 실패: ${e.message}');
    }
  }
}
