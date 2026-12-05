; ==============================================================================
; YAMAHA DX9/7 FIRMWARE
; Copyright (C) 2022 AJXS (https://ajxs.me/)
;
; SPDX-License-Identifier: GPL-3.0-or-later
; ==============================================================================
; midi/sysex/voice_param.asm
; ==============================================================================
; DESCRIPTION:
; Contains functionality for handling incoming SysEx voice parameter messages.
; ==============================================================================

    .PROCESSOR HD6303

; =============================================================================
; MIDI_SYSEX_RX_PARAM_VOICE_PROCESS
; =============================================================================
; @CHANGED_FOR_6_OP
; DESCRIPTION:
; Processes incoming SysEx voice parameter data.
; This subroutine is responsible for storing the incoming data.
; This has been significantly reworked from the original DX9 ROM code, as no
; translation of parameter offsets is necessary.
;
; =============================================================================
midi_sysex_rx_param_voice_process:              SUBROUTINE
; Exit without any action if 'Patch Compare Mode' is active.
    TST     patch_compare_mode_active
    BNE     .exit

; The full parameter offset is contained in both the param number byte,
; and the two least-significant bits of the parameter group byte.
; These need to be combined.
    LDAA    <midi_sysex_format_param_grp
    LDAB    <midi_sysex_byte_count_msb_param_number

; If this value is zero, no combination of these values is necessary.
    CMPA    #0
    BEQ     .set_parameter

; If this value is not zero, or one, it indicates an invalid value over 255.
    CMPA    #1
    BNE     .exit

; Set the MSB to create the final offset.
    ORAB    #(1 << 7)

; The last voice parameter is 155. Ignore any higher parameter number, since it
; would write past this into the function parameters.
    CMPB    #(patch_edit_operator_status - patch_buffer_edit + 1)
    BCC     .exit

.set_parameter:
    LDAA    <midi_sysex_byte_count_lsb_param_data

    LDX     #patch_buffer_edit
    ABX

; Test whether the incoming data is identical to the existing voice data.
; If not, write the data to the pointer in IX. Otherwise exit.
    CMPA    0,x
    BEQ     .exit

    STAA    0,x

; Trigger a patch reload with the newly stored voice data.
    LDAA    #EVENT_RELOAD_PATCH
    STAA    main_patch_event_flag

; Set the patch edit buffer as having been modified.
    STAA    patch_current_modified_flag

.exit:
    JMP     ui_print_update_led_and_menu
