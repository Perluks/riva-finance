import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import 'dashboard_provider.dart';
import 'widgets/spending_pie_chart.dart';
import 'widgets/transactions_list.dart';
import '../chat/transaction_parser.dart' show formatCurrency;

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(dashboardProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: asyncData.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 1.5,
          ),
        ),
        error: (_, __) => _ErrorState(
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        data: (dashboard) => RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Pinned app bar
              SliverAppBar(
                pinned: true,
                backgroundColor: AppColors.surface,
                title: Text('Dashboard', style: AppTextStyles.titleLarge),
              ),

              // Header: month label + total + chart card
              SliverToBoxAdapter(
                child: _DashboardHeader(dashboard: dashboard),
              ),

              // Section label
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Transações',
                    style:
                        AppTextStyles.titleLarge.copyWith(fontSize: 16),
                  ),
                ),
              ),

              // Transaction rows
              TransactionsList(transactions: dashboard.transactions),

              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.dashboard});

  final DashboardData dashboard;

  @override
  Widget build(BuildContext context) {
    final monthLabel = _capitalize(
      DateFormat('MMMM yyyy', 'pt_BR').format(DateTime.now()),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month + total
          Text(monthLabel, style: AppTextStyles.bodySmall),
          const SizedBox(height: 4),
          Text(
            formatCurrency(dashboard.totalExpenses),
            style: AppTextStyles.displayLarge,
          ),
          Text('total de gastos', style: AppTextStyles.bodySmall),

          const SizedBox(height: 20),

          // Chart card
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: SpendingPieChart(
              categories: dashboard.categorySpending,
              total: dashboard.totalExpenses,
            ),
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: AppColors.textSecondary,
              size: 52,
            ),
            const SizedBox(height: 16),
            Text(
              'Erro ao carregar dados.\nVerifique sua conexão.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onRetry,
              child: Text(
                'Tentar novamente',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
