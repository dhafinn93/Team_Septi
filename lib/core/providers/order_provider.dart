import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../../data/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<OrderModel> _orders = [];
  OrderModel? _activeOrder;

  bool _isLoading = false;
  bool _isFetchingOrders = false;

  List<OrderModel> get orders => _orders;
  OrderModel? get activeOrder => _activeOrder;
  bool get isLoading => _isLoading;

  List<dynamic> _getList(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'];
    }

    return [];
  }

  // Mengambil pesanan dari database Laravel.
  Future<void> fetchOrders({bool showLoading = true}) async {
    // Mencegah request bertumpuk.
    if (_isFetchingOrders) return;

    _isFetchingOrders = true;

    if (showLoading) {
      _isLoading = true;
      notifyListeners();
    }

    bool updated = false;

    try {
      final res = await _api.get('/orders');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        final newOrders = _getList(decoded)
            .map(
              (item) => OrderModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();

        _orders = newOrders;

        // Pertahankan pesanan yang sedang dilacak.
        if (_activeOrder != null) {
          final index = _orders.indexWhere(
            (order) => order.id == _activeOrder!.id,
          );

          if (index != -1) {
            _activeOrder = _orders[index];
          } else {
            _activeOrder =
                _orders.isNotEmpty ? _orders.first : null;
          }
        } else {
          // Setelah refresh, pilih pesanan terbaru.
          _activeOrder =
              _orders.isNotEmpty ? _orders.first : null;
        }

        updated = true;
      } else {
        debugPrint(
          'Gagal mengambil pesanan. Status: ${res.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Gagal mengambil pesanan: $e');
    } finally {
      _isFetchingOrders = false;

      if (showLoading) {
        _isLoading = false;
      }

      if (showLoading || updated) {
        notifyListeners();
      }
    }
  }

  // Membuat pesanan baru beserta gambar referensi.
  Future<String?> createOrder(
    Map<String, dynamic> body, {
    XFile? referenceImage,
  }) async {
    try {
      final res = await _api.postMultipart(
        '/orders',
        body,
        image: referenceImage,
      );

      final decoded = jsonDecode(res.body);

      if (res.statusCode == 201) {
        final orderData =
            decoded is Map && decoded['data'] is Map
                ? decoded['data']
                : decoded;

        final order = OrderModel.fromJson(
          Map<String, dynamic>.from(orderData),
        );

        _orders.insert(0, order);
        _activeOrder = order;

        notifyListeners();

        return null;
      }

      if (decoded is Map && decoded['errors'] is Map) {
        final errors = decoded['errors'] as Map;

        final messages = errors.values
            .expand((value) => value is List ? value : [value])
            .map((value) => value.toString())
            .join('\n');

        return messages.isNotEmpty
            ? messages
            : 'Data pesanan tidak valid.';
      }

      if (res.statusCode == 401) {
        return 'Silakan login terlebih dahulu.';
      }

      if (decoded is Map) {
        return decoded['message']?.toString() ??
            'Gagal membuat pesanan.';
      }

      return 'Gagal membuat pesanan.';
    } catch (e) {
      debugPrint('Kesalahan createOrder: $e');
      return 'Tidak dapat mengirim pesanan atau gambar ke server.';
    }
  }
}
