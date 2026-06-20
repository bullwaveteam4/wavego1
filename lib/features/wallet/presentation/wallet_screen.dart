import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../shared/models/enums.dart';
import '../../../shared/models/transaction_model.dart';
import '../../../shared/models/wallet_model.dart';
import 'providers/wallet_provider.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  Future<void> _addMoney(BuildContext context, WidgetRef ref) async {
    final double? amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddMoneySheet(),
    );
    if (amount == null) return;
    final bool ok =
        await ref.read(walletProvider.notifier).addMoney(amount, PaymentMethod.upi);
    if (context.mounted) {
      AppSnackbar.show(
        context,
        ok ? '${Formatters.currency(amount)} added to wallet' : 'Top-up failed',
        type: ok ? SnackType.success : SnackType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Wallet'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Transactions'),
              Tab(text: 'Cashback'),
              Tab(text: 'Coupons'),
            ],
          ),
        ),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(20),
              child: wallet.when(
                loading: () => const SkeletonCard(height: 150),
                error: (error, stack) => const SizedBox.shrink(),
                data: (WalletModel w) =>
                    _BalanceCard(wallet: w, onAddMoney: () => _addMoney(context, ref)),
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: <Widget>[
                  _TransactionsTab(),
                  _CashbackTab(),
                  _CouponsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet, required this.onAddMoney});
  final WalletModel wallet;
  final VoidCallback onAddMoney;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
              Text('Available balance',
                style: TextStyle(color: Colors.white.withAlpha((0.85 * 255).round()))),
          const SizedBox(height: 6),
          Text(
            Formatters.currency(wallet.balance),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
              Text('Cashback earned ${Formatters.currency(wallet.cashbackEarned)}',
                style: TextStyle(color: Colors.white.withAlpha((0.85 * 255).round()))),
          const SizedBox(height: 16),
          AppButton(
            label: 'Add money',
            icon: Icons.add_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: onAddMoney,
          ),
        ],
      ),
    );
  }
}

class _TransactionsTab extends ConsumerWidget {
  const _TransactionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txns = ref.watch(transactionsProvider);
    return txns.when(
      loading: () => const SkeletonList(),
      error: (error, stack) => const Center(child: Text('Could not load transactions')),
      data: (List<TransactionModel> items) => items.isEmpty
          ? const EmptyState(title: 'No transactions yet')
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              itemBuilder: (_, int i) => TransactionTile(txn: items[i]),
            ),
    );
  }
}

class _CashbackTab extends ConsumerWidget {
  const _CashbackTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cashback = ref.watch(cashbackHistoryProvider);
    return cashback.when(
      loading: () => const SkeletonList(),
      error: (error, stack) => const Center(child: Text('Could not load cashback')),
      data: (List<TransactionModel> items) => items.isEmpty
          ? const EmptyState(
              icon: Icons.card_giftcard_rounded,
              title: 'No cashback yet',
              message: 'Earn cashback on rides and offers.')
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              itemBuilder: (_, int i) => TransactionTile(txn: items[i]),
            ),
    );
  }
}

class _CouponsTab extends ConsumerWidget {
  const _CouponsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupons = ref.watch(couponsProvider);
    return coupons.when(
      loading: () => const SkeletonList(),
      error: (error, stack) => const Center(child: Text('Could not load coupons')),
      data: (List<CouponModel> items) => items.isEmpty
          ? const EmptyState(
              icon: Icons.local_offer_outlined, title: 'No coupons available')
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, int i) {
                final CouponModel c = items[i];
                return AppCard(
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.local_offer_rounded,
                          color: AppColors.secondary, size: 32),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(c.title,
                                style:
                                    Theme.of(context).textTheme.titleSmall),
                            Text(c.description,
                                style:
                                    Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text('Code: ${c.code} · expires ${Formatters.date(c.expiresAt)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.txn});
  final TransactionModel txn;

  @override
  Widget build(BuildContext context) {
    final bool credit = txn.type == TransactionType.credit;
    final Color color = credit ? AppColors.success : AppColors.error;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withAlpha((0.12 * 255).round()),
        child: Icon(
          credit ? Icons.south_west_rounded : Icons.north_east_rounded,
          color: color,
        ),
      ),
      title: Text(txn.title),
      subtitle: Text(
          '${txn.method.label} · ${Formatters.relative(txn.createdAt)}'),
      trailing: Text(
        '${credit ? '+' : '-'}${Formatters.currency(txn.amount)}',
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(color: color),
      ),
    );
  }
}

class _AddMoneySheet extends StatefulWidget {
  const _AddMoneySheet();

  @override
  State<_AddMoneySheet> createState() => _AddMoneySheetState();
}

class _AddMoneySheetState extends State<_AddMoneySheet> {
  final TextEditingController _controller = TextEditingController();
  static const List<int> _presets = <int>[100, 200, 500, 1000];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Add money', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              prefixText: '₹ ',
              hintText: 'Enter amount',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: _presets
                .map((int p) => ActionChip(
                      label: Text('₹$p'),
                      onPressed: () => _controller.text = p.toString(),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Add to wallet',
            onPressed: () {
              final double? amount = double.tryParse(_controller.text);
              if (amount != null && amount > 0) {
                Navigator.of(context).pop(amount);
              }
            },
          ),
        ],
      ),
    );
  }
}
