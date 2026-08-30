import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../data/models/product_model.dart';

class MarketplaceProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _error;

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.get('/products');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _products = data.map((item) => ProductModel.fromJson(item)).toList();
      } else {
        _error = 'Falha ao carregar produtos';
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
