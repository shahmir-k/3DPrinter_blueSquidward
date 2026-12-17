# 3DPrinter_blueSquidward
A complete reengineering of the BigTreeTech BIQU B1


![image](frontpic20210801_232841.jpg)

## OrcaSlicer presets and machine G-code

- [Start G-code](gcode/start.gcode): heat the bed, stabilize the nozzle at 150 C, home, align the independent Z motors with `G34`, re-home Z, probe with `G29`, then heat the nozzle fully and purge.
- [End G-code](gcode/end.gcode): use OrcaSlicer's final retraction, shut down heaters and the part fan, lift within the configured height, and present the bed at an explicit speed. Parking is skipped when less than 1 mm of vertical clearance remains. Z motors are not explicitly disabled.
- [Portable printer preset](orcaslicer/BIQU%20B1%20%280.4%20nozzle%29%20-%20Octoprint.json): inherits OrcaSlicer's stock BIQU B1 0.4 mm profile, overrides both machine scripts, and explicitly uses relative extrusion. OctoPrint connection details and credentials are excluded; configure those locally.
- [Cura-style 80 mm/s process preset](orcaslicer/process/0.20mm%20Cura-style%2080%20%40BIQU%20B1%20%280.4%20nozzle%29%20-%20No%20brim.json): the selected default process for this custom printer on both computers.
- [80 accuracy process preset](orcaslicer/process/80%20accuracy.json): a separate copy of the 80 mm/s preset with Outer/Inner wall order for fitting OpenGrid parts and Avoid crossing walls enabled for travel routing.
- [Recovered original start G-code](gcode/archive/2026-09-06-start.gcode): preserved byte for byte from the CachyOS KDE clipboard history, copied on September 6, 2026. SHA-256: `872a23a466a43830aa5861f4086a95791fff7afc40a0cb130cd6f36ba7d4b005`.

The recovered file contains only the start sequence. The end sequence is a reviewed replacement for OrcaSlicer's stock BIQU B1 end code. It does not add another retract after OrcaSlicer's configured final retraction. These working scripts were prepared with AI assistance on December 6, 2026.

### Original Micro Swiss direct drive

The user confirmed that this printer has the **original Micro Swiss direct-drive extruder**, rather than the NG. The stock BIQU B1 preset still supplied Bowden-style retraction values of 7 mm at 70 mm/s despite Orca labeling the extruder as direct drive. The portable preset explicitly overrides those inherited values:

| Setting | Current setting |
| --- | --- |
| Extruder type | Direct Drive |
| Retraction length | 6 mm |
| Retraction speed | 35 mm/s |
| Deretraction speed | 35 mm/s |
| Tool-change retraction length | 6 mm |
| End-script retraction | No additional retract after OrcaSlicer's automatic final retraction |

On December 16, 2026, PETG towers were printed at 255 C and 35 mm/s, first testing 1.0–1.5 mm and then 1.5–5.0 mm in 0.1 mm steps. The user reported that only the top 5.0 mm band had no blobs and only thin stringing. The 5 mm band was the best physically tested value; thin stringing remained. **The user then requested 6 mm, which is now saved on both computers and has not yet been physically tested.** The user also recalled using 3 mm in Cura. The [calibration record](orcaslicer/calibration/retraction-2026-12-16.json) records the test and result. The [6 mm follow-up](orcaslicer/calibration/retraction-6mm-2026-12-16.json) records the requested change and slice checks.

The tower result applies to this modified printer and PETG. Micro Swiss's [original-kit installation instructions](https://cdn.shopify.com/s/files/1/1210/0176/files/Micro_Swiss_Direct_Drive_Extruder_Installation_Instructions.pdf) recommend no more than 1.5 mm at 35 mm/s; the 5 mm result came from the user's wider physical test, while the current 6 mm setting is a subsequent user-requested trial. Filament-specific overrides can supersede machine settings; current custom filament/process presets were checked for conflicting retraction overrides. The former extra 4 mm end-script retract remains removed.

The manufacturer gives 130 E-steps/mm as a starting point for the original extruder, not a universal calibrated value. Existing firmware E-steps, probe/home offsets, PID values, temperatures, flow, motion limits and pressure advance are not replaced automatically. The custom toolhead mount can change reachable bed dimensions and probe clearances; those and extrusion calibration still require physical verification. No NG-specific 400 E-steps/mm value belongs in this profile.

### Cura-style 80 mm/s speed preset

`0.20mm Cura-style 80 @BIQU B1 (0.4 nozzle) - No brim` is installed and selected on the MacBook and CachyOS desktop. The custom printer's `default_print_profile` also points to it. The earlier slow No-brim preset remains available on the Mac as a rollback option.

| Feature | Target speed |
| --- | --- |
| Inner walls, sparse infill and internal solid infill | 80 mm/s |
| Outer walls and top surfaces | 40 mm/s |
| Gap infill | 40 mm/s |
| Support / support interface | 80 / 40 mm/s |
| First-layer walls / first-layer infill | 20 / 40 mm/s |
| Travel | 150 mm/s, inherited |
| External bridges | 25 mm/s, inherited |

This implements the requested 80 mm/s pattern with slower visible surfaces; the original saved Cura profile was unavailable. Orca's feature speeds remain independent when editing the preset. The 0.20 mm layers, no-brim choice, 6 mm / 35 mm/s Micro Swiss retraction, 10 mm3/s filament flow cap, cooling slowdowns and existing acceleration limits are preserved. Short moves, bridges, overhangs and cooling-limited layers can run below their nominal speed targets.

The portable process JSON uses single-extruder scalar speed values for OrcaSlicer 2.4.2 compatibility; the Mac's native saved copy uses the equivalent one-element arrays supported by 2.5.3. The settings were checked in generated G-code from both versions, and the Mac's live speed fields were rechecked after restart. Physical print-quality tuning of the faster preset remains pending. Existing G-code retains its previous speeds and needs to be sliced again.

References: [Cura's linked speed definitions](https://github.com/Ultimaker/Cura/blob/main/resources/definitions/fdmprinter.def.json) and [OrcaSlicer speed settings](https://github.com/OrcaSlicer/OrcaSlicer/wiki/speed_settings_other_layers_speed).

### 80 accuracy preset

`80 accuracy` is installed on the MacBook and CachyOS desktop. It copies the Cura-style 80 mm/s process, sets **Walls printing order** to **Outer/Inner** (`wall_sequence: outer wall/inner wall`), and enables **Avoid crossing walls** (`reduce_crossing_wall: 1`). It retains 80 mm/s inner walls and infill, 40 mm/s outer walls, 0.20 mm layers, no brim, and the other original process settings. The original 80 mm/s preset remains available.

The user reported on December 8, 2026 that OpenGrid pieces fit together with this preset's Outer/Inner order. On December 9, Avoid crossing walls was enabled and saved in the Mac's active preset and the CachyOS preset. Both saved copies were checked to preserve the other process settings. Orca will detour to avoid crossing walls where possible; the inherited maximum detour length remains 0, which leaves the detour limit disabled. Longer routes can increase print time, and travel between separate parts still requires crossing open space. Stringing improvement from this change has not yet been physically verified.

Select `80 accuracy` and slice again to use these settings; existing G-code and a running print retain their original travel paths. References: OrcaSlicer's [wall order](https://github.com/OrcaSlicer/OrcaSlicer/wiki/quality_settings_wall_and_surfaces#outerinner) and [Avoid crossing walls](https://github.com/OrcaSlicer/OrcaSlicer/wiki/quality_settings_wall_and_surfaces#avoid-crossing-walls) documentation.

### Firmware requirements and mesh size

The start sequence expects Marlin automatic bilinear bed leveling with a BLTouch and working independent-Z alignment. `G29` uses the grid compiled into the firmware. This file does **not** force or verify a 9 by 9 grid. For bilinear leveling, the firmware's `GRID_MAX_POINTS_X` and `GRID_MAX_POINTS_Y` must both be 9 to probe 81 locations. A firmware configured for UBL requires a different sequence.

Successful bilinear `G29` enables compensation, so an additional `M420 S1` is unnecessary. There is no `M500` in the start sequence: probing every print does not require saving the mesh to EEPROM every time. No acceleration, PID, probe offset, or driver settings are overwritten by these scripts.

The preset retains the stock 235 by 235 mm bed and 270 mm height through inheritance; those must agree with the physical printer and its firmware limits. Previously sliced files retain their original scripts and must be sliced again to receive these changes.

### Installation and validation

Import the portable JSON as a printer preset, or paste the two working files into **Printer settings > Machine G-code > Machine start G-code / Machine end G-code**. Keep **Use relative E distances** enabled. Configure OctoPrint's address and API key locally, then save the preset.

The existing settings on both computers were backed up before installation. Both scripts and the direct-drive settings are installed in the selected `BIQU B1 (0.4 nozzle) - Octoprint` preset on the MacBook and CachyOS desktop. Local slices passed with OrcaSlicer 2.5.3 on macOS and 2.4.2 on CachyOS: temperature placeholders expanded correctly, `G34` and `G29` appeared once each, relative extrusion was enabled, and a 4 mm tall model produced a 14 mm end lift followed by parking at X0/Y235. The initial direct-drive follow-up verified the former 1 mm baseline. After the December 16 tower test and subsequent user request, the saved machine preset and portable copy use 6 mm / 35 mm/s / 35 mm/s / 6 mm. The Mac's live retraction fields were checked, and fresh slices from both Orca versions were checked for 6 mm cumulative retraction, including the final automatic retract. Older 3MF projects can retain embedded settings: select the updated printer preset and re-slice existing projects to use the new value.

The first physical `G34` / `G29` cycle and the firmware's 9 by 9 grid remain to be verified. No calibration or motion commands were executed on the active print.

References: [Marlin G34](https://marlinfw.org/docs/gcode/G034-zsaa.html), [bilinear G29](https://marlinfw.org/docs/gcode/G029-abl-bilinear.html), [M420](https://marlinfw.org/docs/gcode/M420.html), and [M83](https://marlinfw.org/docs/gcode/M083.html).

## OrcaSlicer user configuration backups

The [configuration snapshots](orcaslicer/backups/) contain every current user preset JSON and metadata file found on both computers, plus each computer's sanitized `OrcaSlicer.conf` application preferences. The [manifest](orcaslicer/backups/manifest.json) records versions, inventories, checksums and the fields removed from the public copies.

| Computer | OrcaSlicer | Included user presets |
| --- | --- | --- |
| [MacBook](orcaslicer/backups/macos/) | 2.5.3 | Micro Swiss printer preset, Cura-style 80 process, 80 accuracy process, original No-brim process, and Generic PETG copy, with their metadata |
| [CachyOS desktop](orcaslicer/backups/cachyos/) | 2.4.2 | Micro Swiss printer preset, Cura-style 80 process, and 80 accuracy process |

The Mac now includes `Generic PETG @System - Copy`, which inherits the stock Generic PETG profile and has no conflicting retraction override. CachyOS has no custom filament presets. Installed stock filament choices include Generic PETG, Generic PLA and Generic ABS. Stock vendor packages and printer resources are supplied by OrcaSlicer and are not user configuration. Logs, caches, runtime locks and dismissed-hint state are not included.

These public copies omit OctoPrint API keys and host addresses, device identifiers, recent-file history, local directory paths and local certificate-store state. Private local backups retain the original configuration. No account credentials or private connection settings should be committed here.

### Restore

Close OrcaSlicer and back up the destination configuration first. Use the matching computer's snapshot with its recorded OrcaSlicer version, copying `OrcaSlicer.conf` and the included `user` directory into the configuration directory:

- macOS: `~/Library/Application Support/OrcaSlicer`
- CachyOS Flatpak: `~/.var/app/com.orcaslicer.OrcaSlicer/config/OrcaSlicer`

Ensure the stock BIQU B1 and Generic filament presets are installed, then reopen OrcaSlicer and enter the OctoPrint address and API key locally. The configuration retains the selected `BIQU B1 (0.4 nozzle) - Octoprint` printer and Cura-style 80 process. For importing just the profiles, use OrcaSlicer's **File > Import > Import Configs**, importing the [Cura-style process JSON](orcaslicer/process/0.20mm%20Cura-style%2080%20%40BIQU%20B1%20%280.4%20nozzle%29%20-%20No%20brim.json) before the [portable printer JSON](orcaslicer/BIQU%20B1%20%280.4%20nozzle%29%20-%20Octoprint.json), then select the Cura-style process.

When changing a preset, refresh the relevant sanitized snapshots and their manifest as well as the portable preset. The copies under `backups` are snapshots, not a live sync between the computers.
