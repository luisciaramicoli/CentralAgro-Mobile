import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/api/api_client.dart';
import '../../../logic/providers/auth_provider.dart';

class VendorCatalogScreen extends StatefulWidget {
  const VendorCatalogScreen({super.key});

  @override
  State<VendorCatalogScreen> createState() => _VendorCatalogScreenState();
}

class _VendorCatalogScreenState extends State<VendorCatalogScreen> {
  final ApiClient _apiClient = ApiClient();
  List<dynamic> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final user = context.read<AuthProvider>().user;
    final companyId = user?.id?.toString();
    if (companyId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final res = await _apiClient.get('/products/company/$companyId');
      if (res.data is List) {
         setState(() {
          _products = res.data;
        });
      } else if (res.data['success'] == true) {
        setState(() {
          _products = res.data['data'] ?? [];
        });
      } else {
        setState(() => _products = []);
      }
    } catch (e) {
      debugPrint('Error loading products: $e');
    }
    setState(() => _isLoading = false);
  }

  Color _getStatusColor(String? status) {
    if (status == null) return Colors.orange;
    if (status.contains('Aprovado Manualmente')) return Colors.blue;
    if (status.contains('Aprovado por IA')) return Colors.green;
    if (status.contains('Rejeitado')) return Colors.red;
    return Colors.orange; // Pendente
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MEU CATÁLOGO'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/vendor-catalog/form').then((_) => _loadProducts()),
            icon: const Icon(LucideIcons.plus),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/vendor-catalog/form').then((_) => _loadProducts()),
        backgroundColor: theme.primaryColor,
        child: const Icon(LucideIcons.plus, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('Nenhum produto cadastrado.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final prod = _products[index];
                    final color = _getStatusColor(prod['curation_status'] ?? prod['status']);
                    final name = prod['name'] ?? prod['produto'] ?? 'Produto';
                    final price = prod['price'] ?? prod['preco'] ?? 0.0;
                    final id = prod['id'] ?? prod['id_produto'];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(LucideIcons.tractor, color: theme.primaryColor),
                        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('ID: $id • R\$ ${price.toString()}'),
                        trailing: Chip(
                          label: Text(
                            (prod['curation_status'] ?? prod['status'] ?? 'Pendente').toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                          backgroundColor: color,
                          padding: EdgeInsets.zero,
                        ),
                        onTap: () => context.push('/vendor-catalog/form', extra: id).then((_) => _loadProducts()),
                      ),
                    );
                  },
                ),
    );
  }
}
