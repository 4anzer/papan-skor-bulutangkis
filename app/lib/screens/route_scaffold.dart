import 'package:material_ui/material_ui.dart';

class RouteScaffold extends StatelessWidget {
  const RouteScaffold({super.key, required this.title, this.body});

  final String title;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: body ?? const SizedBox.shrink()),
    );
  }
}
