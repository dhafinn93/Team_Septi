import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:jahitko/core/theme/app_color.dart';
import 'package:jahitko/core/providers/catalog_provider.dart';
import 'package:jahitko/core/utils/formatters.dart';
import 'package:jahitko/data/models/clothing_model.dart';

/// Dialog untuk memulai pesanan custom (tanpa memilih dari katalog).
/// Customer memilih kategori (Batik/Kebaya) dan mengetik nama model sendiri.
/// Harga dasar mengikuti patokan kategori yang sudah diatur admin.
class CustomOrderDialog extends StatefulWidget {
  const CustomOrderDialog({super.key});

  @override
  State<CustomOrderDialog> createState() => _CustomOrderDialogState();
}

class _CustomOrderDialogState extends State<CustomOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _modelNameController = TextEditingController();

  String _category = 'Batik';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final catalogProvider = context.read<CatalogProvider>();
      if (catalogProvider.basePricesByCategory.isEmpty) {
        catalogProvider.fetchBasePricesByCategory();
      }
    });
  }

  @override
  void dispose() {
    _modelNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogProvider = context.watch<CatalogProvider>();
    final basePrices = catalogProvider.basePricesByCategory;
    final currentPrice = basePrices[_category] ?? 0;

    return AlertDialog(
      title: const Text('Pesan Jahit Custom'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih kategori pakaian',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              if (catalogProvider.isLoadingBasePrices)
                const Center(child: CircularProgressIndicator())
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: ['Batik', 'Kebaya', 'Batik Satu Set', 'Kebaya Satu Set' ].map((category) {
                    return ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      selectedColor: AppColors.paleOrange,
                      onSelected: (_) {
                        setState(() {
                          _category = category;
                        });
                      },
                    );
                  }).toList(),
                ),

              const SizedBox(height: 10),

              Text(
                'Harga dasar: ${formatRupiah(currentPrice)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.orange,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Nama model yang diinginkan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _modelNameController,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Batik Modern Lengan Panjang',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama model wajib diisi';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: catalogProvider.isLoadingBasePrices
              ? null
              : () {
                  if (!_formKey.currentState!.validate()) return;

                  // Buat ClothingModel "virtual" -- tidak berasal dari katalog asli (id = 0),
                  // nama diisi manual oleh customer, harga mengikuti patokan kategori.
                  final customClothing = ClothingModel(
                    id: 0,
                    name: _modelNameController.text.trim(),
                    category: _category,
                    price: currentPrice,
                    description: 'Pesanan custom (tidak dari katalog)',
                    isPopular: false,
                  );

                  Navigator.of(context).pop(customClothing);
                },
          child: const Text('Lanjut ke Form Pesanan'),
        ),
      ],
    );
  }
}