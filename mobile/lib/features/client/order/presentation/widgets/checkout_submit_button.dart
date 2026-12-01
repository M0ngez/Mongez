import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mongez/features/client/order/presentation/cubit/checkout_cubit.dart';
import 'package:mongez/generated/l10n.dart';

class CheckoutSubmitButton extends StatelessWidget {
  final VoidCallback onPressed;
  const CheckoutSubmitButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final lang = S.of(context);
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        final isLoading = state is CheckoutLoading;
        final cs = Theme.of(context).colorScheme;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            child: isLoading
                ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.onPrimary,
                    ),
                  )
                : Text(lang.placeOrder),
          ),
        );
      },
    );
  }
}
