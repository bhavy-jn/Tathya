# MarketX — AI Product & Market Intelligence Platform (Phase 1 & Phase 2 Complete)

> **"One Search. Three Intelligence Engines. One Clear Recommendation."**

MarketX is a premium SaaS frontend application built with Flutter Web, engineered for AI-driven product truth, white-label manufacturer mapping, and unmet market demand discovery.

---

## 🎨 Botanical Color System

MarketX adheres to a strict 5-color botanical palette:

- **Primary Dark Green (`#0A3323`)**: Main sidebar, hero banner, dark cards, section headers, and branding.
- **Moss Green (`#839958`)**: Primary action buttons, active navigation indicators, highlight badges, and chart metrics.
- **Beige (`#F7F4D5`)**: Light background surface, main typography on dark backgrounds, subtle light fills.
- **Rosy Brown (`#D3968C`)**: Secondary accents, ClaimGap engine indicators, warning tags.
- **Midnight Green (`#105666`)**: Secondary data visualizations, GhostMarket engine indicators, dark contrast text.

---

## 🚀 Key Features Implemented

### Phase 1: SaaS Shell & Overview Dashboard
- **Collapsible Left Sidebar**: MarketX logo, active page indicator, smooth hover effects, section headers, and collapse/expand toggle.
- **Top Navigation Bar**: Dynamic breadcrumbs, active page title, search shortcut trigger (`Ctrl + K`), notification badge with popover alerts, and profile avatar with interactive user menu.
- **Responsive Layout**: Adapts gracefully across Desktop (1366px+), Tablet, and Mobile devices (with drawer navigation).
- **Overview Dashboard**: Hero section with interactive search, 3 engine cards, 5-step visual pipeline, live system telemetry metrics, and recent investigation log with detailed modal.

### Phase 2: Full Product Experiences & Intelligence Engines
- **Product Investigation (`/investigation`)**:
  - Interactive catalog filtering & search by product/brand/category.
  - Active Investigation Console with real-time simulated progress steps across ClaimGap, GhostMarket, and DemandGhost.
  - Seamless navigation to all completed engine reports and recommendation layer.
- **ClaimGap Intelligence (`/claim-gap`)**:
  - Product overview & extracted brand claims evaluation (Supported, Contradicted, Mixed, Insufficient Data).
  - Sentiment distribution breakdown (Positive vs Negative vs Mixed).
  - Evidence & benchmark sources distinguishing verified laboratory facts from user opinions.
- **GhostMarket Engine (`/ghost-market`)**:
  - Interactive CustomPainter relationship node graph connecting central products to ODM rebadge candidates.
  - Matching reasons breakdown (SoC, PCB geometry, contract manufacturer IDs).
  - Cross-brand specification comparison matrix.
- **DemandGhost Radar (`/demand-ghost` & `/demand-discovery`)**:
  - Category, customer problem, and geographic region query input.
  - 5-Pillar discovery results: Recurring Problems, Requested Features, Unmet Needs, Limitations, and Opportunities.
  - Aggregated demand clusters & commercial opportunity cards.
- **Our Recommendation Layer (`/recommendation`)**:
  - Originally searched product vs recommended alternative comparison cards.
  - Feature-by-feature evaluation table with winner indicators.
  - Evidence-backed selection reason and trade-offs breakdown.

---

## 📁 Architecture Overview

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    providers.dart
    theme/
      app_colors.dart
      app_theme.dart
      app_typography.dart
  core/
    constants/
      app_constants.dart
    utils/
      responsive_layout.dart
    widgets/
      app_button.dart
      app_card.dart
      app_chip.dart
      app_lottie_player.dart
      app_search_input.dart
      animated_fallbacks.dart
      empty_state_view.dart
      status_badge.dart
  data/
    models/
      product_model.dart
      claim_gap_model.dart
      ghost_market_model.dart
      demand_ghost_model.dart
      recommendation_model.dart
      investigation_model.dart
    repositories/
      intelligence_repository.dart
      investigation_repository.dart
    mock/
      mock_products.dart
      mock_intelligence.dart
      mock_data.dart
  features/
    shell/
      screens/app_shell_screen.dart
      widgets/sidebar.dart
      widgets/top_navigation.dart
      widgets/profile_menu_dialog.dart
      widgets/notification_popover.dart
    overview/
      screens/overview_screen.dart
      widgets/hero_section.dart
      widgets/intelligence_engine_cards.dart
      widgets/how_it_works_section.dart
      widgets/statistics_section.dart
      widgets/recent_investigations_section.dart
      widgets/investigation_detail_dialog.dart
    investigation/
      screens/product_investigation_screen.dart
    claim_gap/
      screens/claim_gap_screen.dart
    ghost_market/
      screens/ghost_market_screen.dart
    demand_ghost/
      screens/demand_ghost_screen.dart
      screens/demand_discovery_screen.dart
    recommendation/
      screens/recommendation_screen.dart
    history/
    settings/
```

---

## 🛠️ Tech Stack

- **Framework**: Flutter Web (Material 3)
- **Language**: Dart
- **State Management**: Flutter Riverpod (`flutter_riverpod`)
- **Routing**: GoRouter (`go_router`)
- **Typography**: Google Fonts (`google_fonts` — Plus Jakarta Sans & JetBrains Mono)
- **Animations**: Lottie (`lottie`), `flutter_animate`, and Custom Canvas Painters
- **HTTP/API Client (Phase 3 Prep)**: Dio (`dio`)

---

## 💻 Running the Application

1. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run in Chrome (Development)**:
   ```bash
   flutter run -d chrome
   ```

3. **Build Release Version for Web**:
   ```bash
   flutter build web --release
   ```
