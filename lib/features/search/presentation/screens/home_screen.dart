import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../application/search_notifier.dart';
import '../../../../core/utils/image_compressor.dart';
import 'loading_screen.dart';
import 'confirm_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              _buildLogo(),
              const SizedBox(height: 12),
              const Text(
                '중고 가격, 새 상품이랑 비교해드려요',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 60),
              _buildPhotoButton(context, ref),
              const SizedBox(height: 16),
              _buildTextButton(context, ref),
              const Spacer(),
              _buildEmptyState(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFF1B6CA8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.price_check,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'RealPrice',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B6CA8),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoButton(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () => _pickImage(context, ref),
      icon: const Icon(Icons.camera_alt, size: 22),
      label: const Text(
        '📷 사진으로 검색',
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildTextButton(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () {
        ref.read(searchNotifierProvider.notifier).reset();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ConfirmScreen()),
        );
      },
      icon: const Icon(Icons.keyboard, size: 20, color: Color(0xFF1B6CA8)),
      label: const Text(
        '⌨️ 상품명으로 검색',
        style: TextStyle(
          fontSize: 15,
          color: Color(0xFF1B6CA8),
          fontWeight: FontWeight.w500,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        side: const BorderSide(color: Color(0xFF1B6CA8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        Icon(Icons.search_off, size: 48, color: Colors.grey[300]),
        const SizedBox(height: 12),
        Text(
          '최근 검색 기록이 없어요',
          style: TextStyle(color: Colors.grey[400], fontSize: 14),
        ),
      ],
    );
  }

  Future<void> _pickImage(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final source = await _showImageSourceDialog(context);
    if (source == null) return;

    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile == null) return;

    final bytes = await pickedFile.readAsBytes();
    final compressed = await ImageCompressor.compress(bytes);

    if (!context.mounted) return;

    ref.read(searchNotifierProvider.notifier).reset();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoadingScreen(imageBytes: compressed),
      ),
    );
  }

  Future<ImageSource?> _showImageSourceDialog(BuildContext context) async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '사진 선택',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF1B6CA8)),
              title: const Text('갤러리에서 선택'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF1B6CA8)),
              title: const Text('카메라로 촬영'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}
