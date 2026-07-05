import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/network.dart';
import '../providers/wakala_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_helper.dart';

class ManageNetworksScreen extends StatelessWidget {
  const ManageNetworksScreen({super.key});

  void _showNetworkForm(BuildContext context, {NetworkModel? existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    String iconKey = existing?.iconKey ?? 'device-mobile';
    int colorValue = existing?.colorValue ?? IconHelper.colorOptions.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Ongeza mtandao mpya' : 'Hariri mtandao',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Jina la mtandao', hintText: 'mfano: T-Pesa'),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  const Text('Rangi', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: IconHelper.colorOptions.map((c) {
                      final selected = c == colorValue;
                      return GestureDetector(
                        onTap: () => setModalState(() => colorValue = c),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: selected ? Border.all(color: AppColors.textPrimary, width: 2) : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Icon', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: IconHelper.allOptions.map((entry) {
                      final selected = entry.key == iconKey;
                      return GestureDetector(
                        onTap: () => setModalState(() => iconKey = entry.key),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primaryLight : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                          ),
                          child: Icon(entry.value, size: 18, color: selected ? AppColors.primary : AppColors.textSecondary),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      final name = nameController.text.trim();
                      if (name.isEmpty) return;
                      final provider = ctx.read<WakalaProvider>();
                      if (existing == null) {
                        await provider.addNetwork(name, colorValue, iconKey: iconKey);
                      } else {
                        await provider.updateNetwork(
                          existing.copyWith(name: name, iconKey: iconKey, colorValue: colorValue),
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Hifadhi'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, NetworkModel network) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Futa mtandao?'),
        content: Text('Una uhakika unataka kufuta "${network.name}"? Hatua hii haiwezi kurudishwa.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Ghairi')),
          TextButton(
            onPressed: () {
              ctx.read<WakalaProvider>().deleteNetwork(network.id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Futa', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  void _showCapitalForm(BuildContext context, double currentCapital) {
    final controller = TextEditingController(text: currentCapital.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Badilisha mtaji wa msingi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Mtaji (Tsh)'),
                autofocus: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  final value = double.tryParse(controller.text.trim());
                  if (value == null) return;
                  await ctx.read<WakalaProvider>().setCapital(value);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Hifadhi'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WakalaProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mitandao yangu')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...provider.networks.map((network) {
            final color = Color(network.colorValue);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                    child: Icon(IconHelper.iconFor(network.iconKey), size: 15, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(network.name, style: const TextStyle(fontSize: 14))),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary),
                    onPressed: () => _showNetworkForm(context, existing: network),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                    onPressed: () => _confirmDelete(context, network),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _showNetworkForm(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Ongeza mtandao mpya'),
          ),
          const SizedBox(height: 28),
          const Text('Mtaji wa msingi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tsh ${Formatters.money(provider.capital)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.textSecondary),
                  onPressed: () => _showCapitalForm(context, provider.capital),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
