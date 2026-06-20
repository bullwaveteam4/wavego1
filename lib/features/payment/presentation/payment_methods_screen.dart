import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeletons.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/models/payment_model.dart';
import '../../../shared/models/transaction_model.dart';
import 'providers/payment_providers.dart';

class PaymentMethodsScreen extends ConsumerWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(savedCardsProvider);
    final history = ref.watch(paymentHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment methods')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addCard),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add card'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text('Saved cards', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          cards.when(
            loading: () => const SkeletonCard(height: 80),
            error: (error, stack) => const Text('Could not load cards'),
            data: (List<SavedCard> list) {
              if (list.isEmpty) {
                return const EmptyState(
                  icon: Icons.credit_card_off_outlined,
                  title: 'No saved cards',
                  message: 'Add a card for faster checkout.',
                );
              }
              return Column(
                children: list
                    .map((SavedCard c) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _CardTile(
                            card: c,
                            onRemove: () => ref
                                .read(savedCardsProvider.notifier)
                                .removeCard(c.id),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          Text('Payment history',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          history.when(
            loading: () => const SkeletonCard(height: 60),
            error: (error, stack) => const Text('Could not load history'),
            data: (List<TransactionModel> items) => Column(
              children: items
                  .map((TransactionModel t) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(t.title),
                        subtitle: Text(
                            '${t.method.label} · ${Formatters.relative(t.createdAt)}'),
                        trailing: Text(Formatters.currency(t.amount)),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.onRemove});
  final SavedCard card;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: <Widget>[
          const Icon(Icons.credit_card_rounded, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('${card.brand} ${Formatters.maskCard(card.last4)}',
                        style: Theme.of(context).textTheme.titleSmall),
                    if (card.isDefault) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withAlpha((0.12 * 255).round()),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('Default',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.success)),
                      ),
                    ],
                  ],
                ),
                Text('${card.holderName} · exp ${card.expiry}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
