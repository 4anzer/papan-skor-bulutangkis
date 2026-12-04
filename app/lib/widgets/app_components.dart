import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/copy.dart';

void goBack(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.goNamed(fallback);
  }
}

void showMessage(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
  EdgeInsets margin = const EdgeInsets.fromLTRB(16, 8, 16, 72),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: duration, margin: margin),
    );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = AppCopy.cancel,
  bool destructive = false,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final colors = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(cancelLabel),
              ),
              FilledButton(
                key: const ValueKey('confirm_action'),
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: colors.error,
                        foregroundColor: colors.onError,
                      )
                    : null,
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(confirmLabel),
              ),
            ],
          );
        },
      ) ??
      false;
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.footer,
    this.onBack,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? footer;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: onBack == null ? null : AppBackButton(onPressed: onBack!),
        title: Text(title),
        actions: actions,
      ),
      body: SafeArea(top: false, bottom: footer == null, child: body),
      bottomNavigationBar: footer == null
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: footer!,
            ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppCopy.back,
      onPressed: onPressed,
      icon: const BackButtonIcon(),
    );
  }
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.helper,
    this.validator,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.action,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final int? maxLength;
  final int maxLines;
  final bool enabled;
  final TextInputAction? action;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            textInputAction: action,
            textCapitalization: TextCapitalization.sentences,
            autovalidateMode: AutovalidateMode.onUnfocus,
            inputFormatters: [
              if (maxLength case final limit?)
                LengthLimitingTextInputFormatter(limit),
            ],
            decoration: InputDecoration(
              hintText: hint,
              helperText: helper,
              errorMaxLines: 3,
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
