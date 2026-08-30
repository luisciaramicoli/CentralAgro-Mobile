import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';

class VendorCouponsScreen extends StatelessWidget {
  const VendorCouponsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final coupons = [
      {'code': 'BEMVINDO10', 'discount': '10%', 'status': 'Ativo', 'uses': 45},
      {'code': 'SAFRA2026', 'discount': 'R\$ 500', 'status': 'Expirado', 'uses': 12},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('CUPONS DE DESCONTO'),
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: theme.primaryColor,
        child: const Icon(LucideIcons.plus, color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: coupons.length,
        itemBuilder: (context, index) {
          final coupon = coupons[index];
          final isActive = coupon['status'] == 'Ativo';
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                LucideIcons.tag,
                color: isActive ? theme.primaryColor : Colors.grey,
              ),
              title: Text(coupon['code'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${coupon['discount']} - Usos: ${coupon['uses']}'),
              trailing: Chip(
                label: Text(
                  coupon['status'] as String,
                  style: TextStyle(color: isActive ? Colors.white : Colors.black54, fontSize: 12),
                ),
                backgroundColor: isActive ? Colors.green : Colors.grey.shade300,
              ),
            ),
          );
        },
      ),
    );
  }
}
