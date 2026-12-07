# 3DPrinter_blueSquidward
A complete reengineering of the BigTreeTech BIQU B1


![image](frontpic20210801_232841.jpg)

## OrcaSlicer machine G-code

- [Start G-code](gcode/start.gcode): heat the bed, stabilize the nozzle at 150 C, home, align the independent Z motors with `G34`, re-home Z, probe with `G29`, then heat the nozzle fully and purge.
- [End G-code](gcode/end.gcode): use OrcaSlicer's final retraction, shut down heaters and the part fan, lift within the configured height, and present the bed at an explicit speed. Parking is skipped when less than 1 mm of vertical clearance remains. Z motors are not explicitly disabled.
- [Portable printer preset](orcaslicer/BIQU%20B1%20%280.4%20nozzle%29%20-%20Octoprint.json): inherits OrcaSlicer's stock BIQU B1 0.4 mm profile, overrides both machine scripts, and explicitly uses relative extrusion. OctoPrint connection details and credentials are excluded; configure those locally.
- [Recovered original start G-code](gcode/archive/2026-09-06-start.gcode): preserved byte for byte from the CachyOS KDE clipboard history, copied on September 6, 2026. SHA-256: `872a23a466a43830aa5861f4086a95791fff7afc40a0cb130cd6f36ba7d4b005`.

The recovered file contains only the start sequence. The end sequence is a reviewed replacement for OrcaSlicer's stock BIQU B1 end code. It does not add another retract after OrcaSlicer's automatic 1 mm final retraction. These working scripts were prepared with AI assistance on December 6, 2026.

### Original Micro Swiss direct drive

The user confirmed that this printer has the **original Micro Swiss direct-drive extruder**, rather than the NG. The stock BIQU B1 preset still supplied Bowden-style retraction values of 7 mm at 70 mm/s despite Orca labeling the extruder as direct drive. The portable preset explicitly overrides those inherited values:

| Setting | Working baseline |
| --- | --- |
| Extruder type | Direct Drive |
| Retraction length | 1 mm |
| Retraction speed | 35 mm/s |
| Deretraction speed | 35 mm/s |
| Tool-change retraction length | 1 mm |
| End-script retraction | No additional retract after OrcaSlicer's automatic final retraction |

These are starting settings for calibration, not measured optimal values for every filament. Micro Swiss's [original-kit installation instructions](https://cdn.shopify.com/s/files/1/1210/0176/files/Micro_Swiss_Direct_Drive_Extruder_Installation_Instructions.pdf) recommend no more than 1.5 mm retraction at 35 mm/s. Filament-specific retraction overrides can supersede the machine settings and must be checked when selecting a different filament. The former extra 4 mm end-script retract stacked on top of the slicer's final retraction and has been removed.

The manufacturer gives 130 E-steps/mm as a starting point for the original extruder, not a universal calibrated value. Existing firmware E-steps, probe/home offsets, PID values, temperatures, flow, motion limits and pressure advance are not replaced automatically. The custom toolhead mount can change reachable bed dimensions and probe clearances; those and extrusion calibration still require physical verification. No NG-specific 400 E-steps/mm value belongs in this profile.

### Firmware requirements and mesh size

The start sequence expects Marlin automatic bilinear bed leveling with a BLTouch and working independent-Z alignment. `G29` uses the grid compiled into the firmware. This file does **not** force or verify a 9 by 9 grid. For bilinear leveling, the firmware's `GRID_MAX_POINTS_X` and `GRID_MAX_POINTS_Y` must both be 9 to probe 81 locations. A firmware configured for UBL requires a different sequence.

Successful bilinear `G29` enables compensation, so an additional `M420 S1` is unnecessary. There is no `M500` in the start sequence: probing every print does not require saving the mesh to EEPROM every time. No acceleration, PID, probe offset, or driver settings are overwritten by these scripts.

The preset retains the stock 235 by 235 mm bed and 270 mm height through inheritance; those must agree with the physical printer and its firmware limits. Previously sliced files retain their original scripts and must be sliced again to receive these changes.

### Installation and validation

Import the portable JSON as a printer preset, or paste the two working files into **Printer settings > Machine G-code > Machine start G-code / Machine end G-code**. Keep **Use relative E distances** enabled. Configure OctoPrint's address and API key locally, then save the preset.

The existing settings on both computers were backed up before installation. Both scripts and the direct-drive settings are installed in the selected `BIQU B1 (0.4 nozzle) - Octoprint` preset on the MacBook and CachyOS desktop. Local slices passed with OrcaSlicer 2.5.3 on macOS and 2.4.2 on CachyOS: temperature placeholders expanded correctly, `G34` and `G29` appeared once each, relative extrusion was enabled, and a 4 mm tall model produced a 14 mm end lift followed by parking at X0/Y235. The direct-drive follow-up verified approximately 1 mm maximum cumulative retraction in both generated files, including the final automatic retract, with the four retraction settings serialized as 1 mm / 35 mm/s / 35 mm/s / 1 mm. The Mac's live retraction fields were also checked after restart.

The first physical `G34` / `G29` cycle and the firmware's 9 by 9 grid remain to be verified. No calibration or motion commands were executed on the active print.

References: [Marlin G34](https://marlinfw.org/docs/gcode/G034-zsaa.html), [bilinear G29](https://marlinfw.org/docs/gcode/G029-abl-bilinear.html), [M420](https://marlinfw.org/docs/gcode/M420.html), and [M83](https://marlinfw.org/docs/gcode/M083.html).
