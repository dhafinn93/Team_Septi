import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:jahitko/core/theme/app_color.dart';
import 'package:jahitko/core/providers/auth_provider.dart';
import 'package:jahitko/core/providers/catalog_provider.dart';
import 'package:jahitko/core/providers/order_provider.dart';
import 'package:jahitko/core/utils/formatters.dart';
import 'package:jahitko/data/models/clothing_model.dart';

import '../../shared/widgets/brand_header.dart';
import '../../shared/widgets/section_title.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onOrder;
  final VoidCallback onCatalog;
  final VoidCallback onTrack;
  final ValueChanged<ClothingModel> onPopular;

  const HomePage({
    super.key,
    required this.onOrder,
    required this.onCatalog,
    required this.onTrack,
    required this.onPopular,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final catalogProvider = context.read<CatalogProvider>();

      // Diperbaiki: dulu memakai catalogProvider.catalogs (daftar lengkap + field is_popular).
      // Sekarang memanggil endpoint terpisah yang dihitung dari histori pesanan asli (tabel orders),
      // sesuai definisi "populer" yang benar: sering dipesan customer, bukan label manual admin.
      catalogProvider.fetchPopularCatalogs(limit: 2);
    });
  }

  static const stageLabels = [
    'Pesanan Diterima',
    'Pemotongan Pola Kain',
    'Proses Penjahitan Utama',
    'Jadwal Fitting / Proofing',
    'Finishing & Quality Control',
    'Siap Diambil',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final catalogProvider = context.watch<CatalogProvider>();

    final activeOrder = orderProvider.activeOrder;
    final userName = auth.user?.name ?? 'Pelanggan';

    return Column(
      children: [
        const BrandHeader(),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Banner utama -- sapaan disesuaikan dengan nama akun yang login
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $userName 👋',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Wujudkan busana pesta, wisuda, dan seragam batik impian Anda.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: widget.onOrder,
                          icon: const Icon(Icons.add, size: 17),
                          label: const Text('Pesan Jahit Baru'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.orange,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: widget.onCatalog,
                          icon: const Icon(Icons.checkroom, size: 17),
                          label: const Text('Katalog Model'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Status pesanan aktif -- sesuai akun yang login
              _buildActiveOrderCard(activeOrder),

              const SizedBox(height: 14),

              // Informasi layanan
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_user,
                      color: AppColors.green,
                      size: 30,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Garansi Fitting 100% Pas di Badan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Konsultasikan ukuran dan model langsung dengan penjahit.',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const SectionTitle(
                title: 'KATALOG POPULER',
              ),

              const SizedBox(height: 10),

              // Katalog populer -- sekarang dihitung dari jumlah pesanan asli (GET /catalogs/popular),
              // bukan dari field is_popular manual.
              _buildPopularSection(catalogProvider),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveOrderCard(dynamic activeOrder) {
    if (activeOrder == null) {
      return InkWell(
        onTap: widget.onOrder,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFFFC66D)),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(0xFFFFE4C4),
                child: Icon(Icons.add_shopping_cart, color: AppColors.orange),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada pesanan aktif',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Yuk mulai pesan jahit custom pertama Anda.',
                      style: TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.orange),
            ],
          ),
        ),
      );
    }

    final step = (activeOrder.step as int).clamp(0, 5);
    final progress = (step + 1) / stageLabels.length;
    final statusLabel = stageLabels[step];

    return InkWell(
      onTap: widget.onTrack,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFFFC66D)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFFFE4C4),
                  child: Icon(Icons.checkroom, color: AppColors.orange),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeOrder.modelName as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Kode: ${activeOrder.orderCode}',
                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Step ${step + 1}/6',
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Status: $statusLabel',
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              color: AppColors.orange,
              backgroundColor: const Color(0xFFFFE2C0),
            ),
            const SizedBox(height: 7),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Detail Lacak →',
                style: TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSection(CatalogProvider catalogProvider) {
  if (catalogProvider.isLoadingPopular && catalogProvider.popularCatalogs.isEmpty) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  if (catalogProvider.popularCatalogs.isEmpty) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Text(
        'Belum ada model yang sering dipesan. Data akan muncul setelah ada pesanan masuk.',
        style: TextStyle(fontSize: 11, color: Colors.black54),
      ),
    );
  }

  final items = catalogProvider.popularCatalogs;

  return Row(
    children: items
        .map((item) => popularCard(item, isLast: item == items.last))
        .toList(),
  );
}

  Widget popularCard(ClothingModel item, {required bool isLast}) {
    // Diperbaiki: Expanded sekarang LANGSUNG jadi anak dari Row (lewat .map()),
    // Padding dipindah ke DALAM Expanded, bukan membungkus Expanded dari luar.
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: isLast ? 0 : 12),
        child: InkWell(
          onTap: () => widget.onPopular(item),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 105,
                  width: double.infinity,
                  color: const Color(0xFFD9D1C9),
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: 105,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.checkroom,
                              size: 55,
                              color: Color(0xFF795548),
                            );
                          },
                        )
                      : const Icon(
                          Icons.checkroom,
                          size: 55,
                          color: Color(0xFF795548),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        'Mulai dari ${formatRupiah(item.price)}',
                        style: const TextStyle(
                          color: AppColors.orange,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}