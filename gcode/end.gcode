; blue Squidward / BIQU B1 - OrcaSlicer end G-code

G90                                      ; Absolute XYZ positioning
M83                                      ; Relative extrusion
; OrcaSlicer already performs the configured final retraction before this block.
M104 S0                                  ; Hotend off
M140 S0                                  ; Bed off
M107                                     ; Part cooling fan off

{if max_layer_z < printable_height}
G1 Z{min(max_layer_z+10, printable_height)} F600
{endif}
{if max_layer_z <= printable_height-1}
G1 X0 Y{print_bed_max[1]} F3000            ; Present the bed after lifting clear
{endif}

M400                                     ; Finish the parking moves
M84 X Y E                                ; Do not explicitly disable the Z motors
