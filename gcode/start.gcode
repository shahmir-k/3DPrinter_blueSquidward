; blue Squidward / BIQU B1 - OrcaSlicer start G-code
; Marlin automatic bilinear leveling, BLTouch, independent dual Z

G21                                      ; Millimetres
G90                                      ; Absolute XYZ positioning
M83                                      ; Relative extrusion

M140 S[bed_temperature_initial_layer_single]
M104 S150                                ; Reduce ooze while preparing the bed
G28                                      ; Home all axes
M190 S[bed_temperature_initial_layer_single]
M109 R150                                ; Wait for the probing nozzle temperature

M420 S0                                  ; Do not reuse an old mesh during alignment
G34                                      ; Align the independent Z motors
G28 Z                                    ; Re-home after gantry alignment
G29                                      ; Probe the firmware-configured grid and enable leveling

M104 S[nozzle_temperature_initial_layer]
M109 S[nozzle_temperature_initial_layer]

G92 E0
G1 Z5 F3000
G1 X5 Y10 F6000
G1 Z0.30 F1200
G1 Y200 E15 F1200
G1 X5.5 F6000
G1 Y10 E15 F1200
G92 E0
G1 E-0.5 F1800
G1 Z2 F3000
G1 E0.5 F1800
G92 E0
