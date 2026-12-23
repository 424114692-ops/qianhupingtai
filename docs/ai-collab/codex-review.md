# Codex project review

## Scope and architecture

The repository presents a Vite and React application named `qianhu-shouwang` with a Node 22+ engine requirement. `index.html` loads `src/GuardianApp.jsx`. `vite.config.js` adds React support, Cesium worker configuration, API proxies, a manual Cesium chunk, and a build plugin that copies `subsystems/uav-gcs/index.html`. The package also declares a Node service at `server/index.mjs`, launcher helpers under `scripts/`, and a Node test suite under `tests/`.

The checked-out tree currently contains 38 tracked files, all at the repository root. It contains documentation, launcher scripts, package metadata, and several standalone HTML demonstrations. The referenced `src`, `server`, `scripts`, `subsystems`, and `tests` directories are absent from this worktree.

## Concrete risks

- **Build and start are blocked.** `npm run build` invokes `scripts/copy-cesium.mjs`, which is missing. Even if that step were bypassed, the Vite configuration references the missing `src/GuardianApp.jsx` and `subsystems/uav-gcs/index.html`. `npm start` would also fail because `server/index.mjs` is absent.
- **The test command can report a false green result.** `npm test` exits with code 0 after Node discovers zero tests because the configured `tests/*.test.mjs` files are absent. CI could therefore pass without exercising application behavior.
- **Launch and deployment paths are disconnected from the checked-in tree.** `start.ps1`, `launch-gpu.mjs`, and `stop.ps1` depend on missing subsystem-management and server modules. A fresh checkout cannot follow the README deployment flow without recovering untracked or omitted files.
- **Architecture drift is likely.** The root-level standalone HTML demos and the package metadata describe different application shapes. Without a reproducible source tree, changes to the demos cannot be validated against the declared React/Vite platform.

## Recommended next steps

1. Restore or commit the missing `src`, `server`, `scripts`, `subsystems`, and `tests` trees, then make `npm run build`, `npm start`, and the documented launcher flow work from a clean clone.
2. Make the test command fail when its configured test files are absent, and add a CI smoke check that asserts the expected source and runtime entry points exist before running tests.
3. Choose and document the canonical product entry point. Either migrate the standalone HTML demos into the Vite application or remove stale scripts and package references, then add a clean-checkout build and startup verification to CI.

## Checks run

- `node --version` returned `v24.24.0`.
- `npm --version` returned `11.12.1`.
- `npm test` exited 0 but reported 0 tests, 0 suites, and 0 passes.
- `npm run build` exited 1 with `MODULE_NOT_FOUND` for `scripts/copy-cesium.mjs`.
