import 'package:material_ui/material_ui.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _StateMessage(
      icon: Icon(icon, size: 36),
      title: title,
      message: message,
      action: action,
    );
  }
}

class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.title = 'Memuat…'});

  final String title;

  @override
  Widget build(BuildContext context) {
    return _StateMessage(icon: const CircularProgressIndicator(), title: title);
  }
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    this.title = 'Gagal memuat data',
    this.message,
    this.retryLabel = 'Coba lagi',
    required this.onRetry,
  });

  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _StateMessage(
      icon: Icon(Icons.error_outline, size: 36, color: colors.error),
      title: title,
      message: message,
      action: OutlinedButton(
        key: const ValueKey('retry'),
        onPressed: onRetry,
        child: Text(retryLabel),
      ),
    );
  }
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final Widget icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (message case final message?) ...[
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action case final action?) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
