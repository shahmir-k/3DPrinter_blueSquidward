; ============================================================
; Custom BIQU B1 - OrcaSlicer Start G-code
; Marlin + BLTouch + Independent Dual Z / G34
; ============================================================

; --- Basic modes ---
G90                                      ; Absolute XYZ positioning
M83                                      ; Relative extrusion

; --- Begin heating ---
M140 S[bed_temperature_initial_layer_single] ; Start heating bed
M104 S150                                ; Warm nozzle to 150C to reduce probing ooze

; --- Home printer ---
G28                                      ; Home X, Y and Z

; --- Wait for bed to stabilize ---
M190 S[bed_temperature_initial_layer_single] ; Wait for final bed temperature

; --- Square the X gantry ---
G34                                      ; Auto-align independent Z motors with BLTouch

; --- Re-home Z after gantry adjustment ---
G28 Z                                    ; Re-establish Z=0 after G34

; --- Probe bed ---
G29                                      ; Generate fresh bed mesh

; --- Heat nozzle to printing temperature ---
M104 S[nozzle_temperature_initial_layer] ; Set final nozzle temperature
M109 S[nozzle_temperature_initial_layer] ; Wait for final nozzle temperature

; --- Prepare for purge line ---
G92 E0                                   ; Reset extruder
G1 Z5 F3000                              ; Lift nozzle
G1 X5 Y10 F6000                          ; Move to front-left
G1 Z0.30 F1200                           ; Lower to purge height

; --- Purge line #1 ---
G1 Y200 E15 F1200                        ; Purge toward rear

; --- Move over slightly ---
G1 X5.5 F6000

; --- Purge line #2 ---
G1 Y10 E15 F1200                         ; Purge back toward front

; --- Finish purge ---
G92 E0                                   ; Reset extrusion position
G1 E-0.5 F1800                           ; Small retract
G1 Z2 F3000                              ; Lift nozzle
G1 E0.5 F1800                            ; Undo retract

; ============================================================
; Begin print
; ============================================================