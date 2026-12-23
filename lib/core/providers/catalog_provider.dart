import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../../data/models/clothing_model.dart';

class CatalogProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ClothingModel> _catalogs = [];
  List<ClothingModel> _popularCatalogs = [];
  Map<String, double> _basePricesByCategory = {};

  bool _isLoading = false;
  bool _isLoadingPopular = false;
  bool _isLoadingBasePrices = false;
  String? _error;

  List<ClothingModel> get catalogs => _catalogs;
  List<ClothingModel> get popularCatalogs => _popularCatalogs;
  Map<String, double> get basePricesByCategory => _basePricesByCategory;

  bool get isLoading => _isLoading;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingBasePrices => _isLoadingBasePrices;

  String? get error => _error;

  Future<void> fetchCatalogs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.get('/catalogs');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        final List<dynamic> data =
            decoded is List ? decoded : decoded['data'];

        _catalogs = data
          .map((item) => ClothingModel.fromJson(item))
          .toList();
      } else {
        _error = 'Gagal mengambil data katalog';
      }
    } catch (e) {
      _error = 'Tidak dapat terhubung ke server';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPopularCatalogs({int limit = 2}) async {
    _isLoadingPopular = true;
    notifyListeners();

    try {
      final res = await _api.get('/catalogs/popular?limit=$limit');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        final List<dynamic> data =
            decoded is List ? decoded : decoded['data'];

        _popularCatalogs = data
            .map((item) => ClothingModel.fromJson(item))
            .toList();
      } else {
        debugPrint('Gagal mengambil katalog populer. Status: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('Gagal mengambil katalog populer: $e');
    } finally {
      _isLoadingPopular = false;
      notifyListeners();
    }
  }

  // Mengambil harga patokan per kategori (Batik, Kebaya) untuk pesanan custom
  // yang tidak melalui katalog. Diambil dari item katalog pertama tiap kategori.
  Future<void> fetchBasePricesByCategory() async {
    _isLoadingBasePrices = true;
    notifyListeners();

    try {
      final res = await _api.get('/catalogs/base-prices');

      if (res.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(res.body);

        _basePricesByCategory = decoded.map(
          (key, value) => MapEntry(key, double.parse(value.toString())),
        );
      } else {
        debugPrint('Gagal mengambil harga patokan. Status: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('Gagal mengambil harga patokan: $e');
    } finally {
      _isLoadingBasePrices = false;
      notifyListeners();
    }
  }
}