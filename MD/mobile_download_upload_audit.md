# Mobile Download & Upload Feature Audit – 2025-10-07

## Overview
Reviewed user-facing download/export entry points and added minimal implementations where possible. These flows now rely on backend-provided URLs or persistent file output so QA can validate the end-to-end experience.

## Modules

### Inventory Export (`InventoryPage`)
- App bar now exposes an export action that gathers the current inventory view (respecting category/status filters) and saves it to `inventory_export_<timestamp>.json` under the app documents directory.
- Uses `/bulk/export` with `model=inventory_items` and writes the JSON with indentation so it can be inspected or shared manually.
- User feedback surfaces the saved path via Snackbar; failures bubble the error message.

### Patient Documents (`MyDocumentsPage`)
- Tap now launches the document’s `download_url`/`url`/`link` using `url_launcher` (external application).
- If the payload lacks a usable link, a Snackbar surfaces “Document download link unavailable.”
- No upload action exposed on mobile; document creation remains server-side.

### Patient Invoices (`MyInvoicesPage`)
- List items launch `download_url`/`pdf_url`/`url` via `url_launcher` with identical fallback messaging.
- Exports/printing not yet implemented beyond opening the remote asset.

### Settings Export (`SettingsPage`)
- Export writes `geraye_settings_export.json` to the application documents directory and records the path in `LocalStorageService` (`settings_export_last_path`).
- UI now shows a Snackbar indicating the saved destination.
- Import menu option removed until file picker integration is ready.

## Outstanding Items
- Backend must provide valid `download_url` (or equivalent) fields for documents/invoices; otherwise the UI will surface the fallback message.
- Consider integrating a sharing workflow (`share_plus`) or download-to-Downloads-folder enhancement for better UX.
- Settings import flow still unimplemented (menu hidden). Track separately once requirements are finalised.
