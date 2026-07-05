import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wakala_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_helper.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<WakalaProvider>();
    for (final network in provider.networks) {
      final existing = provider.amountFor(network.id);
      _controllers[network.id] = TextEditingController(
        text: existing == 0 ? '' : existing.toStringAsFixed(0),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _newTotal {
    double sum = 0;
    for (final c in _controllers.values) {
      sum += double.tryParse(c.text.trim()) ?? 0;
    }
    return sum;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final provider = context.read<WakalaProvider>();

    final Map<String, double> amounts = {};
    _controllers.forEach((networkId, controller) {
      amounts[networkId] = double.tryParse(controller.text.trim()) ?? 0;
    });

    await provider.saveDailyEntry(amounts);

    if (mounted) {
      setState(() => _saving = false);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Float imehifadhiwa')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WakalaProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sasisha float ya leo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ...provider.networks.map((network) {
            final color = Color(network.colorValue);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(IconHelper.iconFor(network.iconKey), size: 15, color: color),
                      const SizedBox(width: 6),
                      Text(network.name, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _controllers[network.id],
                    keyboardType: const TextInputType.numberWithOptions(decimal: false),
                    decoration: const InputDecoration(hintText: '0'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            );
          }),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jumla mpya', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                Text(
                  'Tsh ${Formatters.money(_newTotal)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 18, width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Hifadhi'),
          ),
        ],
      ),
    );
  }
}
