# Development progress

**Current phase:** 1, `feature/project-setup`
**State:** complete, waiting for the owner's review

## Last completed work

Requirements, architecture, database design, screen layouts, dependency review with an engine trial, roadmap and risks.

## Outstanding

- The owner's approval of the layouts and dependencies.
- The Android SDK cannot be downloaded in the cloud workspace (`dl.google.com` is blocked).
- The proposed IDs `com.diiosolns.nizypdf` have not been checked against existing store registrations.
- Whether the repository should be public. It was public on 27 December 2026, while the brief asks for private by default.

## Next step

Phase 2 on `feature/ui-design-system`, branched from `develop`:

1. Run `flutter create --org com.diiosolns --project-name nizy_pdf --platforms android,ios .`, then set both IDs to `com.diiosolns.nizypdf`, because the default would be different.
2. Set Android minimum 24 and target 36, and iOS minimum 15.0.
3. Add `material_ui`, pin the packages from the dependency review, and forbid the old Material import.
4. Build the theme, logo, icons, splash, four-tab shell and shared components, with widget tests.
