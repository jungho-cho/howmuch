import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/search_notifier.dart';
import '../../../../core/services/ad_service.dart';
import 'confirm_screen.dart';
import 'result_screen.dart';

class LoadingScreen extends ConsumerStatefulWidget {
  final Uint8List? imageBytes;

  const LoadingScreen({super.key, this.imageBytes});

  @override
  ConsumerState<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends ConsumerState<LoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startOcr();
      AdService.maybeShowInterstitial();
    });
  }

  Future<void> _startOcr() async {
    final notifier = ref.read(searchNotifierProvider.notifier);
    if (widget.imageBytes != null) {
      await notifier.startOcr(widget.imageBytes!);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchNotifierProvider);

    // Navigate based on state changes
    ref.listen<SearchState>(searchNotifierProvider, (previous, next) {
      if (next.step == SearchStep.idle) {
        if (next.errorMessage != null && previous?.step == SearchStep.error) {
          return;
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ConfirmScreen()),
        );
      } else if (next.step == SearchStep.result) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ResultScreen()),
        );
      } else if (next.step == SearchStep.error) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ConfirmScreen()),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScaleTransition(
                scale: _pulseAnimation,
                child: const Icon(
                  Icons.price_check,
                  size: 80,
                  color: Color(0xFF1B6CA8),
                ),
              ),
              const SizedBox(height: 40),
              _buildStepIndicator(state.step),
              const SizedBox(height: 48),
              _buildCurrentStepText(state.step),
              const SizedBox(height: 32),
              const LinearProgressIndicator(
                color: Color(0xFF1B6CA8),
                backgroundColor: Color(0xFFE3EEF7),
              ),
              const SizedBox(height: 48),
              TextButton(
                onPressed: () {
                  ref.read(searchNotifierProvider.notifier).reset();
                  Navigator.pop(context);
                },
                child: const Text(
                  '취소',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(SearchStep step) {
    final steps = [
      ('사진 분석 중...', SearchStep.ocr),
      ('AI 인식 중...', SearchStep.vision),
      ('가격 검색 중...', SearchStep.searching),
    ];

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          return const Expanded(
            child: Divider(thickness: 2, color: Color(0xFFE3EEF7)),
          );
        }
        final stepIndex = index ~/ 2;
        final (label, stepEnum) = steps[stepIndex];
        final isActive = step == stepEnum;
        final isPast = _isStepPast(step, stepEnum);

        return Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive || isPast
                    ? const Color(0xFF1B6CA8)
                    : const Color(0xFFE3EEF7),
              ),
              child: Center(
                child: isActive
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : isPast
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : Text(
                            '${stepIndex + 1}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? const Color(0xFF1B6CA8) : Colors.grey,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        );
      }),
    );
  }

  bool _isStepPast(SearchStep current, SearchStep check) {
    const order = [SearchStep.ocr, SearchStep.vision, SearchStep.searching];
    final currentIndex = order.indexOf(current);
    final checkIndex = order.indexOf(check);
    if (currentIndex == -1 || checkIndex == -1) return false;
    return currentIndex > checkIndex;
  }

  Widget _buildCurrentStepText(SearchStep step) {
    String text;
    switch (step) {
      case SearchStep.ocr:
        text = '사진에서 상품 정보를 추출하고 있어요';
      case SearchStep.vision:
        text = 'AI가 상품을 분석하고 있어요';
      case SearchStep.searching:
        text = '네이버, 쿠팡에서 가격을 검색하고 있어요';
      default:
        text = '잠시만 기다려주세요...';
    }

    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 16,
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
