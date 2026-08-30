import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../data/models/product_model.dart';

class ProductComparisonScreen extends StatelessWidget {
  final List<ProductModel> products;

  const ProductComparisonScreen({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (products.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('COMPARAR')),
        body: const Center(child: Text('Nenhum produto selecionado para comparação.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('COMPARAÇÃO TÉCNICA')),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: DataTable(
            columnSpacing: 32,
            headingRowHeight: 180,
            columns: [
              const DataColumn(label: Text('Atributos', style: TextStyle(fontWeight: FontWeight.bold))),
              ...products.map((p) => DataColumn(
                label: Column(
                  children: [
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: p.imageUrl != null
                          ? Image.network(p.imageUrl!, width: 80, height: 80, fit: BoxFit.cover)
                          : Container(width: 80, height: 80, color: theme.primaryColor.withOpacity(0.1)),
                    ),
                    const SizedBox(height: 12),
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              )),
            ],
            rows: [
              DataRow(cells: [
                const DataCell(Text('Preço')),
                ...products.map((p) => DataCell(Text('R\$ ${p.price}'))),
              ]),
              DataRow(cells: [
                const DataCell(Text('Empresa')),
                ...products.map((p) => DataCell(Text(p.companyName ?? 'CentralAgro'))),
              ]),
              DataRow(cells: [
                const DataCell(Text('Categoria')),
                ...products.map((p) => DataCell(Text(p.categoryName ?? 'Geral'))),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
