import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wakala_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WakalaProvider>();
    final history = provider.history;

    return Scaffold(
      appBar: AppBar(title: const Text('Historia ya mahesabu')),
      body: history.isEmpty
          ? const Center(
              child: Text(
                'Bado hakuna mahesabu yaliyohifadhiwa.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = history[index];
                final balance = entry.balance;
                final color = balance > 0
                    ? AppColors.success
                    : balance < 0
                        ? AppColors.danger
                        : AppColors.textSecondary;

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.dayLabel(entry.date),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            Formatters.moneyWithSign(balance),
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Jumla: Tsh ${Formatters.money(entry.total)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
