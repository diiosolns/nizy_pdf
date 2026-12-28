import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nizy_pdf/data/tools/pdf_tool.dart';
import 'package:nizy_pdf/features/tools/tools_view.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('every card reports its own tool', (tester) async {
    setScreen(tester, const Size(390, 1000));
    final chosen = <PdfTool>[];
    await tester.pumpWidget(wrapView(ToolsView(onSelect: chosen.add)));
    for (final title in [
      'Merge',
      'Split',
      'Extract',
      'Images to PDF',
      'Rotate',
      'Remove pages',
      'Compress',
    ]) {
      await tester.tap(find.text(title));
    }
    expect(chosen, PdfTool.values);
  });

  testWidgets('cards are announced as unavailable without an action', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(wrapView(const ToolsView()));
    expect(
      tester.getSemantics(find.text('Merge')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    semantics.dispose();
  });
}
