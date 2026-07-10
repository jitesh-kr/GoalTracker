# Project Memory: Goal Tracker Mac App

## 1. Project Overview & Rules
- **Core Goal:** Native macOS goal tracker utilizing a completely local SLM (via MLX) to generate scalable micro-task roadmaps based on user-defined timeframes.
- **Hardware Target:** Apple Mac M1 (8GB RAM). Extremely memory-conscious architecture.
- **UI Architecture:** Dual Interface (Main Window for full schedule + Menu Bar Extra popover for daily micro-tasks).
- **Core Principles:** 
  - Strict DRY (Don't Repeat Yourself) styling via decoupled view components.
  - No generic AI comments or naming conventions. Maintain human-written code quality.
  - SwiftData for localized zero-cloud persistence.

## 2. Technical Architecture & Tech Stack
- **Framework:** SwiftUI (Targeting macOS 13+)
- **Database:** SwiftData
- **Local AI:** MLX Swift / Core ML (Model: 4-bit Quantized Llama-3 8B or OpenELM)

## 3. Project Status & Roadmap

### Phase 1: Core Architecture & Data Layout
- [x] Initialize SwiftUI Project Structure with Main Window & Menu Bar Extra skeleton.
- [x] Define SwiftData Schema (`Goal`, `Task`, `TimelineConfiguration`).
- [x] Implement `TaskStore` Service layer for data management.

### Phase 2: Local AI & Processing Layer
- [ ] Implement `LocalAIService` placeholder using the MLX framework.
- [ ] Construct local prompt injection logic for user goals and timelines.
- [ ] Build memory management wrapper to load/unload the SLM on generation.

### Phase 3: UI Implementation (DRY Components)
- [x] Build reusable UI card, button, and row views in `Views/Components/`.
- [x] Complete `FullScheduleView` (Main Window Layout).
- [x] Complete `MenuBarTaskView` (Menu Bar Popover Layout).

### Phase 4: Recalibration Logic & Polish
- [ ] Write logic to silently recalculate remaining timeline when micro-tasks are missed.
- [ ] Generate local Swift-DocC API documentation.

## 4. Most Recent Changes (Log)
- Resolved a layout rendering issue where hidden background shortcut buttons were drawn as small empty gray squares on macOS, wrapping them in a completely invisible, non-interactive container.
- Integrated system-wide keyboard shortcuts (`Cmd + N`, `Cmd + D`, `Cmd + R`) and created the native `ShortcutsHelpView` popover sheet.
- Added a "Shortcuts" button to the Dashboard and main toolbar for quick keyboard layout guide discovery.
- Refactored sidebar navigation using a custom type-safe `SidebarSelection` enum to resolve the SwiftUI blank dashboard rendering bug.
- Implemented native macOS goal deletion features: trailing swipe-to-delete actions, right-click context menus, and a `Cmd + Delete` keyboard shortcut.
- Created and integrated `DashboardView.swift` to serve as the unified landing dashboard, featuring aggregated metrics, today's focus tasks list with check toggles, active milestone progress indicators, and quick action bars.
- Updated `FullScheduleView.swift` to default to `DashboardView` and added a "Dashboard" selection row at the top of the sidebar.
- Fully implemented the base entry-point in `GoalTrackerApp.swift` with distinct `main-dashboard` WindowGroup, standard sidebar commands, default size constraints, and MenuBarExtra scenes.
- Enhanced `MenuBarTaskView.swift` by integrating navigation controls ("Open Dashboard") via the `@Environment(\.openWindow)` action, as well as a "Quit" shortcut.
- Implemented `TaskStore` service layer handling SwiftData transactions, mock roadmap generation, and silent timeline recalibration.
- Created reusable components: `DashboardCard`, `GoalProgressBar`, `MacActionButton`, and `GoalTaskRow` in `Views/Components/`.
- Verified compilation is fully clean with zero warnings.

## 5. Active Task / Immediate Next Step
- Implement `LocalAIService` inside `Services/LocalAIService/` using the MLX Swift framework to load, query, and unload a local LLM/SLM.
