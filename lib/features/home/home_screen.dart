import 'package:material_ui/material_ui.dart';

import 'home_view.dart';

/// Phase 3 connects this to the document database and the file picker.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      HomeView(now: DateTime.now(), recent: const []);
}
