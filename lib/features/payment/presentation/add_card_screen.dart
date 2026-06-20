import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/app_text_field.dart';
import 'providers/payment_providers.dart';

class AddCardScreen extends ConsumerStatefulWidget {
  const AddCardScreen({super.key});

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _number = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _cvv = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final bool ok = await ref.read(savedCardsProvider.notifier).addCard(
          holderName: _name.text,
          number: _number.text,
          expiry: _expiry.text,
          cvv: _cvv.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppSnackbar.show(context, 'Card added', type: SnackType.success);
      context.pop();
    } else {
      AppSnackbar.show(context, 'Could not add card', type: SnackType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add card')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  controller: _name,
                  label: 'Cardholder name',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _number,
                  label: 'Card number',
                  hint: '4242 4242 4242 4242',
                  prefixIcon: Icons.credit_card_rounded,
                  keyboardType: TextInputType.number,
                  maxLength: 19,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (String? v) =>
                      Validators.required(v, field: 'Card number'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppTextField(
                        controller: _expiry,
                        label: 'Expiry',
                        hint: 'MM/YY',
                        prefixIcon: Icons.calendar_today_outlined,
                        validator: (String? v) =>
                            Validators.required(v, field: 'Expiry'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppTextField(
                        controller: _cvv,
                        label: 'CVV',
                        hint: '123',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (String? v) =>
                            Validators.required(v, field: 'CVV'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'Save card',
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
