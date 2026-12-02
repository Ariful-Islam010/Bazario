import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../auth/providers/auth_provider.dart';

class AddressModel {
  final String id;
  final String fullName;
  final String phone;
  final String addressLine;
  final String area;
  final String city;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.addressLine,
    required this.area,
    required this.city,
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      addressLine: json['address_line'] as String? ?? '',
      area: json['area'] as String? ?? '',
      city: json['city'] as String? ?? '',
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson(String userId) {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'phone': phone,
      'address_line': addressLine,
      'area': area,
      'city': city,
      'is_default': isDefault,
    };
  }

  AddressModel copyWith({bool? isDefault}) {
    return AddressModel(
      id: id,
      fullName: fullName,
      phone: phone,
      addressLine: addressLine,
      area: area,
      city: city,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

final userAddressesProvider =
    StateNotifierProvider<UserAddressesNotifier, AsyncValue<List<AddressModel>>>(
  (ref) => UserAddressesNotifier(ref),
);

class UserAddressesNotifier extends StateNotifier<AsyncValue<List<AddressModel>>> {
  final Ref _ref;

  UserAddressesNotifier(this._ref) : super(const AsyncValue.data([])) {
    loadAddresses();
  }

  Future<void> loadAddresses() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      if (state.valueOrNull == null) {
        state = const AsyncValue.data([]);
      }
      return;
    }

    try {
      final client = _ref.read(supabaseClientProvider);
      final res = await client
          .from('addresses')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final list = (res as List)
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
      state = AsyncValue.data(list);
    } catch (e) {
      debugPrint('Load addresses error: $e');
      if (state.valueOrNull == null) {
        state = const AsyncValue.data([]);
      }
    }
  }

  Future<void> addAddress(AddressModel address) async {
    final current = state.valueOrNull ?? [];
    var updated = List<AddressModel>.from(current);

    if (address.isDefault) {
      updated = updated.map((a) => a.copyWith(isDefault: false)).toList();
    }
    updated.insert(0, address);
    state = AsyncValue.data(updated);

    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        if (address.isDefault) {
          await client
              .from('addresses')
              .update({'is_default': false})
              .eq('user_id', user.id);
        }
        await client.from('addresses').insert(address.toJson(user.id));
      } catch (e) {
        debugPrint('Save address remote sync note: $e');
      }
    }
  }

  Future<void> deleteAddress(String id) async {
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(current.where((a) => a.id != id).toList());

    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        await client.from('addresses').delete().eq('id', id);
      } catch (e) {
        debugPrint('Delete address remote sync note: $e');
      }
    }
  }

  Future<void> setDefaultAddress(String id) async {
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(
      current.map((a) => a.copyWith(isDefault: a.id == id)).toList(),
    );

    final user = _ref.read(currentUserProvider);
    if (user != null) {
      try {
        final client = _ref.read(supabaseClientProvider);
        await client
            .from('addresses')
            .update({'is_default': false})
            .eq('user_id', user.id);
        await client
            .from('addresses')
            .update({'is_default': true})
            .eq('id', id);
      } catch (e) {
        debugPrint('Set default address remote sync note: $e');
      }
    }
  }
}

class AddressScreen extends ConsumerWidget {
  const AddressScreen({super.key});

  void _showAddAddressDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'ঢাকা');
    bool isDefault = false;
    final formKey = GlobalKey<FormState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'নতুন ঠিকানা যোগ করুন',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: 'প্রাপকের নাম',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'নাম আবশ্যক'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'মোবাইল নম্বর',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'মোবাইল নম্বর আবশ্যক'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: addressCtrl,
                        decoration: InputDecoration(
                          labelText: 'বাসা / হোল্ডিং / রোড / ঠিকানা',
                          prefixIcon: const Icon(Icons.home_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (v) => v?.trim().isEmpty == true
                            ? 'ঠিকানা আবশ্যক'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: areaCtrl,
                              decoration: InputDecoration(
                                labelText: 'এলাকা',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) => v?.trim().isEmpty == true
                                  ? 'এলাকা আবশ্যক'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: cityCtrl,
                              decoration: InputDecoration(
                                labelText: 'শহর / জেলা',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (v) => v?.trim().isEmpty == true
                                  ? 'শহর আবশ্যক'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('ডিফল্ট ডেলিভারি ঠিকানা হিসেবে রাখুন'),
                        value: isDefault,
                        activeThumbColor: AppColors.primary,
                        onChanged: (val) => setState(() => isDefault = val),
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
                          onPressed: () {
                            if (!formKey.currentState!.validate()) return;
                            final newAddress = AddressModel(
                              id: const Uuid().v4(),
                              fullName: nameCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                              addressLine: addressCtrl.text.trim(),
                              area: areaCtrl.text.trim(),
                              city: cityCtrl.text.trim(),
                              isDefault: isDefault,
                            );
                            ref
                                .read(userAddressesProvider.notifier)
                                .addAddress(newAddress);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('ঠিকানা সফলভাবে যোগ করা হয়েছে'),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppColors.success,
                              ),
                            );
                          },
                          child: const Text(
                            'সংরক্ষণ করুন',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final addressesAsync = ref.watch(userAddressesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('আমার ডেলিভারি ঠিকানা'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: const Text('নতুন ঠিকানা'),
        onPressed: () => _showAddAddressDialog(context, ref),
      ),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (addresses) {
          if (addresses.isEmpty) {
            return BazarioEmptyWidget(
              title: 'কোনো ঠিকানা সংরক্ষিত নেই',
              subtitle: 'দ্রুত পণ্য ডেলিভারি পেতে আপনার ঠিকানা যুক্ত করুন।',
              icon: Icons.location_on_outlined,
              actionLabel: 'ঠিকানা যোগ করুন',
              onAction: () => _showAddAddressDialog(context, ref),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: addresses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (ctx, index) {
              final a = addresses[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: a.isDefault
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.dividerDark
                            : AppColors.dividerLight),
                    width: a.isDefault ? 1.8 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: a.isDefault
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.textHintDark
                                  : AppColors.textHintLight),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            a.fullName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (a.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'ডিফল্ট',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${a.addressLine}, ${a.area}, ${a.city}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ফোন: ${a.phone}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.textHintDark
                            : AppColors.textHintLight,
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (!a.isDefault)
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(userAddressesProvider.notifier)
                                  .setDefaultAddress(a.id);
                            },
                            child: const Text('ডিফল্ট করুন'),
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                            size: 20,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (dCtx) => AlertDialog(
                                title: const Text('ঠিকানা মুছে ফেলুন'),
                                content: const Text(
                                  'আপনি কি নিশ্চিতভাবে এই ঠিকানাটি মুছে ফেলতে চান?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx, false),
                                    child: const Text('না'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx, true),
                                    child: const Text(
                                      'হ্যাঁ',
                                      style: TextStyle(color: AppColors.error),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              ref
                                  .read(userAddressesProvider.notifier)
                                  .deleteAddress(a.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
