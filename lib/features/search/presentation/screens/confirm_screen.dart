import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/search_notifier.dart';
import 'loading_screen.dart';

class ConfirmScreen extends ConsumerStatefulWidget {
  const ConfirmScreen({super.key});

  @override
  ConsumerState<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends ConsumerState<ConfirmScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    final state = ref.read(searchNotifierProvider);
    _nameController = TextEditingController(text: state.productName ?? '');
    _priceController = TextEditingController(
      text: state.usedPrice != null ? state.usedPrice.toString() : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('상품 확인'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline,
                          color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: const TextStyle(
                              color: Colors.orange, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              const Text(
                '상품명',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: '예) 아이폰 15 Pro 256GB',
                  suffixIcon: Icon(Icons.edit, size: 18, color: Colors.grey),
                ),
                textInputAction: TextInputAction.next,
                onChanged: (value) {
                  ref
                      .read(searchNotifierProvider.notifier)
                      .setProductName(value);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                '중고 판매가',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  hintText: '예) 800000',
                  suffixText: '원',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (value) {
                  final price = int.tryParse(value);
                  if (price != null) {
                    ref
                        .read(searchNotifierProvider.notifier)
                        .setUsedPrice(price);
                  }
                },
              ),
              const SizedBox(height: 12),
              Text(
                '중고 판매가를 입력하면 새 상품과 가격을 비교해드려요',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: _canSearch() ? _onSearch : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  disabledBackgroundColor: Colors.grey[200],
                ),
                child: const Text(
                  '검색하기',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _canSearch() {
    return _nameController.text.trim().isNotEmpty;
  }

  void _onSearch() {
    final notifier = ref.read(searchNotifierProvider.notifier);
    notifier.setProductName(_nameController.text.trim());
    final price = int.tryParse(_priceController.text);
    if (price != null) {
      notifier.setUsedPrice(price);
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoadingScreen()),
    );

    notifier.search();
  }
}
