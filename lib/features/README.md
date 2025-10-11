# Mobile Feature Registry

Phase 2 introduces a declarative registry for navigation tiles so we can reuse feature shells across apps.

- `feature_entry.dart` defines the data model (`FeatureEntry`) and a `FeatureNavigator` callback (takes `BuildContext`).
- `feature_registry.dart` lists all top-level features. Each entry specifies:
  - `id`: unique slug for analytics/flags.
  - `title`, `subtitle`, `icon`: UI metadata for the navigation card.
  - `personas`: which `MobilePersona` values should see the feature.
  - `requiredModules`: module keys that must be present (`ModuleAccess::canView`).
  - `onTap`: navigation callback using `AppNavigation` helpers.
- `HomePage` now asks `FeatureRegistry.featuresFor(persona, moduleMap)` for the available entries and builds:
  - quick actions (top 3 entries in the header)
  - the grid of navigation cards

To add a new feature (e.g., “Telehealth”):
1. Implement the screen + router entry (`AppNavigation.toTelehealth`).
2. Append a `FeatureEntry` to `_entries` with the right persona/module mapping.
3. (Optional) Add module metadata on the backend (`ModuleAccess::definitions`) so the feature lights up when roles allow it.

This lets future mobile apps pick features selectively—other clients can compose their own registry list or override entries if needed.
