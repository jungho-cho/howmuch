import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/price_result.dart';
import 'ocr_service.dart';
import '../../../core/services/backend_service.dart';

enum SearchStep { idle, ocr, vision, searching, result, error }

class SearchState {
  final SearchStep step;
  final String? productName;
  final int? usedPrice;
  final PriceResult? result;
  final String? errorMessage;
  final bool isPartial;

  const SearchState({
    this.step = SearchStep.idle,
    this.productName,
    this.usedPrice,
    this.result,
    this.errorMessage,
    this.isPartial = false,
  });

  SearchState copyWith({
    SearchStep? step,
    String? productName,
    int? usedPrice,
    PriceResult? result,
    String? errorMessage,
    bool? isPartial,
  }) {
    return SearchState(
      step: step ?? this.step,
      productName: productName ?? this.productName,
      usedPrice: usedPrice ?? this.usedPrice,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
      isPartial: isPartial ?? this.isPartial,
    );
  }
}

class SearchNotifier extends Notifier<SearchState> {
  final _ocrService = OcrService();
  late final BackendService _backendService;

  @override
  SearchState build() {
    _backendService = BackendService();
    return const SearchState();
  }

  Future<void> startOcr(Uint8List imageBytes) async {
    state = state.copyWith(step: SearchStep.ocr);
    try {
      final ocrResult = await _ocrService.recognize(imageBytes);
      if (ocrResult.success && ocrResult.productName != null) {
        state = state.copyWith(
          productName: ocrResult.productName,
          step: SearchStep.idle,
        );
      } else {
        await callVision(imageBytes);
      }
    } catch (e) {
      await callVision(imageBytes);
    }
  }

  Future<void> callVision(Uint8List imageBytes) async {
    state = state.copyWith(step: SearchStep.vision);
    try {
      final result = await _backendService.recognizeProduct(imageBytes);
      if (result.success && result.productName != null) {
        state = state.copyWith(
          productName: result.productName,
          step: SearchStep.idle,
        );
      } else {
        state = state.copyWith(
          productName: null,
          step: SearchStep.idle,
        );
      }
    } catch (e) {
      state = state.copyWith(
        step: SearchStep.idle,
        errorMessage: '이미지 인식에 실패했어요. 상품명을 직접 입력해주세요.',
      );
    }
  }

  void setProductName(String name) {
    state = state.copyWith(productName: name);
  }

  void setUsedPrice(int price) {
    state = state.copyWith(usedPrice: price);
  }

  Future<void> search() async {
    final query = state.productName;
    if (query == null || query.isEmpty) {
      state = state.copyWith(
        step: SearchStep.error,
        errorMessage: '상품명을 입력해주세요.',
      );
      return;
    }

    state = state.copyWith(step: SearchStep.searching);
    try {
      final searchResult = await _backendService.searchPrices(query);
      if (searchResult.errorMessage != null) {
        state = state.copyWith(
          step: SearchStep.error,
          errorMessage: searchResult.errorMessage,
        );
        return;
      }
      if (searchResult.priceResult == null) {
        state = state.copyWith(
          step: SearchStep.error,
          errorMessage: '가격 정보를 찾을 수 없어요.',
        );
        return;
      }
      state = state.copyWith(
        step: SearchStep.result,
        result: searchResult.priceResult,
        isPartial: searchResult.priceResult!.isPartial,
      );
    } catch (e) {
      state = state.copyWith(
        step: SearchStep.error,
        errorMessage: '가격 검색에 실패했어요. 잠시 후 다시 시도해주세요.',
      );
    }
  }

  void reset() {
    state = const SearchState();
  }
}

final searchNotifierProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);
