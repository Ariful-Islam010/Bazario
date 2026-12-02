import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

final adminCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final res = await client.from('categories').select().order('name');
  return (res as List).map((e) => e as Map<String, dynamic>).toList();
});

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}
class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final _nameCtrl = TextEditingController();
  final _iconCtrl = TextEditingController();
  bool _isSaving = false;

  Future<void> _addCategory() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    final client = ref.read(adminSupabaseClientProvider);
    await client.from('categories').insert({'name': _nameCtrl.text.trim(), 'icon_name': _iconCtrl.text.trim().isEmpty ? 'category' : _iconCtrl.text.trim()});
    _nameCtrl.clear(); _iconCtrl.clear();
    ref.invalidate(adminCategoriesProvider);
    if (mounted) setState(() => _isSaving = false);
  }

  @override Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(adminCategoriesProvider);
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        elevation: 0,
        title: const Text('ক্যাটাগরি ব্যবস্থাপনা', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: Container(
          padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AdminColors.divider)),
          child: Column(children: [
            const Text('নতুন ক্যাটাগরি', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            TextFormField(controller: _nameCtrl, style: const TextStyle(color: AdminColors.textPrimary), decoration: const InputDecoration(labelText: 'ক্যাটাগরির নাম', hintText: 'ইলেকট্রনিক্স')),
            const SizedBox(height: 10),
            TextFormField(controller: _iconCtrl, style: const TextStyle(color: AdminColors.textPrimary), decoration: const InputDecoration(labelText: 'আইকন নাম (ঐচ্ছিক)', hintText: 'electronics')),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, height: 44, child: ElevatedButton(onPressed: _isSaving ? null : _addCategory, child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('যোগ করুন'))),
          ]),
        )),
        Expanded(child: categoriesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AdminColors.error))),
          data: (cats) => ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: cats.length,
            itemBuilder: (_, i) {
              final c = cats[i];
              return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AdminColors.divider)),
                child: Row(children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: AdminColors.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.category_rounded, color: AdminColors.primary, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(c['name'] as String? ?? '', style: const TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w600))),
                  IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.error, size: 20),
                      onPressed: () async {
                        final client = ref.read(adminSupabaseClientProvider);
                        await client.from('categories').delete().eq('id', c['id']);
                        ref.invalidate(adminCategoriesProvider);
                      }),
                ]),
              );
            },
          ),
        )),
      ]),
    );
  }
}
