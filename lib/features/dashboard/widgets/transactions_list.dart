import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme.dart';
import '../dashboard_provider.dart';
import '../../chat/transaction_parser.dart' show formatCurrency;

// Emoji icons per category name — avoids magic strings in widgets.
const Map<String, String> _categoryIcons = {
  'Alimentação': '🍽️',
  'Transporte': '🚗',
  'Saúde': '💊',
  'Diversão': '🎬',
  'Outro': '📌',
};

class TransactionsList extends StatelessWidget {
  const TransactionsList({super.key, required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              'Nenhuma transação este mês.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, index) => _TransactionTile(transaction: transactions[index]),
        childCount: transactions.length,
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    final icon = _categoryIcons[transaction.categoryName] ?? '📌';
    final dateStr = DateFormat('dd/MM', 'pt_BR').format(transaction.date);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
        ),
        title: Text(
          transaction.description,
          style: AppTextStyles.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${transaction.categoryName ?? 'Outro'} · $dateStr',
          style: AppTextStyles.bodySmall,
        ),
        trailing: Text(
          formatCurrency(transaction.amount),
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.error,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
