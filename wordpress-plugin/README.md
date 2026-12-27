# COHER MECH WordPress plugin

Thin wrapper that serves the static build of the simulator in an iframe via `[coher_mech height="900px"]`.

## Build

1. `bun install --frozen-lockfile && bun run build:static`
2. Copy the contents of `.output/public/` into `wordpress-plugin/coher-mech/app/`.
3. Zip the `coher-mech` folder and upload it under Plugins > Add New.
4. Add `[coher_mech]` to a page.

## Notes

- The app is a SPA with client-side routes. Use hash history or a relative base so it works under `/wp-content/plugins/coher-mech/app/index.html`.
- Data is browser-local only. The legacy Supabase password-reset route is not supported in the plugin.
