import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nix_design/nix_design.dart';

void main() {
  group('NixSliverList & Virtualization', () {
    testWidgets(
      'NixSliverList.builder lazily materializes only viewport-visible items',
      (tester) async {
        final builtIndices = <int>{};

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: CustomScrollView(
                  slivers: [
                    NixSliverList.builder(
                      itemCount: 1000,
                      itemBuilder: (context, index) {
                        builtIndices.add(index);
                        return NixListItem(
                          key: ValueKey<int>(index),
                          title: Text('Row $index'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Row 0'), findsOneWidget);
        expect(find.text('Row 999'), findsNothing);
        expect(builtIndices.length, lessThan(25));
      },
    );

    testWidgets(
      'NixSliverList.builder applies segmented corner radii and DecoratedSliver',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: CustomScrollView(
                  slivers: [
                    NixSliverList.builder(
                      itemCount: 3,
                      playingIndex: 1,
                      itemBuilder: (context, index) => NixListItem(
                        key: ValueKey<int>(index),
                        title: Text('Track $index'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DecoratedSliver), findsOneWidget);
        final scopes = tester
            .widgetList<NixListScope>(find.byType(NixListScope))
            .toList();
        expect(scopes, hasLength(3));
        expect(scopes[0].nextDetached, isTrue);
        expect(scopes[1].isPlaying, isTrue);
        expect(scopes[2].prevDetached, isTrue);
      },
    );

    testWidgets(
      'NixListItem with swipeDirection disabled does not block ancestor PageView horizontal swipe',
      (tester) async {
        final pageController = PageController();
        addTearDown(pageController.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: PageView(
                  controller: pageController,
                  children: [
                    Center(
                      child: NixListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        swipeDirection: NixSwipeDirection.disabled,
                        children: [
                          NixListItem(
                            onTap: () {},
                            title: const Text('Page 1 Card'),
                          ),
                        ],
                      ),
                    ),
                    const Center(child: Text('Page 2 Content')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Page 1 Card'), findsOneWidget);

        await tester.fling(
          find.text('Page 1 Card'),
          const Offset(-250.0, 0.0),
          1000.0,
        );
        await tester.pumpAndSettle();

        expect(find.text('Page 2 Content'), findsOneWidget);
      },
    );

    testWidgets(
      'NixListView.builder supports scrollPadding, onReorderStart/onReorderEnd, and scrolled reorder',
      (tester) async {
        bool started = false;
        bool ended = false;
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final items = List<int>.generate(40, (i) => i);

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    return NixListView.builder(
                      controller: controller,
                      enableContainer: false,
                      enableAppearAnimation: false,
                      padding: EdgeInsets.zero,
                      scrollPadding: const EdgeInsets.only(bottom: 100.0),
                      reorderable: true,
                      buildDefaultDragHandles: false,
                      reorderTrigger: NixReorderTrigger.handleOnly,
                      onReorderStart: (_) => started = true,
                      onReorderEnd: () => ended = true,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          final moved = items.removeAt(oldIndex);
                          items.insert(newIndex, moved);
                        });
                      },
                      itemCount: items.length,
                      itemBuilder: (context, i) => NixListItem(
                        key: ValueKey<int>(items[i]),
                        title: Text('Queue Item ${items[i]}'),
                        reorderHandle: NixReorderHandle(
                          key: ValueKey<String>('handle_${items[i]}'),
                          index: i,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        controller.jumpTo(500.0);
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey<String>('handle_10')), findsOneWidget);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byKey(const ValueKey<String>('handle_10'))),
        );
        await gesture.moveBy(const Offset(0.0, 20.0));
        await tester.pump();
        await gesture.moveBy(const Offset(0.0, 80.0));
        await tester.pump();
        expect(started, isTrue);

        await gesture.up();
        await tester.pumpAndSettle();
        expect(ended, isTrue);
        expect(items.indexOf(10), greaterThan(10));
      },
    );

    testWidgets(
      'leftOnly item swiped left can swipe back right to cancel without dismissing',
      (tester) async {
        bool dismissed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: NixListView(
                  children: [
                    NixListItem(
                      swipeDirection: NixSwipeDirection.leftOnly,
                      rightAction: NixSwipeAction(
                        actionType: NixSwipeActionType.dismiss,
                        icon: const Icon(Icons.delete_outline),
                        onTriggered: () => dismissed = true,
                      ),
                      title: const Text('Swipe Back Track'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final initialX = tester.getTopLeft(find.text('Swipe Back Track')).dx;
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Swipe Back Track')),
        );
        // Cross touch slop then swipe left past threshold (-140px on 400px item)
        await gesture.moveBy(const Offset(-25.0, 0.0));
        await tester.pump();
        await gesture.moveBy(const Offset(-220.0, 0.0));
        await tester.pump();
        final swipedLeftX = tester.getTopLeft(find.text('Swipe Back Track')).dx;
        expect(swipedLeftX, lessThan(initialX - 150.0));

        // Swipe back right toward center (must actually move right back to 0)
        await gesture.moveBy(const Offset(190.0, 0.0));
        await tester.pump();
        final returnedX = tester.getTopLeft(find.text('Swipe Back Track')).dx;
        expect(returnedX, greaterThan(swipedLeftX + 140.0));

        await gesture.up();
        await tester.pumpAndSettle();

        expect(dismissed, isFalse);
        expect(
          tester.getTopLeft(find.text('Swipe Back Track')).dx,
          closeTo(initialX, 1.0),
        );
      },
    );

    testWidgets(
      'swiping past threshold and pulling back cancels even if release offset stays beyond threshold',
      (tester) async {
        bool dismissed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: NixListView(
                  children: [
                    NixListItem(
                      swipeDirection: NixSwipeDirection.leftOnly,
                      rightAction: NixSwipeAction(
                        actionType: NixSwipeActionType.dismiss,
                        icon: const Icon(Icons.delete_outline),
                        onTriggered: () => dismissed = true,
                      ),
                      title: const Text('Pull Back Past Threshold'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final initialX = tester
            .getTopLeft(find.text('Pull Back Past Threshold'))
            .dx;
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Pull Back Past Threshold')),
        );
        await gesture.moveBy(const Offset(-25.0, 0.0));
        await tester.pump();
        await gesture.moveBy(const Offset(-240.0, 0.0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.text('Pull Back Past Threshold')).dx,
          lessThan(initialX - 160.0),
        );
        // Pull back +60px (stays around -180px > 140px threshold, but pulled back inward)
        await gesture.moveBy(const Offset(60.0, 0.0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.text('Pull Back Past Threshold')).dx,
          lessThan(initialX - 140.0),
        );
        await gesture.up();
        await tester.pumpAndSettle();

        expect(dismissed, isFalse);
        expect(
          tester.getTopLeft(find.text('Pull Back Past Threshold')).dx,
          closeTo(initialX, 1.0),
        );
      },
    );

    testWidgets(
      'bidirectional swipe back past zero cancels without triggering opposite action',
      (tester) async {
        bool playNext = false;
        bool removed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: NixListView(
                  children: [
                    NixListItem(
                      swipeDirection: NixSwipeDirection.both,
                      leftAction: NixSwipeAction(
                        actionType: NixSwipeActionType.action,
                        icon: const Icon(Icons.playlist_play),
                        onTriggered: () => playNext = true,
                      ),
                      rightAction: NixSwipeAction(
                        actionType: NixSwipeActionType.dismiss,
                        icon: const Icon(Icons.delete_outline),
                        onTriggered: () => removed = true,
                      ),
                      title: const Text('Bidirectional Track'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final initialX = tester.getTopLeft(find.text('Bidirectional Track')).dx;
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('Bidirectional Track')),
        );
        // Cross touch slop then swipe right past threshold
        await gesture.moveBy(const Offset(25.0, 0.0));
        await tester.pump();
        await gesture.moveBy(const Offset(180.0, 0.0));
        await tester.pump();
        expect(
          tester.getTopLeft(find.text('Bidirectional Track')).dx,
          greaterThan(initialX + 140.0),
        );
        // Swipe back left aggressively past zero
        await gesture.moveBy(const Offset(-250.0, 0.0));
        await tester.pump();
        // Clamped cleanly at rest (0.0) without shooting into left side
        expect(
          tester.getTopLeft(find.text('Bidirectional Track')).dx,
          closeTo(initialX, 1.0),
        );

        await gesture.up();
        await tester.pumpAndSettle();

        expect(playNext, isFalse);
        expect(removed, isFalse);
        expect(
          tester.getTopLeft(find.text('Bidirectional Track')).dx,
          closeTo(initialX, 1.0),
        );
      },
    );

    testWidgets('interrupted horizontal drag cancels cleanly back to rest', (
      tester,
    ) async {
      bool dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: NixListView(
                children: [
                  NixListItem(
                    swipeDirection: NixSwipeDirection.leftOnly,
                    rightAction: NixSwipeAction(
                      actionType: NixSwipeActionType.dismiss,
                      icon: const Icon(Icons.delete_outline),
                      onTriggered: () => dismissed = true,
                    ),
                    title: const Text('Cancel Drag Track'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialX = tester.getTopLeft(find.text('Cancel Drag Track')).dx;
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Cancel Drag Track')),
      );
      await gesture.moveBy(const Offset(-25.0, 0.0));
      await tester.pump();
      await gesture.moveBy(const Offset(-120.0, 0.0));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Cancel Drag Track')).dx,
        lessThan(initialX - 50.0),
      );

      await gesture.cancel();
      await tester.pumpAndSettle();

      expect(dismissed, isFalse);
      expect(
        tester.getTopLeft(find.text('Cancel Drag Track')).dx,
        closeTo(initialX, 1.0),
      );
    });

    testWidgets(
      'NixThemeData.listOuterRadius and outerItemRadius override apply 16px outer corners across NixListView and NixSliverList',
      (tester) async {
        BorderRadius? containerDecorationRadius(Finder finder) {
          final widgets = tester.widgetList<NixMotionContainer>(finder);
          for (final w in widgets) {
            final dec = w.decoration;
            if (dec is BoxDecoration && dec.borderRadius is BorderRadius) {
              return dec.borderRadius! as BorderRadius;
            }
          }
          return null;
        }

        // 1. NixThemeData(listOuterRadius: 16.0) applies to NixListView
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              extensions: const [NixThemeData(listOuterRadius: 16.0)],
            ),
            home: const Scaffold(
              body: NixListView(
                children: [
                  NixListItem(title: Text('First')),
                  NixListItem(title: Text('Last')),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final firstRadius = containerDecorationRadius(
          find.descendant(
            of: find.byType(NixListItem).first,
            matching: find.byType(NixMotionContainer),
          ),
        );
        final lastRadius = containerDecorationRadius(
          find.descendant(
            of: find.byType(NixListItem).last,
            matching: find.byType(NixMotionContainer),
          ),
        );
        expect(firstRadius?.topLeft.x, equals(16.0));
        expect(
          firstRadius?.bottomLeft.x,
          equals(NixListPhysics.innerItemRadius),
        );
        expect(lastRadius?.topLeft.x, equals(NixListPhysics.innerItemRadius));
        expect(lastRadius?.bottomLeft.x, equals(16.0));

        // 2. Explicit outerItemRadius: 16.0 applies to NixSliverList without NixThemeData
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CustomScrollView(
                slivers: [
                  NixSliverList.builder(
                    outerItemRadius: 16.0,
                    itemCount: 2,
                    itemBuilder: (_, i) =>
                        NixListItem(title: Text('Sliver $i')),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final sliverFirstRadius = containerDecorationRadius(
          find.descendant(
            of: find.byType(NixListItem).first,
            matching: find.byType(NixMotionContainer),
          ),
        );
        final sliverLastRadius = containerDecorationRadius(
          find.descendant(
            of: find.byType(NixListItem).last,
            matching: find.byType(NixMotionContainer),
          ),
        );
        expect(sliverFirstRadius?.topLeft.x, equals(16.0));
        expect(sliverLastRadius?.bottomRight.x, equals(16.0));
      },
    );
  });
}
