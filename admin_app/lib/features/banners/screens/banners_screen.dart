import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/admin_theme.dart';
import '../../auth/providers/admin_auth_provider.dart';

final adminBannersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final client = ref.watch(adminSupabaseClientProvider);
  final res = await client.from('banners').select().order('created_at', ascending: false);
  return (res as List).map((e) => e as Map<String, dynamic>).toList();
});

class BannersScreen extends ConsumerStatefulWidget {
  const BannersScreen({super.key});
  @override ConsumerState<BannersScreen> createState() => _BannersScreenState();
}
class _BannersScreenState extends ConsumerState<BannersScreen> {
  final _titleCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  bool _isSaving = false;

  Future<void> _add() async {
    if (_titleCtrl.text.trim().isEmpty || _imageUrlCtrl.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    final client = ref.read(adminSupabaseClientProvider);
    await client.from('banners').insert({'title': _titleCtrl.text.trim(), 'image_url': _imageUrlCtrl.text.trim(), 'is_active': true});
    _titleCtrl.clear(); _imageUrlCtrl.clear();
    ref.invalidate(adminBannersProvider);
    if(mounted) setState(() => _isSaving = false);
  }

  @override Widget build(BuildContext context) {
    final bannersAsync = ref.watch(adminBannersProvider);
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.surface,
        elevation: 0,
        title: const Text('ব্যানার ব্যবস্থাপনা', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: Container(
          padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AdminColors.divider)),
          child: Column(children: [
            const Text('নতুন ব্যানার', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            TextFormField(controller: _titleCtrl, style: const TextStyle(color: AdminColors.textPrimary), decoration: const InputDecoration(labelText: 'ব্যানারের শিরোনাম', hintText: 'গ্রীষ্মকালীন সেল')),
            const SizedBox(height: 10),
            TextFormField(controller: _imageUrlCtrl, style: const TextStyle(color: AdminColors.textPrimary), decoration: const InputDecoration(labelText: 'ছবির URL', hintText: 'https://...')),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, height: 44, child: ElevatedButton(onPressed: _isSaving ? null : _add, child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('ব্যানার যোগ করুন'))),
          ]),
        )),
        Expanded(child: bannersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString(), style: const TextStyle(color: AdminColors.error))),
          data: (banners) => banners.isEmpty
              ? const Center(child: Text('কোনো ব্যানার নেই।', style: TextStyle(color: AdminColors.textSecondary)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: banners.length,
                  itemBuilder: (_, i) {
                    final b = banners[i];
                    final active = b['is_active'] as bool? ?? true;
                    return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AdminColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AdminColors.divider)),
                      child: Row(children: [
                        Container(width: 60, height: 40, decoration: BoxDecoration(color: AdminColors.surfaceVariant, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.image_rounded, color: AdminColors.textSecondary)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(b['title'] as String? ?? '', style: const TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(b['image_url'] as String? ?? '', style: const TextStyle(color: AdminColors.textSecondary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ])),
                        Switch(value: active, activeThumbColor: AdminColors.success,
                            onChanged: (v) async {
                              final client = ref.read(adminSupabaseClientProvider);
                              await client.from('banners').update({'is_active': v}).eq('id', b['id']);
                              ref.invalidate(adminBannersProvider);
                            }),
                        IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AdminColors.error, size: 20),
                            onPressed: () async {
                              final client = ref.read(adminSupabaseClientProvider);
                              await client.from('banners').delete().eq('id', b['id']);
                              ref.invalidate(adminBannersProvider);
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
