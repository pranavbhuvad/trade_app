# 021 Trade App - Flutter Assignment

A real-time simulated stock trading mobile application built with **Flutter**, **Riverpod**, and **ScreenUtil**. The app features a live market mock feed, customizable and reorderable watchlists, order execution with inline margin validations, and a portfolio holdings screen with live P&L tracking.


---

## 🚀 Key Features

### 1. Watchlists & Drag-Reorder
- **Multiple Watchlists:** Create, rename, delete, and switch across multiple watchlists.
- **Stock Management:** Add stocks from the 10 supported symbols and remove them instantly.
- **Reordering:** Drag-and-drop reordering without breaking live stream tick bindings.
- **Persistence:** Watchlists and active configurations persist locally across app restarts.
- **Quick Order Entry:** Tapping any stock row opens the pre-filled Buy/Sell order ticket.

### 2. Real-Time Market Feed & Stress Testing
- **Single Source of Truth:** Centralized `MockMarketFeed` broadcasting continuous price updates.
- **Configurable Speed Controller:** Real-time debug switcher for:
  - **Normal:** 1,000 ms / tick (1 tick/sec)
  - **Fast:** 200 ms / tick (5 ticks/sec)
  - **Stress Test:** 20 ms / tick (50+ ticks/sec total throughput)
- **High-Performance UI:** Isolated widget subscriptions via Riverpod family providers to avoid unnecessary full-list re-renders and frame drops.
- **Visual Flash Indicators:** Animated color flashes on price updates (Green for tick up, Red for tick down).

### 3. Buy/Sell Order Ticket
- **Pre-filled Order Form:** Pre-fills stock symbol and tracks real-time LTP while open.
- **Decimal Precision:** Financial calculations powered by the `decimal` package to eliminate IEEE-754 floating-point drift.
- **Inline Validation:**
  - Blocks zero, negative, or non-integer quantities.
  - Validates available wallet margin on **BUY** orders.
  - Validates available stock quantity on **SELL** orders.
- **Order Execution:** Instantly updates wallet balance, logs trade history, and syncs portfolio holdings.

### 4. Holdings & Live Portfolio P&L
- **Live Position Tracking:** Shows Symbol, Quantity, Average Cost, LTP, Current Value, and live P&L (₹ and %).
- **Aggregate Summary:** Real-time top summary displaying Total Invested, Total Current Value, and Overall P&L.
- **Dynamic Sorting:** Sortable by **P&L** (default descending), **Symbol** (A–Z), and **Current Value**.
- **Lifecycle Updates:** Automatic weighted average cost calculation on new buys and position removal when quantity drops to zero.

---

## 🛠️ Tech Stack & Architecture

- **Framework:** Flutter (Stable Channel)
- **State Management:** `flutter_riverpod` (StateNotifier, StreamProvider, Family Selectors)
- **UI Responsiveness:** `flutter_screenutil` (Designed for 390x844 viewport)
- **Precision Math:** `decimal` (Exact currency and order value arithmetic)
- **Local Persistence:** `shared_preferences` (JSON serialization without complex DB dependencies)
- **Architecture:** Feature-first modular structure:

```text
lib/
├── main.dart
├── core/
│   ├── constants/app_stocks.dart
│   ├── theme/app_colors.dart
│   ├── utils/decimal_formatter.dart
│   └── services/storage_service.dart
└── features/
    ├── market_feed/        # Real-time mock engine, tick models, live overview UI
    ├── watchlist/          # Multiple watchlists, drag-and-drop reordering
    ├── order_ticket/       # Buy/Sell modal sheet, wallet balance, trade history
    └── holdings/           # Portfolio positions, P&L aggregation, dynamic sorting