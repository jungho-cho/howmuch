import 'package:flutter/material.dart';
import '../../data/models/price_result.dart';
import '../../../../core/utils/price_formatter.dart';

class VerdictBadge extends StatelessWidget {
  final Verdict verdict;
  final int usedPrice;
  final int newMinPrice;
  final bool isPartial;

  const VerdictBadge({
    super.key,
    required this.verdict,
    required this.usedPrice,
    required this.newMinPrice,
    this.isPartial = false,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.4;
    final config = _verdictConfig(verdict);

    return SizedBox(
      height: height,
      child: Container(
        decoration: BoxDecoration(
          color: config.bgColor,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                config.emoji,
                style: const TextStyle(fontSize: 56),
              ),
              const SizedBox(height: 12),
              Text(
                config.label,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: config.textColor,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                config.description,
                style: TextStyle(
                  fontSize: 15,
                  color: config.textColor.withValues(alpha: 0.85),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(
                      '중고가 ${PriceFormatter.format(usedPrice)} / 새상품 최저 ${PriceFormatter.format(newMinPrice)} 기준',
                      style: TextStyle(
                        fontSize: 13,
                        color: config.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (isPartial) ...[
                      const SizedBox(height: 4),
                      Text(
                        '(네이버 기준)',
                        style: TextStyle(
                          fontSize: 11,
                          color: config.textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _VerdictConfig _verdictConfig(Verdict verdict) {
    switch (verdict) {
      case Verdict.cheap:
        return _VerdictConfig(
          bgColor: const Color(0xFF2E7D52),
          textColor: Colors.white,
          emoji: '💚',
          label: '저렴해요',
          description: '새상품보다 50% 이상 저렴해요',
        );
      case Verdict.fair:
        return _VerdictConfig(
          bgColor: const Color(0xFFF59E0B),
          textColor: Colors.white,
          emoji: '🟡',
          label: '적정해요',
          description: '새상품 대비 적정한 가격이에요',
        );
      case Verdict.expensive:
        return _VerdictConfig(
          bgColor: const Color(0xFFDC2626),
          textColor: Colors.white,
          emoji: '🔴',
          label: '비싸요',
          description: '새상품이랑 가격 차이가 별로 없어요',
        );
    }
  }
}

class _VerdictConfig {
  final Color bgColor;
  final Color textColor;
  final String emoji;
  final String label;
  final String description;

  const _VerdictConfig({
    required this.bgColor,
    required this.textColor,
    required this.emoji,
    required this.label,
    required this.description,
  });
}
