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
- [x] Implement `LocalAIService` placeholder using the MLX framework.
- [x] Construct local prompt injection logic for user goals and timelines.
- [x] Build memory management wrapper to load/unload the SLM on generation.

### Phase 3: UI Implementation (DRY Components)
- [x] Build reusable UI card, button, and row views in `Views/Components/`.
- [x] Complete `FullScheduleView` (Main Window Layout).
- [x] Complete `MenuBarTaskView` (Menu Bar Popover Layout).

### Phase 4: Recalibration Logic & Polish
- [x] Write logic to silently recalculate remaining timeline when micro-tasks are missed.
- [ ] Generate local Swift-DocC API documentation.

## 4. Most Recent Changes (Log)
- Implemented production-ready `LocalAIService.swift` orchestrator with observable `GenerationPhase` state for UI binding, coordinating prompt→load→infer→parse→teardown pipeline.
- Implemented `ModelManager.swift` with MLX Swift / `MLXHuggingFace` integration targeting `Qwen3-4B-4bit` (~2.5GB), including aggressive memory unloading (`GPU.set(cacheLimit: 0)` + `GPU.clearCache()`) after each generation to respect M1/8GB RAM.
- Implemented `PromptEngineer.swift` with structured system+user prompt construction that instructs the LLM to return a strict JSON array of micro-task strings, scaled to user background and timeline.
- Built multi-strategy `ResponseParser` (JSON array extraction → fenced code block fallback → line-split fallback) for robust handling of varied LLM output formats.
- Defined `LocalAIError` enum with descriptive cases for model-not-loaded, generation-failed, and parsing-failed states.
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
- Fixed `ModelManager` compilation errors by manually constructing `MLXLMCommon` bridges (`HubBridge`, `TokenizerBridge`, `TransformersLoader`), bypassing a Swift compiler bug related to macro namespace resolution with the `HuggingFace` module.
- Resolved MLX memory warning by updating deprecated `GPU.Memory` cache calls to the correct `MLX.Memory` namespace.
- Wired `LocalAIService` directly into `GoalTrackerApp` environment state.
- Refactored `TaskStore.generateRoadmap` to asynchronously await `aiService.generateRoadmapTasks`, passing user-defined parameters to dynamically construct real JSON roadmap segments instead of mocks.
- Implemented state-driven UI in `GoalDetailView` (disabled buttons and loading strings) that automatically reacts to `LocalAIService.generationPhase`.

## 5. Active Task / Immediate Next Step
- [ ] Generate local Swift-DocC API documentation for the project.
- [ ] Thoroughly test the app locally with `Qwen3-4B-4bit` to verify that memory doesn't spike beyond ~4GB during inference and generation produces correctly structured JSON tasks.
