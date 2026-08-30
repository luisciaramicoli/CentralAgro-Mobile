import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../logic/providers/marketplace_provider.dart';
import '../widgets/product_card.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MarketplaceProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final marketplaceProvider = context.watch<MarketplaceProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CATÁLOGO SMART'),
        actions: [
          IconButton(onPressed: () => context.push('/compare', extra: marketplaceProvider.products.take(2).toList()), icon: const Icon(LucideIcons.gitCompare)),
          IconButton(onPressed: () {}, icon: const Icon(LucideIcons.search)),
          IconButton(onPressed: () => context.push('/cart'), icon: const Icon(LucideIcons.shoppingCart)),
        ],
      ),
      body: Column(
        children: [
          // Categories Header (Stub)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _CategoryChip(label: 'Todas', isSelected: true, onTap: () {}),
                _CategoryChip(label: 'Fungicidas', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Inseticidas', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Fertilizantes', isSelected: false, onTap: () {}),
                _CategoryChip(label: 'Sementes', isSelected: false, onTap: () {}),
              ],
            ),
          ),

          Expanded(
            child: marketplaceProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : marketplaceProvider.error != null
                    ? Center(child: Text(marketplaceProvider.error!))
                    : GridView.builder(
                        padding: const EdgeInsets.all(24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.6,
                        ),
                        itemCount: marketplaceProvider.products.length,
                          itemBuilder: (context, index) {
                            final product = marketplaceProvider.products[index];
                            return ProductCard(
                              product: product,
                              onTap: () {
                                context.push('/product-details', extra: product);
                              },
                            );
                          },
                      ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: theme.primaryColor.withOpacity(0.2),
        checkmarkColor: theme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
