import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jahitko/core/theme/app_color.dart';

import '../../shared/widgets/brand_header.dart';

class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  // Koordinat perkiraan untuk "Jl. Paron, Ngawi".
  // Ganti dengan koordinat persis workshop Anda -- cara dapatkan koordinat:
  // 1. Buka Google Maps, cari/klik lokasi persis workshop
  // 2. Klik kanan pada titik lokasi -> koordinat akan muncul di menu, klik untuk copy
  // 3. Ganti dua angka di bawah ini
  static const double _workshopLat = -7.436192404287393; 
  static const double _workshopLng = 111.39692924873104;

  static const String _workshopName = 'Regan Jahit';
  static const String _workshopAddress = 'Jl. Raya Paron, Ngawi';

  static const LatLng _workshopLocation = LatLng(_workshopLat, _workshopLng);

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$_workshopLat,$_workshopLng',
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka Google Maps.'),
        ),
      );
    }
  }
  Future<void> _openMapsView(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$_workshopLat,$_workshopLng',
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka Google Maps.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BrandHeader(),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Lokasi Pengambilan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),

              const Text(
                'Alamat workshop untuk pengambilan pakaian',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.paleOrange,
                          child: Icon(
                            Icons.storefront,
                            color: AppColors.orange,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _workshopName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _workshopAddress,
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9F4E4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Buka: 08.00 – 17.00 WIB',
                        style: TextStyle(
                          color: AppColors.green,
                          fontSize: 10,
                        ),
                      ),
                    ),

                    const SizedBox(height: 13),

                    // Peta OpenStreetMap asli, dirender langsung oleh flutter_map --
                    // tidak bergantung pada layanan static-map pihak ketiga yang rawan mati.
                    GestureDetector(
                      onTap: () => _openMapsView(context),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: AbsorbPointer(
                            // Supaya ketukan tetap terbaca GestureDetector di atas,
                            // alih-alih ditangkap oleh gesture internal FlutterMap (pan/zoom).
                            child: FlutterMap(
                              options: const MapOptions(
                                initialCenter: _workshopLocation,
                                initialZoom: 16,
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName: 'com.jahitko.app',
                                ),
                                const MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: _workshopLocation,
                                      width: 40,
                                      height: 40,
                                      child: Icon(
                                        Icons.location_on,
                                        color: AppColors.orange,
                                        size: 40,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openDirections(context),
                        icon: const Icon(Icons.directions),
                        label: const Text('Petunjuk Arah'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Catatan: alamat dan jam operasional bisa berubah sewaktu-waktu.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}