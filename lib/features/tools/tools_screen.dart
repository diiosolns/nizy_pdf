import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/ads/ad_slot.dart';
import '../../data/documents/document_repository.dart';
import 'tools_view.dart';

class ToolsScreen extends ConsumerWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ToolsView(
    onSelect: (tool) => context.push(Routes.tool(tool)),
    outputCount: ref.watch(outputsProvider).value?.length ?? 0,
    onOutputs: () => context.push(Routes.outputs),
    banner: const AdSlot(route: Routes.tools),
  );
}
