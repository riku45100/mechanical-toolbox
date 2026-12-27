# COHER MECH

COHER MECH is an interactive, assumption-based data-centre cooling
simulator for chilled-water and supply-air distribution.

Mechanical flow and pressure values use metric units throughout: chilled water
is shown in L/s and kPa; supply air is shown in m³/s and Pa.

## What it does

- Shows interactive pipe and duct flow maps: chilled water to CRAH coils and
  supply/return air paths through the same data-hall units, including a chiller,
  pumps, return plant, and minimum-flow bypass.
- Lets you cycle pumps, fans, isolation valves, control valves and dampers
  through active, isolated and lockout states.
- Estimates branch flow from equipment design-flow assumptions and available
  running source capacity. Header pressure and branch pressure-drop assumptions
  produce estimated branch pressures.
- Provides simulated warnings, operating presets, saved and comparable
  scenarios, scenario flow snapshots, a draggable topology sketch with
  connection checks, and local drawing overlays.
- Compares saved scenario estimates by system and branch, simulates individual
  equipment outages, and previews user-defined 24-hour water and air demand
  profiles.
- Includes target-flow balancing comparisons, configurable simulated alarms,
  maintenance records with planned and actual dates, and filterable/printable
  equipment reports.
- Includes a browser-local LOTO / permit form for job context, multiple
  isolation-point references, acknowledgements, shift handovers and closeout
  notes, plus printable user-entered permit sheets. These records do not
  authorize work, verify isolation or replace approved site procedures.
- Includes searchable equipment records, isolation/permit details, a
  browser-local event history, CSV export, setup import/export and print layout.

All readings are estimates, not measured values. This is a local simulator: it
does not connect to building controls, sensors or physical equipment. State,
assumption, scenario, drawing and event data are saved only in this browser.
Topology links are reference sketches and do not alter the common-header flow
estimates. Balancing, alarms and scenario charts use estimates and user-entered
targets, not measured readings. Maintenance records are user-entered and are
not verified work orders. Nothing is synced, and clearing this browser's site
data will remove saved information.
Imported SVG reference drawings are sanitized before use and are limited to
1 MB. Drawings are visual underlays only; the illustrative map topology must be
reviewed and adjusted by the user. The existing electrical Cloud tables have
not been repurposed for mechanical records.

## Development

Requires Bun.

```sh
bun install --frozen-lockfile
bun run dev
```

Run the focused mechanical flow model tests with:

```sh
bun run test -- src/test/mechanical-logic.test.ts
```

## Windows desktop app

The Windows app uses Tauri and bundles the simulator's static files; the
simulator does not need a local web server or an internet connection. Workspace
data remains local to the desktop app. To move a browser setup into it, use
**Export setup** in the browser and **Import setup** in the desktop app.

To build the installer on 64-bit Windows, install Bun, Node.js, Rust with the
MSVC toolchain, and Visual Studio C++ Build Tools with **Desktop development
with C++**. Then run:

```powershell
bun install --frozen-lockfile
bun run desktop build
```

The NSIS installer is written to
`src-tauri/target/release/bundle/nsis/`. It includes the WebView2 offline
installer for machines without the runtime, so the installer is larger. The
installer is unsigned unless code signing is configured separately.

Alternatively, after these changes are committed and the workflow exists on
the default branch, run **Build Windows desktop installer** in GitHub Actions
and download the `coher-mech-windows-installer` artifact. Test the installer,
printing, and setup import/export on the target Windows machine before a
showcase. The legacy password-reset route requires its online Supabase service.

## Azure Static Web Apps

The `main` branch workflow builds the client-side app shell and deploys
`.output/public` to Azure Static Web Apps. Azure's navigation fallback serves
the shell for client-side routes; the simulator itself remains browser-local
and does not require a backend.

The deployment target is [COHER MECH](https://lemon-forest-0d7a88310.5.azurestaticapps.net).
The GitHub repository must have the Azure deployment token secret configured
as `AZURE_STATIC_WEB_APPS_API_TOKEN_LEMON_FOREST_0D7A88310`. To build the static
site locally, run `bun install --frozen-lockfile` and `bun run build:static`.
The legacy password-reset route still requires the Supabase environment
variables used by this project.

## Azure Container Apps

The container serves the static app shell with Nginx; it does not add an
application server or database. Mechanical workspace data remains in each
user's browser storage and is not shared between devices or users. The
`/healthz` endpoint is only a container health check.

Build and run the image locally:

```sh
docker build -t mechanical-signal-studio:local .
docker run --rm -p 8080:8080 mechanical-signal-studio:local
```

Open `http://localhost:8080`. The container listens on port `8080`; use that as
the Azure Container Apps ingress target port.

Install the Azure CLI, sign in, and create a resource group. Replace the
location with an Azure region available to your subscription:

```sh
az login
az extension add --name containerapp --upgrade
az group create --name rg-mechanical-studio --location westeurope
az containerapp up \
  --name mechanical-studio \
  --resource-group rg-mechanical-studio \
  --location westeurope \
  --environment mechanical-studio-env \
  --source . \
  --ingress external \
  --target-port 8080
```

`az containerapp up` builds the image from the included `Dockerfile` and
deploys it. To retrieve the public URL:

```sh
az containerapp show \
  --name mechanical-studio \
  --resource-group rg-mechanical-studio \
  --query properties.configuration.ingress.fqdn \
  --output tsv
```
