import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/messenger_icon.dart';
import '../../cart/providers/cart_provider.dart';
import '../../chat/providers/chat_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../models/product_model.dart';
import '../../../auth/providers/auth_provider.dart';

// Product detail provider

final productDetailProvider =
    FutureProvider.family<ProductModel?, String>((ref, id) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final response = await client
        .from('products')
        .select('*, profiles(full_name), categories(name)')
        .eq('id', id)
        .single();
    return ProductModel.fromJson(response);
  } catch (e) {
    return null;
  }
});

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    final isInCart = ref.watch(
      cartProvider.select(
        (state) =>
            state.valueOrNull
                ?.any((i) => i.productId == widget.productId) ??
            false,
      ),
    );

    final isWishlisted = ref.watch(isWishlistedProvider(widget.productId));

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => BazarioErrorWidget(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(productDetailProvider(widget.productId)),
        ),
        data: (product) {
          if (product == null) {
            return const BazarioErrorWidget(message: 'পণ্যটি পাওয়া যায়নি।');
          }
          return CustomScrollView(
            slivers: [
              // Image section
              SliverToBoxAdapter(
                child: _ImageSection(
                  product: product,
                  selectedIndex: _selectedImageIndex,
                  onImageSelected: (i) =>
                      setState(() => _selectedImageIndex = i),
                  isWishlisted: isWishlisted,
                  onWishlistToggle: () =>
                      ref.read(wishlistProvider.notifier).toggleWishlist(product),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & stock
                      Row(
                        children: [
                          if (product.categoryName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                product.categoryName!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          const Spacer(),
                          StatusBadge(
                            status:
                                product.isInStock ? 'active' : 'inactive',
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Title
                      Text(
                        product.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                          height: 1.3,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Rating
                      Row(
                        children: [
                          StarRating(rating: product.rating),
                          const SizedBox(width: 6),
                          Text(
                            '${product.rating.toStringAsFixed(1)} (${product.reviewCount} রিভিউ)',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Price
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${AppConstants.currencySymbol}${product.effectivePrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppConstants.currencySymbol}${product.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textHintLight,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Text(
                                  '${product.discountPercent}% ছাড়',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Quantity selector
                      Row(
                        children: [
                          Text(
                            'পরিমাণ:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const Spacer(),
                          _QuantitySelector(
                            quantity: _quantity,
                            maxStock: product.stock,
                            onChanged: (q) => setState(() => _quantity = q),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Description
                      Text(
                        'বিবরণ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Seller Card with Direct Message Button
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.cardDark
                              : AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  (product.sellerName != null && product.sellerName!.isNotEmpty)
                                      ? product.sellerName![0].toUpperCase()
                                      : 'S',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (product.sellerName != null && product.sellerName!.isNotEmpty)
                                        ? product.sellerName!
                                        : 'অফিসিয়াল সেলার',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.textPrimaryDark
                                          : AppColors.textPrimaryLight,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  const Row(
                                    children: [
                                      Icon(Icons.verified_rounded, size: 14, color: AppColors.success),
                                      SizedBox(width: 4),
                                      Text(
                                        'ভেরিফাইড বিক্রেতা',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                final sName = (product.sellerName != null && product.sellerName!.isNotEmpty)
                                    ? product.sellerName!
                                    : 'বিক্রেতা';
                                final convId = ref
                                    .read(chatConversationsProvider.notifier)
                                    .getOrCreateConversationForSeller(
                                      sellerId: product.sellerId,
                                      sellerName: sName,
                                    );
                                context.push('/messages/$convId?name=${Uri.encodeComponent(sName)}');
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const MessengerIcon(size: 15, color: Colors.white),
                              label: const Text('মেসেজ দিন', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Reviews & Ratings Section
                      _ReviewsSection(product: product),

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: productAsync.valueOrNull != null
          ? _BottomActionBar(
              product: productAsync.value!,
              quantity: _quantity,
              isInCart: isInCart,
            )
          : null,
    );
  }
}

class _ImageSection extends StatelessWidget {
  final ProductModel product;
  final int selectedIndex;
  final void Function(int) onImageSelected;
  final bool isWishlisted;
  final VoidCallback onWishlistToggle;

  const _ImageSection({
    required this.product,
    required this.selectedIndex,
    required this.onImageSelected,
    required this.isWishlisted,
    required this.onWishlistToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main image
        SizedBox(
          height: 340,
          width: double.infinity,
          child: product.images.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: product.images[selectedIndex],
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: AppColors.backgroundLight,
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.backgroundLight,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      size: 64,
                      color: AppColors.textHintLight,
                    ),
                  ),
                )
              : Container(
                  color: AppColors.backgroundLight,
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 80,
                    color: AppColors.textHintLight,
                  ),
                ),
        ),

        // Back button
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                    ),
                  ),
                ),
                _WishlistHeartButton(
                  isWishlisted: isWishlisted,
                  onToggle: onWishlistToggle,
                ),
              ],
            ),
          ),
        ),

        // Thumbnail row
        if (product.images.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                product.images.length,
                (i) => GestureDetector(
                  onTap: () => onImageSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: i == selectedIndex ? 32 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == selectedIndex
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final int maxStock;
  final void Function(int) onChanged;

  const _QuantitySelector({
    required this.quantity,
    required this.maxStock,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QtyButton(
          icon: Icons.remove_rounded,
          onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '$quantity',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        _QtyButton(
          icon: Icons.add_rounded,
          onTap: quantity < maxStock ? () => onChanged(quantity + 1) : null,
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primaryContainer : AppColors.dividerLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.primary : AppColors.textHintLight,
        ),
      ),
    );
  }
}

class _WishlistHeartButton extends StatefulWidget {
  final bool isWishlisted;
  final VoidCallback onToggle;

  const _WishlistHeartButton({
    required this.isWishlisted,
    required this.onToggle,
  });

  @override
  State<_WishlistHeartButton> createState() => _WishlistHeartButtonState();
}

class _WishlistHeartButtonState extends State<_WishlistHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.35)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.35, end: 1.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 50,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    _controller.forward(from: 0.0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Icon(
            widget.isWishlisted
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: 20,
            color: widget.isWishlisted
                ? AppColors.error
                : AppColors.textSecondaryLight,
          ),
        ),
      ),
    );
  }
}

class _AnimatedCartButton extends StatefulWidget {
  final bool isInCart;
  final bool isEnabled;
  final VoidCallback onToggle;

  const _AnimatedCartButton({
    required this.isInCart,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  State<_AnimatedCartButton> createState() => _AnimatedCartButtonState();
}

class _AnimatedCartButtonState extends State<_AnimatedCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.91)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.91, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.isEnabled) return;
    HapticFeedback.lightImpact();
    _controller.forward(from: 0.0);
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inCart = widget.isInCart;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: SizedBox(
        height: 50,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: inCart
                ? (isDark
                    ? AppColors.primary.withValues(alpha: 0.20)
                    : AppColors.primaryContainer)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: inCart
                  ? AppColors.primary
                  : (isDark ? AppColors.dividerDark : AppColors.primary),
              width: inCart ? 1.8 : 1.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _handleTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: child,
                      ),
                      child: Icon(
                        inCart
                            ? Icons.shopping_cart_rounded
                            : Icons.shopping_cart_outlined,
                        key: ValueKey<bool>(inCart),
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        inCart ? 'কার্টে আছে' : 'কার্টে যোগ করুন',
                        key: ValueKey<bool>(inCart),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomActionBar extends ConsumerWidget {
  final ProductModel product;
  final int quantity;
  final bool isInCart;

  const _BottomActionBar({
    required this.product,
    required this.quantity,
    required this.isInCart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
          ),
        ),
      ),
      child: Row(
        children: [
          // Add to cart animated bounce button with toggle
          Expanded(
            child: _AnimatedCartButton(
              isInCart: isInCart,
              isEnabled: product.isInStock,
              onToggle: () async {
                if (isInCart) {
                  await ref
                      .read(cartProvider.notifier)
                      .removeItem(product.id);
                } else {
                  await ref.read(cartProvider.notifier).addToCart(
                        product.id,
                        quantity: quantity,
                        product: product,
                      );
                }
              },
            ),
          ),
          const SizedBox(width: 12),

          // Buy now
          Expanded(
            child: ElevatedButton(
              onPressed: product.isInStock
                  ? () async {
                      if (!isInCart) {
                        await ref.read(cartProvider.notifier).addToCart(
                              product.id,
                              quantity: quantity,
                              product: product,
                            );
                      }
                      if (context.mounted) {
                        context.push(AppRoutes.checkout);
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('এখনই কিনুন'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends ConsumerStatefulWidget {
  final ProductModel product;
  const _ReviewsSection({required this.product});

  @override
  ConsumerState<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<_ReviewsSection> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    try {
      final client = ref.read(supabaseClientProvider);
      final response = await client
          .from('reviews')
          .select('id, rating, comment, user_name, created_at')
          .eq('product_id', widget.product.id)
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _reviews = (response as List).map((r) {
            final userName = (r['user_name'] as String?)?.trim();
            final createdAt = r['created_at'] != null
                ? r['created_at'].toString().split('T').first
                : '';
            return {
              'name': (userName != null && userName.isNotEmpty)
                  ? userName
                  : 'সম্মানিত ক্রেতা',
              'rating': (r['rating'] as num?)?.toInt() ?? 5,
              'comment': r['comment'] as String? ?? '',
              'date': createdAt.isNotEmpty ? createdAt : 'সম্প্রতি',
            };
          }).toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _reviews = [];
          _isLoading = false;
        });
      }
    }
  }

  void _showWriteReviewDialog() {
    int selectedRating = 5;
    final commentCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.read(currentUserProvider);
    final reviewerName =
        user?.userMetadata?['full_name'] as String? ?? 'ক্রেতা';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.dividerDark
                            : AppColors.dividerLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'আপনার মতামত ও রিভিউ লিখুন',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'রেটিং নির্বাচন করুন:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(
                          star <= selectedRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () =>
                            setModalState(() => selectedRating = star),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: commentCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'পণ্যটির গুণগত মান সম্পর্কে কিছু লিখুন...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final comment = commentCtrl.text.trim();
                        if (comment.isEmpty) return;

                        setState(() {
                          _reviews.insert(0, {
                            'name': reviewerName,
                            'rating': selectedRating,
                            'comment': comment,
                            'date': 'এইমাত্র',
                          });
                        });
                        Navigator.pop(ctx);

                        if (user != null) {
                          try {
                            final client = ref.read(supabaseClientProvider);
                            await client.from('reviews').insert({
                              'product_id': widget.product.id,
                              'user_id': user.id,
                              'user_name': reviewerName,
                              'rating': selectedRating,
                              'comment': comment,
                            });
                            ref.invalidate(productDetailProvider(widget.product.id));
                          } catch (e) {
                            debugPrint('Error inserting review: $e');
                          }
                        }

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('আপনার রিভিউ সফলভাবে যুক্ত হয়েছে! ধন্যবাদ।'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'সাবমিট করুন',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'রিভিউ ও রেটিং (${_reviews.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              TextButton.icon(
                onPressed: _showWriteReviewDialog,
                icon: const Icon(Icons.rate_review_outlined, size: 16),
                label: const Text('রিভিউ দিন'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rating summary
          Row(
            children: [
              Text(
                widget.product.rating.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StarRating(rating: widget.product.rating, size: 18),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.product.reviewCount + _reviews.length} টি রেটিং এর ভিত্তিতে',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textHintDark
                          : AppColors.textHintLight,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 24),

          // Review list
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (_reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'এখনো কোনো রিভিউ দেওয়া হয়নি। প্রথম রিভিউ দিন!',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                  ),
                ),
              ),
            )
          else
            ..._reviews.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            r['name']?.toString() ?? 'ক্রেতা',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 3),
                          const Text(
                            'ভেরিফাইড',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        r['date']?.toString() ?? '',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.textHintDark
                              : AppColors.textHintLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  StarRating(
                    rating: (r['rating'] as num?)?.toDouble() ?? 5.0,
                    size: 14,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r['comment']?.toString() ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
