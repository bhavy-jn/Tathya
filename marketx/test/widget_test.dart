import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:marketx/app/app.dart';
import 'package:marketx/app/providers.dart';
import 'package:marketx/data/mock/mock_products.dart';
import 'package:marketx/data/mock/mock_intelligence.dart';
import 'package:marketx/features/claim_gap/screens/claim_gap_screen.dart';
import 'package:marketx/features/demand_ghost/screens/demand_ghost_screen.dart';
import 'package:marketx/features/ghost_market/screens/ghost_market_screen.dart';
import 'package:marketx/features/investigation/screens/product_investigation_screen.dart';
import 'package:marketx/features/recommendation/screens/recommendation_screen.dart';

Future<void> _pumpBounded(
  WidgetTester tester, {
  Duration total = const Duration(milliseconds: 900),
  Duration step = const Duration(milliseconds: 150),
}) async {
  int steps = (total.inMilliseconds / step.inMilliseconds).ceil();
  for (int i = 0; i < steps; i++) {
    await tester.pump(step);
  }
}

void main() {
  group('MarketX Responsive Smoke Tests', () {
    for (final size in [
      const Size(1366, 768),
      const Size(1024, 768),
      const Size(800, 600),
      const Size(390, 844),
    ]) {
      testWidgets(
        'Overview renders cleanly without overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (WidgetTester tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            const ProviderScope(child: MarketXApp()),
          );
          await _pumpBounded(tester);

          expect(find.text('Tathya'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  group('Phase 2 Intelligence Flows', () {
    testWidgets('Product selection updates selectedProductProvider and finishes simulation',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: ProductInvestigationScreen()),
          ),
        ),
      );
      await _pumpBounded(tester);

      final laptop = MockProducts.sampleCatalog
          .firstWhere((p) => p.id == 'prod_laptop_01');

      final laptopCard = find.byKey(const ValueKey('product_card_prod_laptop_01'));
      await tester.ensureVisible(laptopCard);
      await tester.tap(laptopCard);
      await tester.pump();

      expect(container.read(selectedProductProvider).id, laptop.id);
      expect(find.textContaining('MX-INV-2026-'), findsOneWidget);

      // Advance simulation timer to completion so no periodic timer remains active.
      await _pumpBounded(tester, total: const Duration(milliseconds: 3500));
      expect(container.read(investigationStatusProvider), 'completed');
      expect(find.text('View ClaimGap Report'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ClaimGapScreen renders product-specific claims for laptop vs earbuds',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final laptop = MockProducts.sampleCatalog
          .firstWhere((p) => p.id == 'prod_laptop_01');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedProductProvider.overrideWith((ref) => laptop),
          ],
          child: const MaterialApp(
            home: Scaffold(body: ClaimGapScreen()),
          ),
        ),
      );
      await _pumpBounded(tester);

      expect(find.text('Vortex G15 Gaming Laptop'), findsOneWidget);
      expect(find.text('Claim Gap Score: 6.5 / 10'), findsOneWidget);
      expect(
        find.text('"15.6" FHD 144Hz 100% sRGB Color-Accurate Display"'),
        findsOneWidget,
      );
      expect(find.textContaining('40 Hours Total Playback'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('GhostMarketScreen node selection highlights and updates details without reload',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final laptop = MockProducts.sampleCatalog
          .firstWhere((p) => p.id == 'prod_laptop_01');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedProductProvider.overrideWith((ref) => laptop),
          ],
          child: const MaterialApp(
            home: Scaffold(body: GhostMarketScreen()),
          ),
        ),
      );
      await _pumpBounded(tester);

      final nodeFinder = find.byKey(const ValueKey('graph_node_rel_lap_01'));
      expect(nodeFinder, findsOneWidget);

      await tester.ensureVisible(nodeFinder);
      await tester.tap(nodeFinder);
      await tester.pump(const Duration(milliseconds: 50));

      // No CircularProgressIndicator reload on node tap; detail card updates immediately.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.textContaining('Tongfang ODM Platform (GK5N Series)'),
        findsOneWidget,
      );
      expect(find.text('Similarity: 95.1%'), findsOneWidget);
      await _pumpBounded(tester, total: const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
    });

    testWidgets('DemandGhostScreen handles category, problem, location, and empty inputs',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: DemandGhostScreen()),
          ),
        ),
      );
      await _pumpBounded(tester);

      // Update Category, Problem, and Location inputs
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_category_input')),
          matching: find.byType(TextField),
        ),
        'Gaming Laptops',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_problem_input')),
          matching: find.byType(TextField),
        ),
        'Thermal throttling',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_location_input')),
          matching: find.byType(TextField),
        ),
        'India',
      );

      await tester.tap(find.byKey(const ValueKey('discover_demand_button')));
      await _pumpBounded(tester);

      expect(container.read(demandCategoryQueryProvider), 'Gaming Laptops');
      expect(container.read(demandProblemQueryProvider), 'Thermal throttling');
      expect(container.read(demandLocationQueryProvider), 'India');
      expect(
        find.textContaining('Sub-₹65,000 Creator-Ready Gaming Laptop'),
        findsWidgets,
      );
      expect(
        find.textContaining('no unverified regional demand claims added'),
        findsOneWidget,
      );

      // Empty inputs handled gracefully
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_category_input')),
          matching: find.byType(TextField),
        ),
        '',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_problem_input')),
          matching: find.byType(TextField),
        ),
        '',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('demand_location_input')),
          matching: find.byType(TextField),
        ),
        '',
      );

      await tester.tap(find.byKey(const ValueKey('discover_demand_button')));
      await _pumpBounded(tester);

      expect(
        find.textContaining('All Monitored Categories'),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('RecommendationScreen shows category-appropriate alternatives',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final laptop = MockProducts.sampleCatalog
          .firstWhere((p) => p.id == 'prod_laptop_01');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedProductProvider.overrideWith((ref) => laptop),
          ],
          child: const MaterialApp(
            home: Scaffold(body: RecommendationScreen()),
          ),
        ),
      );
      await _pumpBounded(tester);

      expect(find.text('Nitro-X 15 (Ryzen 7 Edition)'), findsOneWidget);
      expect(find.text('98.7% sRGB Verified'), findsOneWidget);
      expect(find.text('SoundPulse Wave 3 Pro'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Sidebar navigation switches between Overview, Engines, and Recommendation',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const ProviderScope(child: MarketXApp()));
      await _pumpBounded(tester);

      await tester.tap(find.text('Product Investigation'));
      await _pumpBounded(tester);
      expect(find.text('Product Investigation Hub'), findsOneWidget);

      await tester.tap(find.text('ClaimGap'));
      await _pumpBounded(tester);
      expect(find.text('ENGINE 01 • CLAIMGAP ANALYSIS'), findsOneWidget);

      await tester.tap(find.text('GhostMarket'));
      await _pumpBounded(tester);
      expect(find.text('ENGINE 02 • GHOSTMARKET MAPPER'), findsOneWidget);

      await tester.tap(find.text('DemandGhost'));
      await _pumpBounded(tester);
      expect(find.text('ENGINE 03 • DEMANDGHOST RADAR'), findsOneWidget);

      await tester.tap(find.text('Our Recommendation'));
      await _pumpBounded(tester);
      expect(find.text('Tathya Recommendation Engine'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Unified Investigation Workflow propagates context across all engines and history',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // TEST 1: Search iPhone 17
      startUnifiedInvestigation(container, 'iPhone 17');
      final iphoneProd = container.read(selectedProductProvider);
      expect(iphoneProd.name, 'iPhone 17');
      expect(iphoneProd.brand, 'Apple');
      expect(iphoneProd.category, 'Smartphones & Mobile Tech');
      expect(container.read(recentInvestigationsProvider).first.query, 'iPhone 17');

      final iphoneClaimGap = MockIntelligence.getClaimGapForProduct(iphoneProd);
      expect(iphoneClaimGap.claims.first.category, 'Battery & Power');
      expect(iphoneClaimGap.claims.first.originalClaim, contains('5G'));

      final iphoneRec = MockIntelligence.getRecommendationForProduct(iphoneProd);
      expect(iphoneRec.recommendedProduct.category, 'Smartphones & Mobile Tech');
      expect(iphoneRec.recommendedProduct.name, contains('Samsung'));

      // TEST 2: Search Samsung Galaxy S24 5G 256GB
      startUnifiedInvestigation(container, 'Samsung Galaxy S24 5G 256GB');
      final samsungProd = container.read(selectedProductProvider);
      expect(samsungProd.name, 'Samsung Galaxy S24 5G 256GB');
      expect(samsungProd.brand, 'Samsung');
      expect(samsungProd.category, 'Smartphones & Mobile Tech');

      // TEST 3: Search boAt Airdopes 141
      startUnifiedInvestigation(container, 'boAt Airdopes 141');
      final boatProd = container.read(selectedProductProvider);
      expect(boatProd.name, 'boAt Airdopes 141');
      expect(boatProd.category, 'Consumer Audio & Accessories');

      // TEST 4: Restore iPhone 17 from History
      final pastIphone = container.read(recentInvestigationsProvider).firstWhere((r) => r.query == 'iPhone 17');
      restoreInvestigationRecord(container, pastIphone);
      expect(container.read(selectedProductProvider).name, 'iPhone 17');
      expect(container.read(selectedProductProvider).brand, 'Apple');
    });
  });
}
