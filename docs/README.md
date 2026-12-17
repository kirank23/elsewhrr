# Elsewhrr complete package (updated 17 Dec 2026)

Start with **01 Context document/Elsewhrr_Complete_Context.docx**: it explains the whole project and lists every file.

| Folder | What is inside |
| --- | --- |
| 01 Context document | Word document with the full context, screens, data dictionary and next steps |
| 02 Screens | `images/`: 96 full-length PNG renders; `source/`: the 96 screen source files and canvas.json from the design canvas; a contact sheet of all screens |
| 03 Design system | DESIGN_SYSTEM.md and badge SVGs |
| 04 Build prompts | Flutter mock-app build prompt (main), FLOW_FIXES_UPDATE_PROMPT.md (apply the 17 Dec flow fixes, rename and logo), earlier full build prompt, payments and commission addendum |
| 05 Backend | Backend + Razorpay build prompt, data spec, discovery and ranking addendum, combined schema, migrations 0001-0007, security tests (226 checks), discovery tests (90 checks) and flow tests (88 checks) |
| 06 Docs | APP_FLOW_AUDIT.md (17 Dec flow review: 33 flaws and fixes), product and screens summary, legal brief for counsel (India), 34 offbeat Mumbai activities |
| 07 Whiteboard | Architecture whiteboard data (JSON) |
| 08 Logo | Approved elsewhrr logo (ticket + sticker wordmark), SVG only: horizontal and stacked lockups, wordmark, on-ink, one-colour black and white, ticket icon, 1024 px app icon, favicon. Usage rules in DESIGN_SYSTEM.md section 2a |

Notes
- Source of truth for the database: `05 Backend/BACKEND_DATA_SPEC.md` and the migrations. PAYMENTS_COMMISSION_ADDENDUM.md and the older prompts still mention commission columns on `bookings` and a `payouts` table; both have since moved/been removed.
- Screen source files open in the design canvas; the PNGs are previews with the canvas's sample data.
- Never put real secrets in these files. Razorpay stays in test mode until you decide otherwise.
