import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:jahitko/core/theme/app_color.dart';
import 'package:jahitko/core/services/api_service.dart';
import 'package:jahitko/core/utils/formatters.dart';
import 'package:jahitko/data/models/clothing_model.dart';
import 'package:jahitko/data/models/speed_option.dart';
import 'package:jahitko/data/models/addon_option.dart';

import '../../shared/widgets/brand_header.dart';

class OrderFormPage extends StatefulWidget {
  final ClothingModel clothing;
  final Future<String?> Function(
    Map<String, dynamic>,
    XFile?,
  ) onSubmit;

  const OrderFormPage({
    super.key,
    required this.clothing,
    required this.onSubmit,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final formKey = GlobalKey<FormState>();
  final ApiService api = ApiService();

  final fabricController = TextEditingController();
  final colorController = TextEditingController();
  final motifController = TextEditingController();
  final dateController = TextEditingController();
  final noteController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  XFile? referenceImage;
  Uint8List? referenceImageBytes;

  String size = 'M';
  String fabricOption = 'Bawa Kain Sendiri';

  List<SpeedOption> speedOptions = [];
  List<AddonOption> addonOptions = [];

  int? selectedSpeedId;
  final Set<int> selectedAddonIds = {};

  bool loadingOptions = true;
  bool submitting = false;

  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    fabricController.dispose();
    colorController.dispose();
    motifController.dispose();
    dateController.dispose();
    noteController.dispose();
    super.dispose();
  }

  List<dynamic> parseList(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'];
    }

    return [];
  }

  Future<void> _loadOptions() async {
    try {
      final results = await Future.wait([
        api.get('/speed-options'),
        api.get('/addon-options'),
      ]);

      if (results[0].statusCode != 200 || results[1].statusCode != 200) {
        throw Exception('Gagal mengambil pilihan pesanan.');
      }

      final speedData = parseList(jsonDecode(results[0].body));
      final addonData = parseList(jsonDecode(results[1].body));

      final speeds = speedData
          .map((item) => SpeedOption.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();

      final addons = addonData
          .map((item) => AddonOption.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();

      if (!mounted) return;

      setState(() {
        speedOptions = speeds;
        addonOptions = addons;

        final defaultSpeed = speeds.where((item) {
          final raw = speedData.firstWhere(
            (data) => data['id'].toString() == item.id.toString(),
          );

          return raw['is_default'] == true ||
              raw['is_default'] == 1 ||
              raw['is_default'] == '1';
        });

        if (defaultSpeed.isNotEmpty) {
          selectedSpeedId = defaultSpeed.first.id;
        } else if (speeds.isNotEmpty) {
          selectedSpeedId = speeds.first.id;
        }

        loadingOptions = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat opsi pesanan: $e');

      if (!mounted) return;

      setState(() {
        loadingOptions = false;
      });
    }
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );

    if (picked == null) return;

    setState(() {
      selectedDate = picked;

      final month = picked.month.toString().padLeft(2, '0');
      final day = picked.day.toString().padLeft(2, '0');

      dateController.text = '${picked.year}-$month-$day';
    });
  }

  // Memilih gambar referensi dari galeri
  Future<void> _chooseReferenceImage() async {
    try {
      final picked = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked == null) return;

      final fileSize = await picked.length();

      if (fileSize > 5 * 1024 * 1024) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ukuran gambar maksimal 5 MB.'),
          ),
        );
        return;
      }

      final bytes = await picked.readAsBytes();

      if (!mounted) return;

      setState(() {
        referenceImage = picked;
        referenceImageBytes = bytes;
      });
    } catch (e) {
      debugPrint('Gagal memilih gambar: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih gambar. Silakan coba lagi.'),
        ),
      );
    }
  }

  // Menghapus gambar referensi
  void _removeReferenceImage() {
    setState(() {
      referenceImage = null;
      referenceImageBytes = null;
    });
  }

  double get selectedSpeedPrice {
    for (final option in speedOptions) {
      if (option.id == selectedSpeedId) {
        return option.extraPrice;
      }
    }

    return 0;
  }

  double get selectedAddonPrice {
    return addonOptions
        .where((item) => selectedAddonIds.contains(item.id))
        .fold(0, (total, item) => total + item.price);
  }

  double get estimatedTotal {
    return widget.clothing.price + selectedSpeedPrice + selectedAddonPrice;
  }

  // Diperbaiki: dulu "Rp ${value.toStringAsFixed(0)}" tidak ada pemisah ribuan.
  // Sekarang pakai helper formatRupiah() dari core/utils/formatters.dart
  String rupiah(double value) {
    return formatRupiah(value);
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;

    if (loadingOptions) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sedang mengambil pilihan pesanan.'),
        ),
      );
      return;
    }

    if (selectedSpeedId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilihan kecepatan belum tersedia.'),
        ),
      );
      return;
    }

    setState(() {
      submitting = true;
    });

    final body = <String, dynamic>{
      'model_name': widget.clothing.name,
      'category': widget.clothing.category,
      'size': size,
      'fabric_option': fabricOption,
      'fabric_detail': fabricController.text.trim(),
      'color': colorController.text.trim(),
      'motif': motifController.text.trim(),
      'speed_option_id': selectedSpeedId,
      'addon_option_ids': selectedAddonIds.toList(),
      'needed_date': dateController.text.isEmpty ? null : dateController.text,
      'notes': noteController.text.trim(),
      'base_price': widget.clothing.price,
    };

    // Kirim data pesanan beserta gambar referensi
    final error = await widget.onSubmit(body, referenceImage);

    if (!mounted) return;

    setState(() {
      submitting = false;
    });

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          duration: const Duration(seconds: 5),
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
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Formulir Pesanan Jahit Custom',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Lengkapi spesifikasi pakaian impian Anda',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 14),

                section(
                  '1',
                  'JENIS & MODEL PAKAIAN',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label('Kategori Pakaian'),
                      TextFormField(
                        initialValue: widget.clothing.category,
                        readOnly: true,
                      ),
                      const SizedBox(height: 10),
                      label('Nama Model'),
                      TextFormField(
                        initialValue: widget.clothing.name,
                        readOnly: true,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Harga dasar: ${rupiah(widget.clothing.price)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                ),

                section(
                  '2',
                  'UKURAN PAKAIAN',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label('Pilih ukuran standar'),
                      Wrap(
                        spacing: 8,
                        children: ['S', 'M', 'L', 'XL', 'XXL']
                            .map(
                              (value) => ChoiceChip(
                                label: Text(value),
                                selected: size == value,
                                selectedColor: AppColors.paleOrange,
                                onSelected: (_) {
                                  setState(() {
                                    size = value;
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Jika ukuran belum sesuai, silakan konsultasi dengan penjahit.',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                section(
                  '3',
                  'BAHAN & KAIN',
                  Column(
                    children: [
                      RadioGroup<String>(
                        groupValue: fabricOption,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              fabricOption = value;
                            });
                          }
                        },
                        child: Column(
                          children: [
                            RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: const Text(
                                'Bawa Kain Sendiri',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: 'Bawa Kain Sendiri',
                            ),
                            RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: const Text(
                                'Beli dari Penjahit',
                                style: TextStyle(fontSize: 12),
                              ),
                              value: 'Beli dari Penjahit',
                            ),
                          ],
                        ),
                      ),
                      TextFormField(
                        controller: fabricController,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan jenis kain',
                          hintText: 'Contoh: Brokat Prada / katun',
                        ),
                      ),
                    ],
                  ),
                ),

                section(
                  '4',
                  'PREFERENSI & OPSI TAMBAHAN',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (loadingOptions)
                        const Center(
                          child: CircularProgressIndicator(),
                        )
                      else if (speedOptions.isEmpty)
                        const Text(
                          'Pilihan kecepatan belum tersedia. Periksa API Laravel.',
                        )
                      else
                        DropdownButtonFormField<int>(
                          initialValue: selectedSpeedId,
                          decoration: const InputDecoration(
                            labelText: 'Kecepatan pengerjaan',
                          ),
                          items: speedOptions.map((option) {
                            return DropdownMenuItem<int>(
                              value: option.id,
                              child: Text(
                                '${option.name} (+${rupiah(option.extraPrice)})',
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedSpeedId = value;
                            });
                          },
                        ),

                      const SizedBox(height: 12),

                      const Text(
                        'Opsi tambahan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),

                      if (addonOptions.isEmpty)
                        const Text(
                          'Belum ada opsi tambahan tersedia.',
                          style: TextStyle(fontSize: 11),
                        )
                      else
                        ...addonOptions.map((option) {
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: selectedAddonIds.contains(option.id),
                            title: Text(
                              option.name,
                              style: const TextStyle(fontSize: 12),
                            ),
                            subtitle: Text(
                              rupiah(option.price),
                              style: const TextStyle(fontSize: 10),
                            ),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  selectedAddonIds.add(option.id);
                                } else {
                                  selectedAddonIds.remove(option.id);
                                }
                              });
                            },
                          );
                        }),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: colorController,
                        decoration: const InputDecoration(
                          labelText: 'Warna pakaian',
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: motifController,
                        decoration: const InputDecoration(
                          labelText: 'Motif pakaian',
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: dateController,
                        readOnly: true,
                        onTap: _chooseDate,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal dibutuhkan',
                          hintText: 'Pilih tanggal',
                          suffixIcon: Icon(Icons.calendar_month),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextFormField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Catatan tambahan',
                        ),
                      ),
                    ],
                  ),
                ),

                // Bagian unggah gambar referensi
                section(
                  '5',
                  'GAMBAR REFERENSI',
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Unggah contoh model pakaian yang Anda inginkan.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (referenceImageBytes != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            referenceImageBytes!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        )
                      else
                        Container(
                          height: 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade400,
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 45,
                                color: AppColors.orange,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Belum ada gambar referensi',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _chooseReferenceImage,
                              icon: const Icon(Icons.image),
                              label: Text(
                                referenceImage == null ? 'Pilih Gambar' : 'Ganti Gambar',
                              ),
                            ),
                          ),

                          if (referenceImage != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _removeReferenceImage,
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              tooltip: 'Hapus gambar',
                            ),
                          ],
                        ],
                      ),

                      const Text(
                        'Format gambar mengikuti dukungan perangkat. Ukuran maksimal 5 MB. Gambar bersifat opsional.',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                section(
                  '6',
                  'RINGKASAN BIAYA',
                  Column(
                    children: [
                      priceRow(
                        'Harga dasar',
                        widget.clothing.price,
                      ),
                      priceRow(
                        'Tambahan kecepatan',
                        selectedSpeedPrice,
                      ),
                      priceRow(
                        'Opsi tambahan',
                        selectedAddonPrice,
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Estimasi total',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            rupiah(estimatedTotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Total akhir dapat dikonfirmasi penjahit.',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: submitting || loadingOptions ? null : _submit,
                    icon: submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),
                    label: Text(
                      submitting ? 'Mengirim Pesanan...' : 'Kirim Permintaan Pesanan',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      padding: const EdgeInsets.all(15),
                    ),
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget priceRow(String title, double price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 12)),
          Text(rupiah(price), style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  Widget section(
    String number,
    String title,
    Widget child,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Material(
        // Diperbaiki: ListTile/RadioListTile/CheckboxListTile butuh Material
        // sebagai ancestor terdekat agar warna & efek ripple tampil benar,
        // karena Container di atas sudah punya decoration (DecoratedBox) --
        // tanpa ini Flutter melempar warning "ListTile background color or
        // ink splashes may be invisible" di console.
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.orange,
                  child: Text(
                    number,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            child,
          ],
        ),
      ),
    );
  }
}