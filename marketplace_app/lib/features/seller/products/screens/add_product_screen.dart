import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/validators/form_validators.dart';
import '../../../../shared/widgets/bazario_text_field.dart';
import '../../../../shared/widgets/bazario_button.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/home/providers/home_provider.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final List<String> _pickedImages = [];
  final ImagePicker _picker = ImagePicker();
  String? _selectedCategoryId;
  bool _isSaving = false;
  String _saveStatus = '';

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
        final List<XFile> images = await _picker.pickMultiImage(
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        );
        if (images.isNotEmpty) {
          setState(() {
            _pickedImages.addAll(images.map((img) => img.path));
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
            _pickedImages.add(image.path);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ছবি নির্বাচন করতে সমস্যা হয়েছে: $e')),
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
                  _SourceButton(
                    icon: Icons.photo_camera_rounded,
                    label: 'ক্যামেরা',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  _SourceButton(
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
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('পণ্য আপলোড করতে অনুগ্রহ করে সেলার হিসেবে লগইন করুন।'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('অনুগ্রহ করে ক্যাটাগরি নির্বাচন করুন।'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    if (_pickedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('কমপক্ষে একটি পণ্যের ছবি যুক্ত করুন।'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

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

    setState(() {
      _isSaving = true;
      _saveStatus = 'ছবি প্রস্তুত করা হচ্ছে...';
    });
    try {
      final user = ref.read(currentUserProvider);
      final client = ref.read(supabaseClientProvider);
      final storage = ref.read(storageServiceProvider);

      // Upload local images to Supabase Storage with resilient step-by-step progress
      final List<String> uploadedUrls = [];
      for (int i = 0; i < _pickedImages.length; i++) {
        final imgPath = _pickedImages[i];
        if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
          uploadedUrls.add(imgPath);
        } else {
          final file = File(imgPath);
          if (file.existsSync()) {
            if (mounted) {
              setState(() => _saveStatus = 'ছবি (${i + 1}/${_pickedImages.length}) আপলোড হচ্ছে...');
            }
            try {
              final publicUrl = await storage.uploadImage(
                file: file,
                bucket: 'products',
                folder: user?.id ?? 'seller',
              );
              if (publicUrl != null) {
                uploadedUrls.add(publicUrl);
              } else {
                uploadedUrls.add(imgPath);
              }
            } catch (imgErr) {
              debugPrint('Image upload note: $imgErr');
              uploadedUrls.add(imgPath);
            }
          }
        }
      }

      if (mounted) {
        setState(() => _saveStatus = 'তথ্য সংরক্ষণ করা হচ্ছে...');
      }

      await client.from('products').insert({
        'seller_id': user?.id ?? 'mock-seller-id',
        'category_id': _selectedCategoryId,
        'title': _titleCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': double.parse(_priceCtrl.text.trim()),
        'discount_price': _discountCtrl.text.trim().isNotEmpty
            ? double.tryParse(_discountCtrl.text.trim())
            : null,
        'stock': int.parse(_stockCtrl.text.trim()),
        'images': uploadedUrls.isNotEmpty ? uploadedUrls : _pickedImages,
        'is_active': true,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('পণ্য সফলভাবে প্রকাশ করা হয়েছে'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('পণ্য যোগ করতে ব্যর্থ: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('নতুন পণ্য যোগ করুন'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image Picker Section
              Text(
                'পণ্যের ছবি *',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),

              if (_pickedImages.isEmpty)
                GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.dividerDark : AppColors.primary.withValues(alpha: 0.4),
                        style: BorderStyle.solid,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_a_photo_outlined,
                            size: 28,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'মোবাইল থেকে পণ্যের ছবি যোগ করুন',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ক্যামেরা অথবা গ্যালারি থেকে নির্বাচন করুন',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.textHintDark : AppColors.textHintLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _pickedImages.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      if (index == _pickedImages.length) {
                        // Add more button
                        return GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: Container(
                            width: 100,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_rounded, color: AppColors.primary, size: 28),
                                SizedBox(height: 4),
                                Text('আরো যোগ করুন', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        );
                      }

                      final path = _pickedImages[index];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 100,
                              height: 110,
                              color: isDark ? AppColors.cardDark : AppColors.backgroundLight,
                              child: path.startsWith('http')
                                  ? CachedNetworkImage(imageUrl: path, fit: BoxFit.cover)
                                  : Image.file(File(path), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _pickedImages.removeAt(index);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                            ),
                          ),
                          if (index == 0)
                            Positioned(
                              bottom: 4,
                              left: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'মেইন ছবি',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

              const SizedBox(height: 20),

              // Title
              BazarioTextField(
                controller: _titleCtrl,
                label: 'পণ্যের নাম *',
                prefixIcon: Icons.label_outline_rounded,
                validator: FormValidators.validateProductTitle,
              ),
              const SizedBox(height: 12),

              // Description
              BazarioTextField(
                controller: _descCtrl,
                label: 'বিবরণ *',
                prefixIcon: Icons.description_outlined,
                validator: FormValidators.validateDescription,
                maxLines: 4,
              ),
              const SizedBox(height: 12),

              // Category dropdown
              categoriesAsync.when(
                loading: () => const CircularProgressIndicator(),
                error: (_, __) => const SizedBox(),
                data: (cats) => DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'ক্যাটাগরি *',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: cats
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategoryId = v),
                  validator: (v) => v == null ? 'ক্যাটাগরি নির্বাচন করুন' : null,
                ),
              ),
              const SizedBox(height: 12),

              // Price & Discount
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

              // Stock
              BazarioTextField(
                controller: _stockCtrl,
                label: 'স্টক পরিমাণ *',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.inventory_outlined,
                validator: FormValidators.validateStock,
              ),

              const SizedBox(height: 32),

              BazarioButton(
                label: _isSaving && _saveStatus.isNotEmpty ? _saveStatus : 'পণ্য প্রকাশ করুন',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _save,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SourceButton({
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
