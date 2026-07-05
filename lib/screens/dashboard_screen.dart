import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/network.dart';
import '../providers/wakala_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_helper.dart';
import 'add_entry_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WakalaProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    final balance = provider.balance;
    final isSurplus = balance > 0;
    final isDeficit = balance < 0;

    return RefreshIndicator(
      onRefresh: provider.loadAll,
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            floating: true,
            title: const Text('Wakala calculator'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildCapitalCard(context, provider, balance, isSurplus, isDeficit),
                const SizedBox(height: 20),
                const Text('Mitandao', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                if (provider.networks.isEmpty)
                  _buildEmptyNetworks()
                else
                  ...provider.networks.map((n) => _buildNetworkTile(provider, n)),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapitalCard(BuildContext context, WakalaProvider provider, double balance, bool isSurplus, bool isDeficit) {
    Color statusColor = AppColors.textSecondary;
    Color statusBg = AppColors.background;
    String statusText = 'Mahesabu yapo sawa';

    if (isSurplus) {
      statusColor = AppColors.success;
      statusBg = AppColors.successBg;
      statusText = 'Zimezidi mtaji';
    } else if (isDeficit) {
      statusColor = AppColors.danger;
      statusBg = AppColors.dangerBg;
      statusText = 'Zimepungua kwenye mtaji';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mtaji wa wakala', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              'Tsh ${Formatters.money(provider.capital)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.hasEntryToday ? 'Jumla ya float leo' : 'Bado hujaingiza float leo',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tsh ${Formatters.money(provider.totalFloat)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    Formatters.moneyWithSign(balance),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(statusText, style: TextStyle(fontSize: 11, color: statusColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildNetworkTile(WakalaProvider provider, NetworkModel network) {
    final amount = provider.amountFor(network.id);
    final color = Color(network.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(IconHelper.iconFor(network.iconKey), size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(network.name, style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
          ),
          Text(
            Formatters.money(amount),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyNetworks() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'Hujaongeza mtandao wowote bado.\nNenda "Mitandao" kuongeza.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ),
    );
  }
}
