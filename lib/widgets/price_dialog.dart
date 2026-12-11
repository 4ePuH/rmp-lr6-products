import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/product_state.dart';

Future<void> showPriceDialog(BuildContext context, ProductState state) {
  final form = GlobalKey<FormState>();
  int? min = state.minPrice;
  int? max = state.maxPrice;

  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Цена, ₽'),
      scrollable: true,
      content: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: min?.toString(),
              decoration: const InputDecoration(labelText: 'От'),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              onChanged: (s) => min = int.tryParse(s),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: max?.toString(),
              decoration: const InputDecoration(
                labelText: 'До',
                errorMaxLines: 2,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(8),
              ],
              onChanged: (s) => max = int.tryParse(s),
              validator: (_) => min != null && max != null && min! > max!
                  ? 'Максимум меньше минимума'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            state.setPrices(null, null);
            Navigator.pop(context);
          },
          child: const Text('Сбросить'),
        ),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            state.setPrices(min, max);
            Navigator.pop(context);
          },
          child: const Text('Применить'),
        ),
      ],
    ),
  );
}
