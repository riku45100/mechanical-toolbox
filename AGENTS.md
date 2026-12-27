<!-- LOVABLE:BEGIN -->

> [!IMPORTANT]
> This project is connected to [Lovable](https://lovable.dev). Avoid rewriting
> published git history — force pushing, or rebasing/amending/squashing commits
> that are already pushed — as it rewrites history on Lovable's side and the
> user will likely lose their project history.
>
> Commits you push to the connected branch sync back to Lovable and show up in
> the editor, so keep the branch in a working state.

## What Lovable manages

Rules outside this block are the project's own. Change the pieces below in
Lovable, not by hand. With the [Lovable MCP](https://mcp.lovable.dev)
connected, `send_message` asks Lovable to do it; otherwise ask the user to
use the editor.

- **Database.** Do not add or edit `supabase/migrations/` or `drizzle/`.
  Ask Lovable to change the schema.
- **Generated files.** Do not edit a file whose header says it is automatically
  generated.
- **AI gateway.** Keep model calls on Lovable's gateway, and keep
  `LOVABLE_API_KEY` out of browser code.
- **Connectors.** Lovable provides native connectors. `list_connectors` shows
  which are enabled; `add_connector` only returns the dashboard link. When a
  connector is enabled, calls go through the connector gateway and need
  `LOVABLE_API_KEY`. When Lovable does not provide one, users can bring their
  own key and store it in Secrets.
- **Secrets.** Lovable manages them. Do not put secret values in the repo.

<!-- LOVABLE:END -->

## Project rules

- Mechanical equipment, water/air flow assumptions and event records are defined in `src/lib/mechanical/`; pure state transitions and flow estimates belong in `logic.ts` with focused tests in `src/test/mechanical-logic.test.ts`.
- Water and air paths are simulated separately. Branch flow is limited by active pump/fan design capacity and branch design-flow assumptions; pressure is derived from the configured header pressure minus each branch's assumed pressure drop.
- Mechanical workspace state, scenarios, topology, balancing targets, maintenance records, alarms, imported drawing references and events are browser-local only; never imply sensor readings, live equipment control or Cloud synchronization.
- The legacy `src/lib/mer/` and electrical Cloud schema are not the mechanical data model. Do not adapt electrical breaker records as mechanical assets or modify generated database files.
- Lovable-managed database schemas and migrations must be changed through Lovable, not by editing `supabase/migrations/` or `drizzle/`.
- All flow/pressure values must remain clearly labelled as simulated estimates, never as verified field readings.
- Animated flow maps are illustrative common-header models. Editable topology connections are reference sketches for loop checks and do not change the common-header flow estimate; imported drawings remain underlays and do not define connectivity.
- Balancing and alarm conditions use explicit user targets and simulated estimates only. Maintenance entries are user-entered records, not verified work orders.
- Imported SVG drawings must be sanitized and image/setup files validated before rendering or persistence.
- Button interaction styling is centralized in `src/styles.css`; retain shared button semantics and disabled-control protections.
