import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/providers/auth_provider.dart';
import '../models/category_model.dart';
import '../../product/models/product_model.dart';

// --- Banner Provider ---
final bannersProvider = FutureProvider<List<BannerModel>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('banners')
        .select()
        .eq('is_active', true)
        .order('created_at');
    final list = (response as List)
        .map((e) => BannerModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

class BannerModel {
  final String id;
  final String title;
  final String imageUrl;
  final String? linkCategoryId;
  final bool isActive;

  const BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.linkCategoryId,
    this.isActive = true,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['image_url'] as String,
      linkCategoryId: json['link_category_id'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

// --- Categories Provider ---
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('categories')
        .select('*')
        .order('name');
    final list = (response as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

// --- Featured Products Provider ---
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('products')
        .select('*, profiles(full_name), categories(name)')
        .eq('is_featured', true)
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(10);
    final list = (response as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

// --- All Products Provider ---
final allProductsProvider =
    FutureProvider.family<List<ProductModel>, ProductFilter>((ref, filter) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    // Build filter conditions
    String? categoryId = filter.categoryId;
    double? minPrice = filter.minPrice;
    double? maxPrice = filter.maxPrice;
    bool ascending = filter.sortBy == SortBy.priceAsc;
    String orderCol;
    switch (filter.sortBy) {
      case SortBy.priceAsc:
      case SortBy.priceDesc:
        orderCol = 'price';
        break;
      case SortBy.rating:
        orderCol = 'rating';
        break;
      default:
        orderCol = 'created_at';
        ascending = false;
    }

    var baseQuery = client
        .from('products')
        .select('*, profiles(full_name), categories(name)')
        .eq('is_active', true);

    if (categoryId != null) baseQuery = baseQuery.eq('category_id', categoryId);
    if (minPrice != null) baseQuery = baseQuery.gte('price', minPrice);
    if (maxPrice != null) baseQuery = baseQuery.lte('price', maxPrice);

    final response = await baseQuery
        .order(orderCol, ascending: ascending)
        .range(
          filter.page * filter.pageSize,
          (filter.page + 1) * filter.pageSize - 1,
        );

    final list = (response as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

// --- Search Provider ---
final searchProductsProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, query) async {
  if (query.trim().isEmpty) return [];
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('products')
        .select('*, profiles(full_name), categories(name)')
        .eq('is_active', true)
        .ilike('title', '%${query.trim()}%')
        .limit(30);
    final list = (response as List)
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return list;
  } catch (e) {
    return [];
  }
});

// --- Filter State ---
enum SortBy { newest, priceAsc, priceDesc, rating }

class ProductFilter {
  final String? categoryId;
  final double? minPrice;
  final double? maxPrice;
  final SortBy sortBy;
  final int page;
  final int pageSize;

  const ProductFilter({
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.sortBy = SortBy.newest,
    this.page = 0,
    this.pageSize = 20,
  });

  ProductFilter copyWith({
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    SortBy? sortBy,
    int? page,
  }) {
    return ProductFilter(
      categoryId: categoryId ?? this.categoryId,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
      page: page ?? this.page,
      pageSize: pageSize,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductFilter &&
          categoryId == other.categoryId &&
          minPrice == other.minPrice &&
          maxPrice == other.maxPrice &&
          sortBy == other.sortBy &&
          page == other.page;

  @override
  int get hashCode => Object.hash(
    categoryId,
    minPrice,
    maxPrice,
    sortBy,
    page,
  );
}

final productFilterProvider =
    StateNotifierProvider<ProductFilterNotifier, ProductFilter>(
      (ref) => ProductFilterNotifier(),
    );

class ProductFilterNotifier extends StateNotifier<ProductFilter> {
  ProductFilterNotifier() : super(const ProductFilter());

  void setCategory(String? id) =>
      state = state.copyWith(categoryId: id, page: 0);
  void setSortBy(SortBy sort) =>
      state = state.copyWith(sortBy: sort, page: 0);
  void setPriceRange(double? min, double? max) =>
      state = ProductFilter(
        categoryId: state.categoryId,
        minPrice: min,
        maxPrice: max,
        sortBy: state.sortBy,
        page: 0,
      );
  void nextPage() => state = state.copyWith(page: state.page + 1);
  void reset() => state = const ProductFilter();
}
