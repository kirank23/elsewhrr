# Elsewhrr documentation

Updated 20 Dec 2026. This folder contains the current mock-app specification, implementation history, backend plan and design references.

## Read in this order

1. `../README.md` — how to run and test the current app.
2. `03 Design system/DESIGN_SYSTEM.md` — current visual and interaction rules.
3. `04 Build prompts/Elsewhrr-flutter-mock-build-prompt.md` — mock-app architecture and feature requirements.
4. `04 Build prompts/PAYMENTS_COMMISSION_ADDENDUM.md` — authoritative replacement for the payment, promo and commission sections.
5. `DECISIONS.md` — implementation decisions; newer entries override older prompt text.
6. `05 Backend/BACKEND_RAZORPAY_BUILD_PROMPT.md` — future real-backend migration plan.

## Source-of-truth order

For the current mock app, use this precedence:

1. Working code and tests.
2. The latest relevant entry in `DECISIONS.md`.
3. `DESIGN_SYSTEM.md` for visual behaviour.
4. The mock build prompt and its addenda for unimplemented or not-yet-decided behaviour.

For the future backend, use `05 Backend/BACKEND_DATA_SPEC.md`, the numbered migrations, and the backend build prompt. Backend documents do not override current mock-app behaviour unless a decision explicitly says so.

## Folder guide

| Folder | Purpose |
| --- | --- |
| `01 Context document` | Original project context document. Reference only. |
| `02 Screens` | Design-canvas source and previews. Visual reference only. |
| `03 Design system` | Current tokens, widgets, navigation and interaction rules. |
| `04 Build prompts` | Main mock-app prompt, completed flow-fix reference, and payment addendum. |
| `05 Backend` | Future Supabase/Razorpay plan and data spec. The migrations and SQL tests are in `../supabase`. |
| `06 Docs` | Product summary, flow audit, legal brief and Mumbai seed research. |
| `07 Whiteboard` | Architecture source data. |
| `08 Logo` | Approved SVG brand assets. |

The flow-fix prompt and flow audit describe completed work; they are not a new work queue. The original full build prompt is retained for history and is not the authority for changes already recorded in code or `DECISIONS.md`.

Never put real secrets in these files. Razorpay remains in test mode until explicitly changed.
