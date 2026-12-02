import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/home_provider.dart';
import '../widgets/product_card.dart';

class CategoryProductsScreen extends ConsumerWidget {
  final String categoryId;
  final String categoryName;
  const CategoryProductsScreen({super.key, required this.categoryId, required this.categoryName});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ProductFilter(categoryId: categoryId);
    final productsAsync = ref.watch(allProductsProvider(filter));
    return Scaffold(
      appBar: AppBar(title: Text(categoryName), leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.pop())),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => BazarioErrorWidget(message: e.toString(), onRetry: () => ref.invalidate(allProductsProvider(filter))),
        data: (products) {
          if (products.isEmpty) return const BazarioEmptyWidget(title: 'কোনো পণ্য নেই', subtitle: 'এই ক্যাটাগরিতে এখনো কোনো পণ্য নেই।', icon: Icons.inventory_2_outlined);
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.7),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(product: products[i]),
          );
        },
      ),
    );
  }
}
