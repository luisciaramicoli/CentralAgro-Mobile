import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../logic/providers/analysis_provider.dart';
import '../../logic/providers/auth_provider.dart';

class AssetManager extends StatefulWidget {
  const AssetManager({super.key});

  @override
  State<AssetManager> createState() => _AssetManagerState();
}

class _AssetManagerState extends State<AssetManager> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user?.id != null) {
        context.read<AnalysisProvider>().fetchSavedGeometries(user!.id.toString()).then((_) {
          if (mounted) setState(() => _isLoading = false);
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savedAreas = context.watch<AnalysisProvider>().savedGeometries;
    
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    }

    if (savedAreas.isEmpty) {
      return const SizedBox.shrink(); // Hide completely if no data, as requested
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'ÁREAS SALVAS',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: savedAreas.length,
            itemBuilder: (context, index) {
              final area = savedAreas[index];
              return _buildAreaCard(
                context, 
                theme, 
                area['name']?.toString() ?? 'Área Desconhecida', 
                area['created_at'] != null ? area['created_at'].toString().split('T')[0] : 'Data n/d',
                index == 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAreaCard(BuildContext context, ThemeData theme, String title, String subtitle, bool isPrimary) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isPrimary ? theme.primaryColor.withOpacity(0.5) : theme.dividerColor.withOpacity(0.1),
          width: isPrimary ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(LucideIcons.mapPin, size: 20, color: isPrimary ? theme.primaryColor : theme.iconTheme.color),
            ],
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
