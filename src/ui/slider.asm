; ==============================================================================
; YAMAHA DX9/7 FIRMWARE
; Copyright (C) 2022 AJXS (https://ajxs.me/)
;
; SPDX-License-Identifier: GPL-3.0-or-later
; ==============================================================================
; ui/input/slider.asm
; ==============================================================================
; DESCRIPTION:
; Contains the functionality related to user input when the triggering input
; source is the front-panel slider.
; ==============================================================================

    .PROCESSOR HD6303

; ==============================================================================
; UI_SLIDER
; ==============================================================================
; DESCRIPTION:
; This subroutine handles editing parameters via the front-panel slider.
; It is called by the main slider input handler subroutine. It works by
; loading the maximum value of the currently edited parameter, scaling it
; according to the analog slider input, and then storing it.
; In the original DX9 firmware, this subroutine also tested whether the slider
; had moved. This test is now in the 'input_slider' subroutine.
;
; ARGUMENTS:
; Registers:
; * ACCB: The new slider input value.
;
; REGISTERS MODIFIED:
; * ACCA, ACCB, IX
;
; ==============================================================================
ui_slider:                                      SUBROUTINE
    LDX     ui_active_param_address
    TST     patch_compare_mode_active
    BEQ     .test_if_master_tune

; This tests if the currently selected edit parameter is an 'Edit Mode'
; parameter, as opposed to a 'Function Mode' one. Since the function mode
; parameter addresses are higher than the null value address.
; The purpose of this check is so that function parameters can be edited while
; the synth is in 'Compare Mode', but not edit parameters.
    CPX     #null_edit_parameter
    BCS     .exit

.test_if_master_tune:
    CPX     #master_tune
    BEQ     .parameter_is_master_tune

; Load the maximum value of the parameter currently being edited.
    LDAA    ui_active_param_max_value
    INCA

; Decrement in the case of overflow.
    BNE     .scale_parameter
    DECA

.scale_parameter:
; Scale the param by incrementing the maximum value, and then multiplying it
; by the analog value obtained from the slider input.
; The result will be stored in ACCD. The MSB will hold a scaled version of
; the maximum, which will become the new parameter value.
    MUL

; This branch, and the exit label were not in the original DX9 firmware.
; This was added to provide cleaner subroutine local labels.
    JMP     ui_update_numeric_parameter

.parameter_is_master_tune:
; The master tune setting is set from the unscaled slider value, shifted left.
; This gives a range of 0 - 0x1FE, with the in-tune centre value of 0x100.
    CLRA
    LSLD
    STD     master_tune

.exit:
    RTS

