import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/validators/form_validators.dart';
import '../../../../shared/widgets/bazario_text_field.dart';
import '../../../../shared/widgets/bazario_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/product/screens/product_detail_screen.dart';

class EditProductScreen extends ConsumerStatefulWidget {
  final String productId;
  const EditProductScreen({super.key, required this.productId});

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final List<String> _images = [];
  final ImagePicker _picker = ImagePicker();
  bool _isSaving = false;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final product = await ref.read(productDetailProvider(widget.productId).future);
      if (product != null && mounted) {
        _titleCtrl.text = product.title;
        _descCtrl.text = product.description;
        _priceCtrl.text = product.price.toStringAsFixed(0);
        if (product.discountPrice != null) {
          _discountCtrl.text = product.discountPrice!.toStringAsFixed(0);
        }
        _stockCtrl.text = product.stock.toString();
        setState(() {
          _images.addAll(product.images);
          _isLoaded = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final List<XFile> picked = await _picker.pickMultiImage(
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (picked.isNotEmpty) {
          setState(() {
            _images.addAll(picked.map((img) => img.path));
          });
        }
      } else {
        final XFile? image = await _picker.pickImage(
          source: source,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (image != null) {
          setState(() {
            _images.add(image.path);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ছবি নির্বাচনে সমস্যা: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'পণ্যের ছবি আপলোড করুন',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SourceOption(
                    icon: Icons.photo_camera_rounded,
                    label: 'ক্যামেরা',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _SourceOption(
                    icon: Icons.photo_library_rounded,
                    label: 'গ্যালারি',
                    color: AppColors.secondary,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final regularPrice = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final discountVal = double.tryParse(_discountCtrl.text.trim());
    if (discountVal != null && (discountVal >= regularPrice || discountVal <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ছাড়ের মূল্য অবশ্যই ০ এর বেশি এবং আসল মূল্যের চেয়ে কম হতে হবে।'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final client = ref.read(supabaseClientProvider);
      await client.from('products').update({
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': double.parse(_priceCtrl.text.trim()),
        'discount_price': _discountCtrl.text.trim().isNotEmpty
            ? double.tryParse(_discountCtrl.text.trim())
            : null,
        'stock': int.parse(_stockCtrl.text.trim()),
        'images': _images,
      }).eq('id', widget.productId);

      ref.invalidate(productDetailProvider(widget.productId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('পণ্য সফলভাবে আপডেট হয়েছে'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('আপডেট ব্যর্থ: ${e.toString()}'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('পণ্য সম্পাদনা'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: !_isLoaded
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'পণ্যের ছবি',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),

                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _images.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          if (index == _images.length) {
                            return GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Container(
                                width: 90,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_rounded, color: AppColors.primary, size: 26),
                                    SizedBox(height: 4),
                                    Text('ছবি যোগ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            );
                          }

                          final img = _images[index];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 90,
                                  height: 100,
                                  color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                                  child: img.startsWith('http')
                                      ? CachedNetworkImage(imageUrl: img, fit: BoxFit.cover)
                                      : Image.file(File(img), fit: BoxFit.cover),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _images.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, color: Colors.white, size: 13),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    BazarioTextField(
                      controller: _titleCtrl,
                      label: 'পণ্যের নাম *',
                      prefixIcon: Icons.label_outline_rounded,
                      validator: FormValidators.validateProductTitle,
                    ),
                    const SizedBox(height: 12),

                    BazarioTextField(
                      controller: _descCtrl,
                      label: 'বিবরণ',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: BazarioTextField(
                            controller: _priceCtrl,
                            label: 'মূল্য (৳) *',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.attach_money_rounded,
                            validator: FormValidators.validatePrice,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BazarioTextField(
                            controller: _discountCtrl,
                            label: 'ছাড়ের মূল্য (৳)',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.local_offer_outlined,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) return null;
                              final disc = double.tryParse(val.trim());
                              if (disc == null) return 'সঠিক সংখ্যা দিন';
                              if (disc <= 0) return '০ এর বেশি হতে হবে';
                              final price = double.tryParse(_priceCtrl.text.trim());
                              if (price != null && disc >= price) {
                                return 'মূল্যের চেয়ে কম হতে হবে';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    BazarioTextField(
                      controller: _stockCtrl,
                      label: 'স্টক পরিমাণ *',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.inventory_outlined,
                      validator: FormValidators.validateStock,
                    ),
                    const SizedBox(height: 32),

                    BazarioButton(
                      label: 'আপডেট করুন',
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _save,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
