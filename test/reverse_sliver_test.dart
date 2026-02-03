import 'package:extended_sliver/extended_sliver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SliverToNestedScrollBoxAdapter reverse mode', () {
    testWidgets('slivers should not overlap in reverse mode',
        (WidgetTester tester) async {
      final ScrollController scrollController = ScrollController();
      final List<String> scrollLog = [];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              reverse: true,
              controller: scrollController,
              slivers: [
                // Header - should be at bottom in reverse mode
                SliverToBoxAdapter(
                  child: Container(
                    key: const Key('header'),
                    height: 100,
                    color: Colors.red,
                  ),
                ),
                // Nested scroll adapter
                SliverToNestedScrollBoxAdapter(
                  key: const Key('webview'),
                  reverse: true,
                  childExtent: 2000, // Simulated scroll height
                  onScrollOffsetChanged: (double offset) {
                    scrollLog.add('scrollOffset: $offset');
                  },
                  child: Container(
                    key: const Key('webview_child'),
                    color: Colors.blue,
                  ),
                ),
                // Footer - should be at top in reverse mode
                SliverToBoxAdapter(
                  child: Container(
                    key: const Key('footer'),
                    height: 200,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Get render boxes
      final Finder headerFinder = find.byKey(const Key('header'));
      final Finder webviewChildFinder = find.byKey(const Key('webview_child'));

      expect(headerFinder, findsOneWidget);
      expect(webviewChildFinder, findsOneWidget);

      final RenderBox headerBox =
          tester.renderObject<RenderBox>(headerFinder);
      final RenderBox webviewBox =
          tester.renderObject<RenderBox>(webviewChildFinder);

      // Get global positions
      final Offset headerPos = headerBox.localToGlobal(Offset.zero);
      final Offset webviewPos = webviewBox.localToGlobal(Offset.zero);

      debugPrint('=== Initial State (scrollOffset: 0) ===');
      debugPrint('Header: pos=$headerPos, size=${headerBox.size}');
      debugPrint('WebView: pos=$webviewPos, size=${webviewBox.size}');

      // Check no overlap between Header and WebView
      final double webviewBottom = webviewPos.dy + webviewBox.size.height;
      final double headerTop = headerPos.dy;

      debugPrint('=== Overlap Check ===');
      debugPrint('WebView bottom: $webviewBottom');
      debugPrint('Header top: $headerTop');

      // WebView bottom should be <= Header top (no overlap)
      final bool hasOverlap = webviewBottom > headerTop + 1;
      debugPrint('Has overlap: $hasOverlap');

      expect(hasOverlap, isFalse,
          reason: 'WebView should not overlap with Header. '
              'WebView bottom ($webviewBottom) should be <= Header top ($headerTop)');

      // Now scroll to see Footer
      debugPrint('\n=== Scrolling to 1900 to see Footer ===');
      scrollController.jumpTo(1900);
      await tester.pumpAndSettle();

      final Finder footerFinder = find.byKey(const Key('footer'));
      expect(footerFinder, findsOneWidget);

      final RenderBox footerBox = tester.renderObject<RenderBox>(footerFinder);
      final Offset headerPos2 = headerBox.localToGlobal(Offset.zero);
      final Offset webviewPos2 = webviewBox.localToGlobal(Offset.zero);
      final Offset footerPos2 = footerBox.localToGlobal(Offset.zero);

      debugPrint('Header: pos=$headerPos2, size=${headerBox.size}');
      debugPrint('WebView: pos=$webviewPos2, size=${webviewBox.size}');
      debugPrint('Footer: pos=$footerPos2, size=${footerBox.size}');

      // Check Footer and WebView don't overlap
      final double footerBottom2 = footerPos2.dy + footerBox.size.height;
      final double webviewTop2 = webviewPos2.dy;

      debugPrint('=== Overlap Check After Scroll ===');
      debugPrint('Footer bottom: $footerBottom2');
      debugPrint('WebView top: $webviewTop2');

      final bool hasOverlap2 = footerBottom2 > webviewTop2 + 1;
      debugPrint('Footer overlaps WebView: $hasOverlap2');

      expect(hasOverlap2, isFalse,
          reason: 'Footer should not overlap with WebView. '
              'Footer bottom ($footerBottom2) should be <= WebView top ($webviewTop2)');

      // Print scroll log
      debugPrint('\n=== Scroll Offset Log ===');
      scrollLog.forEach(debugPrint);

      scrollController.dispose();
    });

    testWidgets('scroll offset callback should be inverted in reverse mode',
        (WidgetTester tester) async {
      final ScrollController scrollController = ScrollController();
      final List<double> scrollOffsets = [];

      const double childExtent = 2000;
      const double viewportHeight = 600; // Default test viewport

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              reverse: true,
              controller: scrollController,
              slivers: [
                SliverToNestedScrollBoxAdapter(
                  reverse: true,
                  childExtent: childExtent,
                  onScrollOffsetChanged: (double offset) {
                    scrollOffsets.add(offset);
                    debugPrint('onScrollOffsetChanged: $offset');
                  },
                  child: Container(color: Colors.blue),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      debugPrint('=== Initial scroll offset callback ===');
      debugPrint('Last offset: ${scrollOffsets.isNotEmpty ? scrollOffsets.last : "none"}');

      // In reverse mode at scrollOffset=0, the nested scrollable should show
      // the bottom of its content, so onScrollOffsetChanged should receive
      // maxScrollOffset (childExtent - viewportHeight)
      final double expectedMaxOffset = childExtent - viewportHeight;
      debugPrint('Expected max offset: $expectedMaxOffset');

      if (scrollOffsets.isNotEmpty) {
        // The initial offset should be close to maxScrollOffset
        expect(scrollOffsets.last, closeTo(expectedMaxOffset, 100));
      }

      // Scroll to the end
      debugPrint('\n=== Scrolling to end ===');
      scrollController.jumpTo(childExtent - viewportHeight);
      await tester.pumpAndSettle();

      debugPrint('Last offset after scroll: ${scrollOffsets.last}');

      // At the end of scroll, onScrollOffsetChanged should receive 0
      // (showing the top of nested content)
      expect(scrollOffsets.last, closeTo(0, 100));

      scrollController.dispose();
    });

    testWidgets('child size should equal paintExtent in reverse mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomScrollView(
              reverse: true,
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    key: const Key('header'),
                    height: 100,
                    color: Colors.red,
                  ),
                ),
                SliverToNestedScrollBoxAdapter(
                  key: const Key('adapter'),
                  reverse: true,
                  childExtent: 2000,
                  onScrollOffsetChanged: (double offset) {},
                  child: Container(
                    key: const Key('child'),
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final Finder childFinder = find.byKey(const Key('child'));
      final RenderBox childBox = tester.renderObject<RenderBox>(childFinder);

      debugPrint('=== Child Size Check ===');
      debugPrint('Child size: ${childBox.size}');

      // In reverse mode, child height should be limited to available space
      // (viewport height - header height = 600 - 100 = 500)
      // This prevents the child from overlapping with header
      const double expectedMaxHeight = 600.0 - 100.0; // viewport - header
      debugPrint('Expected max height: $expectedMaxHeight');

      expect(childBox.size.height, lessThanOrEqualTo(expectedMaxHeight + 1),
          reason: 'Child height should not exceed available paintExtent');
    });
  });
}
