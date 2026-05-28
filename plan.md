# NEW_PLANNER Completion Plan

## Goal
Make the experimental `NEW_PLANNER` path functional by wiring the existing planner data model into the new in-game menu page, adding UI controls, and persisting planner state.

## Current state
- `CropRotationPlanner.lua` contains planner data storage, serialization, and CRUD methods.
- `gui/InGameMenuExtension.lua` loads `gui/InGameMenuCRFrame.lua` and injects `pageCR` into the in-game menu.
- `gui/InGameMenuCRFrame.lua` has a map/frame controller and overlay scaffolding, but no planner editing UI or actual planner wiring.
- `gui/InGameMenuCRFrame.xml` is currently focused on map rendering and lacks planner form controls.
- The old planner UI in `gui/InGameMenuCropRotationPlanner.lua` is the only fully functional planner interface.

## Required deliverables
1. Planner data binding in the experimental page.
2. Planner UI controls for farmland selection, plan editing, save/delete, and score display.
3. Persistence of planner state across save/load cycles.
4. Stable menu lifecycle integration.
5. Either support or remove dependencies on missing overlay systems like `soilMap`, `farmlandStatistics`, `yieldMap`, and `environmentalScore`.

## Implementation phases

### Phase 1: Data integration
- Ensure `CropRotation.lua` initializes `self.planner = CropRotationPlanner:new(self)` when `CropRotation.EXPERIMENTAL.NEW_PLANNER` is enabled.
- Add a `setPlanner(planner)` or equivalent hook in `InGameMenuCRFrame`.
- In `gui/InGameMenuExtension.lua`, pass `g_cropRotation.planner` into the frame controller.
- In `InGameMenuCRFrame.lua`, store `self.planner` and load any available plans on frame open.

### Phase 2: Basic planner UI
- Extend `gui/InGameMenuCRFrame.xml` with planner controls:
  - farmland plan selector
  - plan name display
  - crop slot editor (e.g. up to 3-4 rotation entries)
  - buttons for save, delete, reset
  - rotation factor / crop yield score text
- Keep layout minimal and stable; avoid advanced features until data flow works.

### Phase 3: Planner operations
- Implement UI handlers in `InGameMenuCRFrame.lua`:
  - `onSelectFarmland(farmlandId)`
  - `onChangeCropSlot(slotIndex, cropIndex)`
  - `onClickSavePlan()`
  - `onClickDeletePlan()`
- Use the planner API:
  - `planner:fetch()` to retrieve stored plans
  - `planner:create(planName, farmlandId, crops)` to save new plans
  - `planner:update(farmlandId, crops)` to modify existing plans
  - `planner:delete(farmlandId)` to remove a plan

### Phase 4: Persistence
- Implement planner save/load hooks in `CropRotation.lua`:
  - call `planner:loadFromItemsXML(xmlFile, key)` during load
  - call `planner:saveToXMLFile(xmlFile, key, usedModNames)` during save
- Ensure compatibility with savegame XML and the `NEW_PLANNER` experimental switch.

### Phase 5: Overlay and farmland UI polish
- Decide whether to support or remove the current `soilMap` / `farmlandStatistics` / `yieldMap` / `environmentalScore` references.
- If supporting:
  - instantiate the missing map/statistic objects in `CropRotation:init()` or map-load flow
  - wire them into `InGameMenuCRFrame:setupMapOverview()`
  - connect map clicks to farmland selection and planner updates
- If not supporting:
  - remove or disable the unsupported UI sections in `InGameMenuCRFrame.xml` and related code paths.

## Minimum viable NEW_PLANNER functionality
- select farmland from the page
- view/edit a crop rotation plan sequence for that farmland
- save plan state
- delete/reset plans
- see the computed rotation factor / yield effect
- persist across save/load

## Notes and risks
- Preserve the existing old planner UI while `NEW_PLANNER` remains experimental.
- `CropRotationPlanner:create()` and `delete()` should be audited for safe table iteration and no index holes.
- Avoid depending on external Precision Farming modules unless explicitly supported.
- Keep the initial release focused on data and planner workflow before adding more overlay complexity.
