import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:jahitko/core/theme/app_color.dart';
import 'package:jahitko/core/providers/catalog_provider.dart';
import 'package:jahitko/core/utils/formatters.dart';
import 'package:jahitko/data/models/clothing_model.dart';

import '../../shared/widgets/brand_header.dart';

class CatalogPage extends StatefulWidget {
  final ValueChanged<ClothingModel> onOrder;

  const CatalogPage({
    super.key,
    required this.onOrder,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String selected = 'Semua';

  final filters = [
    'Semua',
    'Batik',
    'Kebaya',
    'Batik Satu Set',
    'Kebaya Satu Set',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<CatalogProvider>().fetchCatalogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalogProvider = context.watch<CatalogProvider>();

    final List<ClothingModel> allItems = catalogProvider.catalogs;

    final List<ClothingModel> items = selected == 'Semua'
        ? allItems
        : allItems.where((item) => item.category == selected).toList();

    return Column(
      children: [
        const BrandHeader(),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(15),
            children: [
              const Text(
                'Katalog Model Pakaian',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),

              const Text(
                'Pilihan model dan estimasi ongkos jahit standar',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 13),

              // FILTER KATEGORI
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: filters.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: Text(
                          filter,
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: selected == filter,
                        selectedColor: AppColors.navy,
                        labelStyle: TextStyle(
                          color: selected == filter ? Colors.white : Colors.black,
                        ),
                        onSelected: (_) {
                          setState(() {
                            selected = filter;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // LOADING
              if (catalogProvider.isLoading && allItems.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )

              // ERROR
              else if (catalogProvider.error != null && allItems.isEmpty)
                Center(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.wifi_off,
                        size: 45,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        catalogProvider.error!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          context.read<CatalogProvider>().fetchCatalogs();
                        },
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )

              // DATA KOSONG
              else if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'Belum ada model pakaian tersedia.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )

              // GRID KATALOG
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.67,
                  ),
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return CatalogCard(
                      item: item,
                      onTap: () {
                        widget.onOrder(item);
                      },
                    );
                  },
                ),

              // LOADING SAAT REFRESH
              if (catalogProvider.isLoading && allItems.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================================================
// KARTU KATALOG
// ==================================================

class CatalogCard extends StatelessWidget {
  final ClothingModel item;
  final VoidCallback onTap;

  const CatalogCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFC66D),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GAMBAR PRODUK DARI LARAVEL
          Expanded(
            child: Container(
              width: double.infinity,
              color: const Color(0xFFD9D1C9),
              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                  ? Image.network(
                      item.imageUrl!,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) {
                          debugPrint('Gambar berhasil dimuat: ${item.name}');
                          return child;
                        }

                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint('Gagal memuat gambar: ${item.name}');
                        debugPrint('URL: ${item.imageUrl}');
                        debugPrint('Error: $error');

                        return const Center(
                          child: Icon(
                            Icons.broken_image,
                            size: 54,
                            color: Color(0xFF795548),
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(
                        Icons.checkroom,
                        size: 54,
                        color: Color(0xFF795548),
                      ),
                    ),
            ),
          ),

          // INFORMASI PRODUK
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  item.description ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 5),

                // Diperbaiki: dulu "Rp ${item.price}" menghasilkan "Rp 350000.0"
                Text(
                  formatRupiah(item.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 5),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFFE6B0),
                      foregroundColor: AppColors.navy,
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                      ),
                    ),
                    child: const Text(
                      'Pesan Model ini',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}