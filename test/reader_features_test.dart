import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:aeropdf/features/reader/widgets/reader_app_bar.dart';
import 'package:aeropdf/features/reader/widgets/reader_search_bar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('reader overflow menu invokes Share PDF', (tester) async {
    final undoController = UndoHistoryController();
    addTearDown(undoController.dispose);
    var didShare = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderAppBar(
            title: 'Document',
            cs: ThemeData.light().colorScheme,
            bgLight: Colors.white,
            undoController: undoController,
            onSaveAnnotations: () {},
            onStartSearch: () {},
            onOpenInsights: () {},
            onSharePdf: () => didShare = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();

    final menuLabels = tester
        .widgetList<PopupMenuItem<int>>(find.byType(PopupMenuItem<int>))
        .map(
          (item) =>
              (item.child as Row).children.whereType<Text>().single.data,
        )
        .toList();
    expect(menuLabels, ['Search Document', 'AI Insights', 'Share PDF']);

    await tester.tap(find.text('Share PDF'));
    await tester.pumpAndSettle();

    expect(didShare, isTrue);
  });

  testWidgets('reader search input forwards a complete multi-word query',
      (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);
    String? submittedQuery;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReaderSearchBar(
            cs: ThemeData.light().colorScheme,
            bgLight: Colors.white,
            searchController: controller,
            searchFocusNode: focusNode,
            searchResult: null,
            onCloseSearch: () {},
            onSearchChanged: (query) => submittedQuery = query,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Ankan Chatterjee');

    expect(submittedQuery, 'Ankan Chatterjee');
  });
}
