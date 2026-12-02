import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../home/providers/home_provider.dart';
import '../../home/widgets/product_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late TextEditingController _searchCtrl;
  Timer? _debounce;
  String _query = '';
  List<String> _recentSearches = [];

  static const List<String> _popularSuggestions = [
    'টি-শার্ট',
    'স্মার্টফোন',
    'ঘড়ি',
    'হেডফোন',
    'ল্যাপটপ',
    'জুতা',
    'ব্যাগ',
    'ক্যামেরা',
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.initialQuery);
    _query = widget.initialQuery ?? '';
    _loadRecentSearches();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _recentSearches = prefs.getStringList('recent_searches') ?? [];
      });
    }
  }

  Future<void> _saveSearch(String term) async {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = List<String>.from(_recentSearches);
    list.remove(trimmed);
    list.insert(0, trimmed);
    if (list.length > 8) list.removeLast();
    await prefs.setStringList('recent_searches', list);
    if (mounted) {
      setState(() => _recentSearches = list);
    }
  }

  Future<void> _clearSearches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent_searches');
    if (mounted) {
      setState(() => _recentSearches = []);
    }
  }

  Future<void> _removeSearch(String term) async {
    final prefs = await SharedPreferences.getInstance();
    final list = List<String>.from(_recentSearches)..remove(term);
    await prefs.setStringList('recent_searches', list);
    if (mounted) {
      setState(() => _recentSearches = list);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        final val = value.trim();
        setState(() => _query = val);
        if (val.isNotEmpty) {
          _saveSearch(val);
        }
      }
    });
  }

  void _selectSearchTerm(String term) {
    _searchCtrl.text = term;
    setState(() => _query = term);
    _saveSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _searchCtrl,
            autofocus: widget.initialQuery == null || widget.initialQuery!.isEmpty,
            onChanged: _onSearchChanged,
            onSubmitted: (val) {
              final trimmed = val.trim();
              if (trimmed.isNotEmpty) {
                _saveSearch(trimmed);
                setState(() => _query = trimmed);
              }
            },
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
            decoration: InputDecoration(
              hintText: 'পণ্য খুঁজুন...',
              filled: true,
              fillColor: isDark ? AppColors.cardDark : AppColors.backgroundLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: _query.isEmpty
          ? _EmptySearch(
              recentSearches: _recentSearches,
              popularSuggestions: _popularSuggestions,
              onSelectTerm: _selectSearchTerm,
              onRemoveTerm: _removeSearch,
              onClearAll: _clearSearches,
            )
          : _SearchResults(query: _query),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final List<String> recentSearches;
  final List<String> popularSuggestions;
  final ValueChanged<String> onSelectTerm;
  final ValueChanged<String> onRemoveTerm;
  final VoidCallback onClearAll;

  const _EmptySearch({
    required this.recentSearches,
    required this.popularSuggestions,
    required this.onSelectTerm,
    required this.onRemoveTerm,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.history_rounded, size: 18, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text(
                      'সাম্প্রতিক অনুসন্ধান',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: onClearAll,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.error,
                  ),
                  child: const Text('সব মুছুন', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recentSearches.map((term) {
                return InputChip(
                  label: Text(term, style: const TextStyle(fontSize: 13)),
                  backgroundColor: isDark ? AppColors.cardDark : AppColors.cardLight,
                  deleteIcon: const Icon(Icons.close_rounded, size: 14),
                  onDeleted: () => onRemoveTerm(term),
                  onPressed: () => onSelectTerm(term),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
          const Row(
            children: [
              Icon(Icons.trending_up_rounded, size: 18, color: AppColors.secondary),
              SizedBox(width: 6),
              Text(
                'জনপ্রিয় অনুসন্ধান',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popularSuggestions.map((term) {
              return ActionChip(
                label: Text(term, style: const TextStyle(fontSize: 13)),
                backgroundColor: isDark
                    ? AppColors.primaryLight.withValues(alpha: 0.1)
                    : AppColors.primaryContainer,
                onPressed: () => onSelectTerm(term),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide.none,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  final String query;
  const _SearchResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(searchProductsProvider(query));

    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => BazarioErrorWidget(message: e.toString()),
      data: (products) {
        if (products.isEmpty) {
          return BazarioEmptyWidget(
            title: '"$query" পাওয়া যায়নি',
            subtitle: 'অন্য কীওয়ার্ড দিয়ে চেষ্টা করুন।',
            icon: Icons.search_off_rounded,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                '${products.length}টি ফলাফল পাওয়া গেছে',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.7,
                ),
                itemCount: products.length,
                itemBuilder: (_, i) => ProductCard(product: products[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}
