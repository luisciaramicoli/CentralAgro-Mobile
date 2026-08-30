import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/api_client.dart';
import '../../../data/models/machinery_model.dart';

class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final ApiClient _apiClient = ApiClient();
  List<MachineryModel> _machinery = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMachinery();
  }

  Future<void> _fetchMachinery() async {
    try {
      final response = await _apiClient.get('/machinery');
      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        setState(() {
          _machinery = data.map((item) => MachineryModel.fromJson(item)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching machinery: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('CATÁLOGO DE MAQUINÁRIO')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisSpacing: 24,
                childAspectRatio: 1.3,
              ),
              itemCount: _machinery.length,
              itemBuilder: (context, index) {
                final machine = _machinery[index];
                return _MachineryCard(machine: machine, theme: theme);
              },
            ),
    );
  }
}

class _MachineryCard extends StatelessWidget {
  final MachineryModel machine;
  final ThemeData theme;

  const _MachineryCard({required this.machine, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  machine.imageUrl != null
                      ? Image.network(machine.imageUrl!, fit: BoxFit.cover)
                      : Container(color: theme.primaryColor.withOpacity(0.1), child: const Icon(LucideIcons.image)),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(LucideIcons.bot, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(machine.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(machine.description ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => context.push('/chat', extra: {'machineryId': machine.id}),
                  icon: const Icon(LucideIcons.messageSquare, size: 18),
                  label: const Text('IA ESPECIALISTA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 40),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
