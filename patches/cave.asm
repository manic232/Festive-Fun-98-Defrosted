; =============================================================================
; Festive Fun 98 - new code section (.ff98), mapped at VA 0x57F000.
;
; Adds two options, stored as REG_DWORD values in
;   HKCU\Software\Zoo Software Solutions\Festive Fun 98\1.0
;     "Skip Startup Splash"   1 = start on a random scene instead of the
;                                 Zoo Software logo scene (scene 2)
;     "Skip Settings Splash"  1 = open Settings straight on the options page
;                                 instead of the dedication page
; and a " Splash Screens : " group with two checkboxes in the Settings dialog
; (the controls themselves are added to the TFRMCONFIGURE form resource by
; tools/build.pl; they are the last three components the form owns).
;
; The hooks in patches/02_hooks.asm jump to the fixed entry points below.
; Registry access uses the Win32 functions the program already imports, so no
; Delphi exceptions can escape from this code.
; =============================================================================
bits 32
org 0x57F000

; ---- fixed entry points (referenced by patches/02_hooks.asm) ----------------
entry_lvl:        jmp near hook_lvl           ; 0x57F000
entry_cfgcreate:  jmp near hook_cfgcreate     ; 0x57F005
entry_reveal:     jmp near hook_reveal        ; 0x57F00A
entry_save:       jmp near hook_save          ; 0x57F00F
entry_ddcreate:   jmp near hook_ddcreate      ; 0x57F014
entry_saver:      jmp near hook_saver         ; 0x57F019
entry_formcreate: jmp near hook_formcreate    ; 0x57F01E
entry_mousemove:  jmp near hook_mousemove     ; 0x57F023
entry_formshow:   jmp near hook_formshow      ; 0x57F028
                  jmp near 0x458B17           ; 0x57F02D (no longer used)
                  jmp near 0x458B46           ; 0x57F032 (no longer used)
entry_randscene:  jmp near hook_randscene     ; 0x57F037
entry_nextscene:  jmp near hook_nextscene     ; 0x57F03C
entry_timer:      jmp near hook_timer         ; 0x57F041
entry_logo:       jmp near hook_logo          ; 0x57F046
entry_switch:     jmp near hook_switch        ; 0x57F04B
entry_tiles0:     jmp near hook_tiles0        ; 0x57F050
entry_tiles1:     jmp near hook_tiles1        ; 0x57F055
entry_tiles3:     jmp near hook_tiles3        ; 0x57F05A
entry_tiles4:     jmp near hook_tiles4        ; 0x57F05F
entry_tiles5:     jmp near hook_tiles5        ; 0x57F064
entry_savechange: jmp near hook_savechange    ; 0x57F069
entry_snowcount:  jmp near hook_snowcount     ; 0x57F06E
entry_savesnow:   jmp near hook_savesnow      ; 0x57F073
entry_pvmutex:    jmp near hook_pvmutex       ; 0x57F078
entry_idle:       jmp near hook_idle          ; 0x57F07D
entry_collide:    jmp near fast_collide       ; 0x57F082
entry_mixpick:    jmp near hook_mixpick       ; 0x57F087
entry_vbwait:     jmp near hook_vbwait        ; 0x57F08C
entry_pvidle:     jmp near hook_pvidle        ; 0x57F091
entry_swidth:     jmp near scaled_width       ; 0x57F096
entry_count4:     jmp near count_holly        ; 0x57F09B
entry_wander:     jmp near hook_wander        ; 0x57F0A0
entry_sheight:    jmp near scaled_height      ; 0x57F0A5
entry_wstart:     jmp near wander_start       ; 0x57F0AA
entry_place:      jmp near hook_place         ; 0x57F0AF
entry_teddyy:     jmp near hook_teddy_y       ; 0x57F0B4
entry_teddyx:     jmp near hook_teddy_x       ; 0x57F0B9

; ---- addresses in the original program --------------------------------------
IAT_RegQueryValueExA  equ 0x46E1E8
IAT_RegOpenKeyExA     equ 0x46E1EC
IAT_RegCloseKey       equ 0x46E1F0
IAT_RegSetValueExA    equ 0x46E230
IAT_RegCreateKeyExA   equ 0x46E244
IAT_LoadLibraryA      equ 0x46E294
IAT_GetProcAddress    equ 0x46E2D4
IAT_GetModuleHandleA  equ 0x46E2D8
IAT_SystemParametersInfoA equ 0x46E47C
IAT_DirectDrawCreate  equ 0x46E72C     ; Windows' own DDRAW.DLL

TControl_SetVisible   equ 0x42D644     ; eax=Self, dl=Value
TControl_SetTop       equ 0x42CF34     ; eax=Self, edx=Value
TControl_GetClientH   equ 0x42D1A8     ; eax=Self -> eax
TForm_SetClientHeight equ 0x443AE8     ; eax=Self, edx=Value
TRegistry_CloseKey    equ 0x455F1C     ; eax=Self
TfrmConfigure_btnOKClick equ 0x46A0A4  ; eax=Self, edx=Sender

VMT_GetChecked        equ 0xB8         ; TCustomCheckBox virtual GetChecked
VMT_SetChecked        equ 0xBC         ; TCustomCheckBox virtual SetChecked

; TfrmConfigure fields
F_btnInfo             equ 0x2E4
F_btnOK               equ 0x2E8
F_btnCancel           equ 0x2EC
; TComponent / TControl / TList fields
F_Components          equ 0x10         ; TComponent.FComponents (TList)
F_ListItems           equ 0x04         ; TList.FList
F_ListCount           equ 0x08         ; TList.FCount
F_Top                 equ 0x34         ; TControl.FTop

TComboBox_GetItemIndex equ 0x426268   ; eax=Self -> eax
TComboBox_SetItemIndex equ 0x426284   ; eax=Self, edx=Value

; components appended to the form resource, counted from the end
IDX_gbSplash          equ 25
IDX_chkSkipStartup    equ 24
IDX_chkSkipSettings   equ 23
IDX_gbDisplays        equ 22
IDX_cbxDisplays       equ 21
IDX_gbScene           equ 20
IDX_chkAngels         equ 19       ; then Penguins 18, Stars 17, Teddy bears 16, Holly 15
IDX_chkTogether       equ 14
IDX_lblAmtFewer       equ 13
IDX_lblAmtMore        equ 12
IDX_tbAmount          equ 11
IDX_chkWander         equ 10
IDX_chkSpread         equ 9
IDX_chkHollyTurn      equ 8
IDX_gbBackground      equ 7
IDX_cbxBackground     equ 6
IDX_gbVolume          equ 5
IDX_lblVolOff         equ 4
IDX_lblVolMax         equ 3
IDX_tbVolume          equ 2
IDX_btnDefaults       equ 1

GROW                  equ 279          ; extra client height for the new groups

HKEY_CURRENT_USER     equ 0x80000001
KEY_READ              equ 0x20019
KEY_WRITE             equ 0x20006
REG_DWORD             equ 4
SPI_GETSCREENSAVEACTIVE equ 16
SPI_SETSCREENSAVEACTIVE equ 17
ES_CONTINUOUS         equ 0x80000000

; =============================================================================
; TLvl1 constructor (0x4566B9): choose the first scene.
; Original: if not Game.Preview then Scene := 2 (logo) else Scene := random <> 2
; New:      the random branch is also taken when "Skip Startup Splash" is set
;           (see hook_randscene for a chosen scene).
; =============================================================================
hook_lvl:
        mov     edx, str_skip_startup
        call    read_flag
        test    eax, eax
        jnz     0x4566C5                ; random scene other than the logo
        mov     eax, [ebp-4]            ; Self
        mov     dword [eax+0x10], 2     ; start with the logo scene
        mov     byte [splash_active], 1
        jmp     0x4566E1

; =============================================================================
; TfrmConfigure.FormCreate, end of the settings load (0x469D0D, inside a
; try/finally whose frame is on top of the stack).
; =============================================================================
hook_cfgcreate:
        push    ebx
        mov     ebx, [ebp-4]            ; Self

        mov     edx, str_skip_startup
        call    read_flag
        push    eax
        mov     eax, ebx
        mov     edx, IDX_chkSkipStartup
        call    component_from_end
        pop     edx
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]

        mov     edx, str_skip_settings
        call    read_flag
        push    eax
        mov     eax, ebx
        mov     edx, IDX_chkSkipSettings
        call    component_from_end
        mov     edx, [esp]
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]

        call    read_multi              ; Multiple Displays choice
        push    eax
        mov     eax, ebx
        mov     edx, IDX_cbxDisplays
        call    component_from_end
        pop     edx
        call    TComboBox_SetItemIndex

        call    read_chars              ; Characters: the five checkboxes
        push    edx                     ; and "Keep them together"
        push    esi
        push    edi
        mov     esi, eax
        xor     edi, edi
.char:  mov     eax, ebx
        mov     edx, IDX_chkAngels
        sub     edx, edi
        call    component_from_end
        xor     edx, edx
        bt      esi, edi
        setc    dl
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
        inc     edi
        cmp     edi, 5
        jb      .char
        pop     edi
        pop     esi
        mov     eax, ebx
        mov     edx, IDX_chkTogether
        call    component_from_end
        pop     edx
        cmp     edx, 1
        sete    dl
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]

        call    read_background         ; Background choice
        push    eax
        mov     eax, ebx
        mov     edx, IDX_cbxBackground
        call    component_from_end
        pop     edx
        call    TComboBox_SetItemIndex

        mov     eax, ebx                ; Display Mode: "Native (automatic)"
        call    setup_native
        mov     edx, str_volume         ; Music Volume 0..10 (default 10)
        mov     ecx, 10
        call    read_dword_def
        cmp     eax, 10
        jbe     .vol_ok
        mov     eax, 10
.vol_ok:
        push    eax
        mov     eax, ebx
        mov     edx, IDX_tbVolume
        call    component_from_end
        pop     edx
        call    TTrackBar_SetPosition
        call    read_amount             ; Number of characters 0..6 (default 3)
        push    eax
        mov     eax, ebx
        mov     edx, IDX_tbAmount
        call    component_from_end
        pop     edx
        call    TTrackBar_SetPosition
        mov     edx, str_wander         ; Let them wander (default off)
        call    read_dword
        neg     eax
        sbb     eax, eax
        neg     eax
        push    eax
        mov     eax, ebx
        mov     edx, IDX_chkWander
        call    component_from_end
        pop     edx
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
        mov     edx, str_spread         ; Spread out evenly (default off)
        call    read_flag
        push    eax
        mov     eax, ebx
        mov     edx, IDX_chkSpread
        call    component_from_end
        pop     edx
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
        mov     edx, str_holly_turn     ; Holly's own scene takes turns too
        call    read_flag               ; (default off)
        push    eax
        mov     eax, ebx
        mov     edx, IDX_chkHollyTurn
        call    component_from_end
        pop     edx
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
        mov     eax, ebx                ; Change Every: typable, 10..999 s,
        call    setup_change            ; greyed out when it can't apply

        pop     eax                     ; Skip Settings Splash
        test    eax, eax
        jz      .done
        mov     eax, ebx                ; go straight to the options page,
        mov     edx, [ebx+F_btnOK]      ; exactly as if "Settings..." had
        call    TfrmConfigure_btnOKClick ; been clicked
.done:
        pop     ebx
        xor     eax, eax                ; replaced instructions
        pop     edx
        pop     ecx
        pop     ecx
        jmp     0x469D12

; =============================================================================
; TfrmConfigure.btnOKClick, end of the "reveal options" branch (0x46A1AB).
; Show the new group, grow the dialog and move the buttons below it.
; =============================================================================
hook_reveal:
        push    ebx
        mov     ebx, [ebp-4]            ; Self

        mov     eax, ebx
        mov     edx, IDX_gbSplash
        call    component_from_end
        mov     dl, 1
        call    TControl_SetVisible
        mov     eax, ebx
        mov     edx, IDX_gbDisplays
        call    component_from_end
        mov     dl, 1
        call    TControl_SetVisible
        mov     eax, ebx
        mov     edx, IDX_gbScene
        call    component_from_end
        mov     dl, 1
        call    TControl_SetVisible
        mov     eax, ebx
        mov     edx, IDX_gbBackground
        call    component_from_end
        mov     dl, 1
        call    TControl_SetVisible
        mov     eax, ebx
        mov     edx, IDX_gbVolume
        call    component_from_end
        mov     dl, 1
        call    TControl_SetVisible

        mov     eax, ebx
        call    TControl_GetClientH
        lea     edx, [eax+GROW]
        mov     eax, ebx
        call    TForm_SetClientHeight

        mov     eax, [ebx+F_btnInfo]
        call    move_down
        mov     eax, [ebx+F_btnOK]
        call    move_down
        mov     eax, [ebx+F_btnCancel]
        call    move_down
        call    place_defaults

        pop     ebx
        jmp     0x46A489

; The bottom row on the options page: Info, Defaults, OK, Cancel, evenly
; spaced across the groups' width. ebx = TfrmConfigure.
CB_FINDSTRINGEXACT    equ 0x158
place_defaults:
        mov     eax, [ebx+F_btnInfo]
        mov     edx, 15
        call    TControl_SetLeft
        mov     eax, [ebx+F_btnOK]
        mov     edx, 179
        call    TControl_SetLeft
        mov     eax, [ebx+F_btnCancel]
        mov     edx, 261
        call    TControl_SetLeft
        mov     eax, ebx
        mov     edx, IDX_btnDefaults
        call    component_from_end
        push    eax
        mov     dword [eax+F_CheckBox_OnClick], on_defaults
        mov     [eax+F_CheckBox_OnClick+4], ebx
        mov     edx, 97
        call    TControl_SetLeft
        mov     eax, [ebx+F_btnOK]
        mov     edx, [eax+F_Top]
        mov     eax, [esp]
        call    TControl_SetTop
        pop     eax
        mov     dl, 1
        jmp     TControl_SetVisible

; =============================================================================
; Defaults: every control back to what a freshly installed copy's Settings
; window shows (nothing saved), as in 1998: the current screen mode selected
; (the original's own fallback), Change Every 30, Speed and Snow in the
; middle, an empty playlist with Random Play ticked, and every new option
; at its "as in the original" setting. Nothing is saved until OK; Cancel
; undoes it. eax = TfrmConfigure (OnClick, Self), edx = Sender.
; =============================================================================
on_defaults:
        push    ebx
        push    esi
        push    edi
        mov     ebx, eax
        call    get_native              ; Display Mode: the current mode
        mov     edi, mode_str
        mov     eax, [dm_buf+108]
        call    put_uint
        mov     dword [edi], ' x '
        add     edi, 3
        mov     eax, [dm_buf+112]
        call    put_uint
        mov     byte [edi], 0
        mov     eax, [ebx+F_cbxDisplayMode]
        call    TWinControl_GetHandle
        push    mode_str
        push    -1
        push    CB_FINDSTRINGEXACT
        push    eax
        call    [p_SendMessageA]
        mov     edx, eax                ; -1 if it isn't listed, as the
        mov     eax, [ebx+F_cbxDisplayMode] ; original would leave it
        call    TComboBox_SetItemIndex

        mov     eax, [ebx+F_updnChange] ; Change Every 30 seconds
        mov     edx, 30
        call    TUpDown_SetPosition
        mov     eax, [ebx+F_tbSpeed]    ; Speed in the middle
        mov     edx, 2
        call    TTrackBar_SetPosition
        mov     eax, [ebx+F_tbSnow]     ; Snow in the middle (Snow 2)
        mov     edx, 3
        call    TTrackBar_SetPosition
        mov     eax, [ebx+F_lbPlaylist] ; an empty playlist
        mov     eax, [eax+0x1EC]        ; Items
        mov     edx, [eax]
        call    [edx+0x40]              ; Clear
        mov     eax, [ebx+F_chkRandomPlay]
        mov     dl, 1
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]

        mov     esi, IDX_chkSkipStartup ; both splash screens shown
        call    .uncheck
        mov     esi, IDX_chkSkipSettings
        call    .uncheck
        mov     esi, IDX_chkTogether
        call    .uncheck
        mov     esi, IDX_chkWander
        call    .uncheck
        mov     esi, IDX_chkSpread
        call    .uncheck
        mov     esi, IDX_chkHollyTurn
        call    .uncheck
        mov     esi, IDX_chkAngels      ; every character
.chars: mov     eax, ebx
        mov     edx, esi
        call    component_from_end
        mov     dl, 1
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
        dec     esi
        cmp     esi, IDX_chkAngels-4
        jae     .chars
        mov     eax, ebx                ; main display only
        mov     edx, IDX_cbxDisplays
        call    component_from_end
        xor     edx, edx
        call    TComboBox_SetItemIndex
        mov     eax, ebx                ; Original background
        mov     edx, IDX_cbxBackground
        call    component_from_end
        xor     edx, edx
        call    TComboBox_SetItemIndex
        mov     eax, ebx                ; the original number of characters
        mov     edx, IDX_tbAmount
        call    component_from_end
        mov     edx, 3
        call    TTrackBar_SetPosition
        mov     eax, ebx                ; music at full volume
        mov     edx, IDX_tbVolume
        call    component_from_end
        mov     edx, 10
        call    TTrackBar_SetPosition

        mov     eax, ebx
        call    update_change_enabled
        pop     edi
        pop     esi
        pop     ebx
        ret

.uncheck:
        mov     eax, ebx
        mov     edx, esi
        call    component_from_end
        xor     edx, edx
        mov     ecx, [eax]
        jmp     [ecx+VMT_SetChecked]

; eax = value, edi = where to write its decimal digits -> edi past them
put_uint:
        push    ebx
        mov     ecx, 10
        xor     ebx, ebx
.div:   xor     edx, edx
        div     ecx
        push    edx
        inc     ebx
        test    eax, eax
        jnz     .div
.out:   pop     eax
        add     al, '0'
        stosb
        dec     ebx
        jnz     .out
        pop     ebx
        ret

move_down:                              ; eax = control
        mov     edx, [eax+F_Top]
        add     edx, GROW
        jmp     TControl_SetTop

; =============================================================================
; TfrmConfigure.btnOKClick, save branch, just before Registry.CloseKey
; (0x46A45C). Save the two checkboxes.
; =============================================================================
hook_save:
        push    ebx
        mov     ebx, [ebp-4]            ; Self

        mov     eax, ebx
        mov     edx, IDX_chkSkipStartup
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     edx, str_skip_startup
        call    write_flag

        mov     eax, ebx
        mov     edx, IDX_chkSkipSettings
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     edx, str_skip_settings
        call    write_flag

        mov     eax, ebx
        mov     edx, IDX_cbxDisplays
        call    component_from_end
        call    TComboBox_GetItemIndex
        mov     ecx, eax
        test    ecx, ecx
        jns     .multi_ok
        xor     ecx, ecx                ; nothing selected: main display only
.multi_ok:
        mov     edx, str_multi
        call    write_flag

        mov     eax, ebx                ; Characters, "Keep them together"
        call    dialog_chars
        push    edx
        mov     ecx, eax
        mov     edx, str_chars
        call    write_flag
        pop     edx
        xor     ecx, ecx
        cmp     edx, 1
        sete    cl
        mov     edx, str_together
        call    write_flag

        mov     eax, ebx
        mov     edx, IDX_cbxBackground
        call    component_from_end
        call    TComboBox_GetItemIndex
        mov     ecx, eax
        test    ecx, ecx
        jns     .bg_ok
        xor     ecx, ecx                ; nothing selected: matching
.bg_ok:
        mov     edx, str_background
        call    write_flag

        mov     eax, ebx                ; Music Volume
        mov     edx, IDX_tbVolume
        call    component_from_end
        mov     ecx, [eax+F_TrackBar_Position]
        mov     edx, str_volume
        call    write_flag

        mov     eax, ebx                ; Number of characters
        mov     edx, IDX_tbAmount
        call    component_from_end
        mov     ecx, [eax+F_TrackBar_Position]
        mov     edx, str_amount
        call    write_flag

        mov     eax, ebx                ; Let them wander
        mov     edx, IDX_chkWander
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     edx, str_wander
        call    write_flag

        mov     eax, ebx                ; Spread out evenly
        mov     edx, IDX_chkSpread
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     edx, str_spread
        call    write_flag

        mov     eax, ebx                ; Holly's own scene takes turns too
        mov     edx, IDX_chkHollyTurn
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     edx, str_holly_turn
        call    write_flag

        mov     eax, [ebx+F_cbxDisplayMode] ; Display Mode: Native?
        call    TComboBox_GetItemIndex
        xor     ecx, ecx
        test    eax, eax
        jnz     .not_native
        inc     ecx
.not_native:
        push    ecx
        mov     edx, str_native
        call    write_flag
        pop     ecx
        test    ecx, ecx
        jz      .mode_done
        call    get_native              ; also save the size it is now, in
        mov     ecx, [dm_buf+108]       ; place of the 640 x 480 the original
        mov     edx, str_reg_width      ; wrote for a mode it couldn't read
        call    write_flag
        mov     ecx, [dm_buf+112]
        mov     edx, str_reg_height
        call    write_flag
.mode_done:

        pop     ebx
        mov     eax, [ebp-8]            ; replaced instructions:
        call    TRegistry_CloseKey      ;   Registry.CloseKey
        jmp     0x46A464

; =============================================================================
; Main program, start of the "/S" (full-screen saver) branch (0x46AD8C).
; Remember that we are the full-screen saver, so DirectDrawCreate below uses
; cnc-ddraw. Settings (/C) and the preview (/P) keep Windows' own DirectDraw,
; which handles both of them correctly on modern Windows.
; =============================================================================
hook_saver:
        mov     byte [saver_mode], 1
        call    multi_setup             ; Multiple Displays (may start copies)
        call    native_probe            ; real screen size, before cnc-ddraw
        call    load_cnc                ; before any window is created
        call    apply_volume            ; Music Volume
        cmp     byte [is_child], 0
        jne     .extra_copy
        push    0x46AF14                ; replaced instructions
        push    1
        jmp     0x46AD93
.extra_copy:                            ; skip the "only one copy may run"
        jmp     0x46ADBB                ; mutex check: we are meant to be extra

; =============================================================================
; Preview (/p) start-up (0x46AB23). The preview and the screensaver both took
; the same "only one copy" lock, "ff98", and the screensaver quits if it is
; already taken. Windows 98 closed the preview before starting the
; screensaver; Windows 10 and 11 do not, so if the wait time ran out while
; Screen Saver Settings was open, the screensaver flashed and quit. The
; preview now takes a lock of its own.
; Leaving a full-screen Preview, Windows starts the new preview the moment the
; screensaver window closes, while that copy is still releasing the display;
; setting up DirectDraw then can fail ("SetCooperativeLevel: Invalid Params").
; So first wait (up to 5 s) until no screensaver holds "ff98" (it now keeps it
; until its process has ended). The lock is only
; opened and closed, never waited on, so the preview can never end up owning
; it.
; =============================================================================
hook_pvmutex:
        pushad
        call    resolve_all
        mov     esi, 50
.wait:  push    str_mutex_saver
        push    0
        push    0x100000                ; SYNCHRONIZE
        call    [p_OpenMutexA]
        test    eax, eax
        jz      .free                   ; no screensaver running
        push    eax
        call    [p_CloseHandle]
        push    100
        call    [p_Sleep]
        dec     esi
        jnz     .wait
.free:  popad
        push    str_mutex_preview       ; was "ff98"
        push    1
        jmp     0x46AB2A

; =============================================================================
; TfrmSaver.FormCreate, after the settings are read (0x45CA19), before the
; window is sized and DirectDraw is set up. With Multiple Displays on, use the
; resolution of the area this copy covers; extra copies play no music.
; =============================================================================
hook_formcreate:
        mov     eax, [ebp-4]            ; Self
        mov     edx, [my_w]
        test    edx, edx
        jz      .native
        mov     [eax+0x340], edx        ; Width
        mov     edx, [my_h]
        mov     [eax+0x344], edx        ; Height
        jmp     .music
.native:                                ; Display Mode "Native (automatic)"
        cmp     byte [saver_mode], 0
        je      .music
        mov     edx, str_native
        call    read_flag
        test    eax, eax
        mov     eax, [ebp-4]
        jz      .music
        mov     edx, [native_w]
        test    edx, edx
        jz      .music
        mov     [eax+0x340], edx        ; Width
        mov     edx, [native_h]
        mov     [eax+0x344], edx        ; Height
.music:
        cmp     byte [is_child], 0
        je      .go
        mov     dword [eax+0x34C], 0    ; playlist count
.go:
        imul    edx, [eax+0x348], 0x3E8 ; replaced instructions
        jmp     0x45CA26

; =============================================================================
; TfrmSaver.FormShow (0x45CD80) and FormMouseMove (0x45CD3C).
; The original stores the cursor's desktop position when the window appears
; and closes once a mouse message is more than 5 pixels from it. That compares
; window coordinates with desktop coordinates, which only works for a window
; at the top-left of the main display. With Multiple Displays on, both use
; the real desktop cursor position instead (GetCursorPos looked up before
; cnc-ddraw loaded, so it isn't cnc-ddraw's game-coordinates version).
; =============================================================================
hook_formshow:
        cmp     dword [multi_mode], 0
        je      .orig
        push    eax
        push    cur_start
        call    [p_GetCursorPos]
        pop     eax
.orig:  add     eax, 0x360              ; replaced instruction
        jmp     0x45CD85

hook_mousemove:
        cmp     dword [multi_mode], 0
        jne     .multi
        push    ebp                     ; replaced instructions
        mov     ebp, esp
        mov     ecx, eax
        jmp     0x45CD41
.multi:
        push    eax                     ; Self
        push    cur_now
        call    [p_GetCursorPos]
        pop     ecx
        mov     eax, [cur_now]
        sub     eax, [cur_start]
        cdq
        xor     eax, edx
        sub     eax, edx
        cmp     eax, 5
        jg      .quit
        mov     eax, [cur_now+4]
        sub     eax, [cur_start+4]
        cdq
        xor     eax, edx
        sub     eax, edx
        cmp     eax, 5
        jg      .quit
        ret     8                       ; (Sender, Shift, X, Y): X, Y on the stack
.quit:  mov     eax, ecx
        call    0x45D1CC                ; TfrmSaver.Shutdown
        ret     8

; =============================================================================
; Characters. "Characters" (REG_DWORD) is a mask of the ticked characters:
;   bit 0 angels   1 penguins   2 stars   3 teddy bears   4 holly
; "Together" (REG_DWORD, 0/1, "Keep them together in one scene"): only the
; mixed scene, with just the ticked characters, which never changes.
; Otherwise how they are shown follows from how many are ticked: one character
; shows only its own scene; several take turns between their own scenes and
; the mixed scene with only the ticked characters (all five: the original).
; Holly's own scene (the one behind the start-up logo, without the logo) is
; only used when holly is the one character ticked, or with "Holly's own
; scene takes turns too" ("Holly Turn", REG_DWORD 0/1, default off): the
; original never rotates to it, and with others ticked holly appears in the
; mixed scene, as it always did.
; (An older "Show" value, from a version with a "Show them" list, is ignored.)
; Without "Characters" the older single "Scene" choice is converted:
;   0 all (changing) -> all five   1 everyone together -> all five, together
;   2..6 angels, penguins, stars, teddy bears, holly -> that one
; With several scenes the program changes between them at random as it
; always did; with just one it starts on it (after the logo, unless "Skip at
; start-up" is ticked) and then never changes scene.
; Program's scene numbers: 0 mixed, 1 angels, 2 holly (with the logo only as
; the start-up splash), 3 penguins, 4 stars, 5 teddy bears.
; =============================================================================

; TLvl1 constructor, random first scene (0x4566C5): preview, or "Skip at
; start-up". Any of the chosen scenes.
hook_randscene:
        call    0x402904                ; replaced: Randomize
        or      eax, -1
        call    pick_scene
        mov     edx, [ebp-4]            ; Self
        mov     [edx+0x10], eax
        jmp     0x4566E1

; Scene start (0x4575DF), after the current scene [esi+0x10] has been built:
; choose the next one, never the current one. After the start-up logo any
; chosen scene follows; once a lone chosen scene is showing, the scene timer
; is switched off.
hook_nextscene:
        mov     al, [splash_active]
        mov     byte [splash_active], 0 ; the logo scene has been built
        mov     [splash_showing], al    ; and stays up until the next one
        test    al, al
        jnz     .pick
        call    load_scenes
        cmp     eax, 1
        jne     .pick
        mov     byte [scene_locked], 1
.pick:  mov     eax, [esi+0x10]
        call    pick_scene
        mov     [esi+0x10], eax
        jmp     0x4575F6

; Mixed scene, choosing each character's picture (0x458374, in place of
; Random(5)). -> eax = the picture: 0 angel, 1 holly, 2 penguin, 3 star,
; 4 teddy bear, picked at random from the ticked characters only. With all
; five ticked it makes the same Random(5) call as the original.
hook_mixpick:
        push    ebx
        call    load_scenes
        mov     ebx, [char_mask]
        mov     eax, ebx
        call    popcount
        call    0x402abc                ; Random(count)
        xor     ecx, ecx
.find:  bt      ebx, ecx
        jnc     .next
        dec     eax
        js      .got
.next:  inc     ecx
        cmp     ecx, 5
        jb      .find
        xor     ecx, ecx
.got:   movzx   eax, byte [mix_picture+ecx]
        pop     ebx
        ret

; TfrmSaver.tmrTimerTimer (0x45D09C): the scene-change timer.
hook_timer:
        cmp     byte [scene_locked], 0
        jne     .off
        mov     edx, [eax+0x35C]        ; replaced instruction
        jmp     0x45D0A2
.off:   ret

; Logo scene, just before the logo is created (0x458AF3). Scene 2 is built
; with the logo only as the start-up splash; as the chosen "Holly" scene it
; is built without it.
hook_logo:
        cmp     byte [splash_active], 0
        je      .no_logo
        cmp     dword [pat_d], 0
        je      .one_middle
        call    pattern_setup
.one_middle:
        mov     ecx, [edi+0x64]         ; replaced instructions
        mov     dl, 1
        mov     eax, [0x452504]
        jmp     0x458AFD
.no_logo:
        call    scatter_holly
        jmp     0x458B75                ; end of the scene setup

; The original builds this scene in fours: each holly and its mirror images
; across and down, which then move as one pattern. That is kept for the
; start-up logo only; in holly's own scene each one gets a place and
; directions of its own. edi = scene. Preserves all registers.
scatter_holly:
        pushad
        mov     ebx, [edi+0x64]
        xor     esi, esi
.next:  mov     eax, [ebx+0x14]
        cmp     esi, [eax+8]
        jae     .done
        mov     edx, esi
        call    get_sprite
        inc     esi
        cmp     byte [eax+4], 0         ; shown?
        je      .next
        cmp     dword [eax+0x68], HOLLY_HANDLER
        jne     .next
        mov     edi, eax
        mov     eax, 2
        call    0x402ABC                ; System.Random
        inc     eax
        mov     [edi+0x98], al          ; left or right
        mov     eax, 2
        call    0x402ABC
        inc     eax
        mov     [edi+0xA8], al          ; up or down
        mov     eax, edi
        call    0x4541DC                ; width
        mov     ecx, eax
        mov     eax, [ebx+0x1C]
        sub     eax, ecx
        call    0x402ABC
        push    eax
        mov     eax, edi
        call    0x454194                ; height
        mov     ecx, eax
        mov     eax, [ebx+0x0C]
        sub     eax, ecx
        call    0x402ABC
        mov     edx, eax
        pop     eax
        call    spread_put
        jmp     .next
.done:  popad
        ret

; eax = a scene to avoid (the current one), or -1 -> eax = the next scene:
; the only chosen one, or a random chosen one other than eax.
; Preserves ebx, esi, edi, ebp.
pick_scene:
        push    ebx
        mov     ebx, eax
        call    load_scenes
        cmp     eax, 1
        ja      .random
        mov     eax, [scene_list]
        pop     ebx
        ret
.random:
        call    0x402abc                ; Random(count)
        mov     eax, [scene_list+eax*4]
        cmp     eax, ebx
        jne     .done
        mov     eax, [scene_count]
        jmp     .random
.done:  pop     ebx
        ret

; Builds the list of chosen scenes once. -> eax = how many.
; Preserves ebx, esi, edi, ebp.
load_scenes:
        cmp     byte [scene_loaded], 0
        jne     .have
        push    ebx
        push    esi
        call    read_chars
        mov     [char_mask], eax
        mov     ebx, eax
        xor     esi, esi                ; count
        test    edx, edx
        jz      .own                    ; own scenes only
        mov     dword [scene_list], 0   ; the mixed scene
        inc     esi
        cmp     edx, 1
        je      .done                   ; all together only
.own:   xor     ecx, ecx
.each:  bt      ebx, ecx
        jnc     .skip
        cmp     ecx, 4                  ; holly: its own scene only when it is
        jne     .add                    ; the one character ticked (the original
        cmp     ebx, 16                 ; shows it only behind the start-up logo;
        je      .add                    ; holly is in the mixed scene), or with
        push    ecx                     ; "Holly's own scene takes turns too"
        push    edx
        mov     edx, str_holly_turn
        call    read_flag
        pop     edx
        pop     ecx
        test    eax, eax
        jz      .skip
.add:
        movzx   eax, byte [own_scene+ecx]
        mov     [scene_list+esi*4], eax
        inc     esi
.skip:  inc     ecx
        cmp     ecx, 5
        jb      .each
.done:  mov     [scene_count], esi
        mov     byte [scene_loaded], 1
        pop     esi
        pop     ebx
.have:  mov     eax, [scene_count]
        ret

; -> eax = the "Characters" mask (never 0), edx = "Show" 0..2.
; Preserves ebx, esi, edi, ebp.
read_chars:
        mov     edx, str_chars
        or      ecx, -1
        call    read_dword_def
        cmp     eax, -1
        je      .convert
        and     eax, 31
        jnz     .have
        mov     eax, 31                 ; none ticked: all of them
.have:  push    eax
        mov     edx, str_together
        xor     ecx, ecx
        call    read_dword_def
        mov     ecx, eax
        pop     eax
        jmp     show_for_mask
.convert:                               ; from the older "Scene" choice
        call    read_scene
        xor     ecx, ecx
        cmp     eax, 1                  ; "Everyone together"
        sete    cl
        movzx   eax, byte [old_scene_chars+eax]
        jmp     show_for_mask

; eax = mask, ecx = "Keep them together" -> eax = mask, edx = "Show":
; together, only the mixed scene with the ticked characters (1); otherwise one
; character shows only its own scene (0), several take turns between their own
; scenes and a mix of them (2).
show_for_mask:
        mov     edx, 1
        test    ecx, ecx
        jnz     .done
        push    eax
        call    popcount
        xor     edx, edx
        cmp     eax, 1
        je      .one
        mov     edx, 2
.one:   pop     eax
.done:  ret

; -> eax = the older "Scene" setting 0..6 (anything else counts as 0)
read_scene:
        mov     edx, str_scene
        call    read_dword
        cmp     eax, 6
        jbe     .ok
        xor     eax, eax
.ok:    ret

; eax = TfrmConfigure -> eax = the ticked characters' mask, edx = "Show"
; for them and "Keep them together" (0, 1 or 2). Preserves ebx, esi, edi, ebp.
dialog_chars:
        push    ebx
        push    esi
        push    edi
        mov     ebx, eax
        xor     esi, esi
        xor     edi, edi
.each:  mov     eax, ebx
        mov     edx, IDX_chkAngels
        sub     edx, edi
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        test    al, al
        jz      .skip
        bts     esi, edi
.skip:  inc     edi
        cmp     edi, 5
        jb      .each
        mov     eax, ebx
        mov     edx, IDX_chkTogether
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        movzx   ecx, al
        mov     eax, esi
        call    show_for_mask
        pop     edi
        pop     esi
        pop     ebx
        ret

; eax = mask, edx = "Show" -> eax = how many scenes that gives.
scene_total:
        push    edx
        call    popcount
        pop     edx
        test    edx, edx
        jz      .done                   ; own scenes only
        cmp     edx, 1
        jne     .mixed
        xor     eax, eax                ; together only
.mixed: inc     eax
.done:  ret

; eax -> eax = the number of bits set. Preserves all but ecx, edx.
popcount:
        mov     ecx, eax
        xor     eax, eax
.bit:   test    ecx, ecx
        jz      .done
        lea     edx, [ecx-1]
        and     ecx, edx
        inc     eax
        jmp     .bit
.done:  ret

; =============================================================================
; "Change Every ... seconds" in Settings. Originally a read-only box with an
; up/down control, 15..300 in steps of 5. Now it can be typed into (digits
; only), the minimum is 10 seconds and the maximum 999; the arrows still step
; by 5. It is greyed out when it can't have any effect: a single set of
; characters (which never changes) with "Skip at start-up" ticked (so there
; is no opening logo whose length it would set).
; =============================================================================
F_gbChangeEvery       equ 0x2F8
F_edtChange           equ 0x2FC
F_updnChange          equ 0x300
F_lblSeconds          equ 0x304
VMT_SetEnabled        equ 0x60
F_CheckBox_OnClick    equ 0x104        ; TControl.FOnClick (TNotifyEvent)
F_ComboBox_OnChange   equ 0x22C        ; TCustomComboBox.FOnChange
TEdit_SetReadOnly     equ 0x425010     ; eax=Self, dl=Value
TEdit_SetMaxLength    equ 0x424ED4     ; eax=Self, edx=Value
TUpDown_SetMin        equ 0x464ED0     ; eax=Self, dx=Value
TUpDown_SetMax        equ 0x464F18
TUpDown_GetPosition   equ 0x464E98     ; eax=Self -> ax
TUpDown_SetPosition   equ 0x464FBC     ; eax=Self, dx=Value
TWinControl_GetHandle equ 0x433440     ; eax=Self -> eax
CHANGE_MIN            equ 10
CHANGE_MAX            equ 999
F_lblLess             equ 0x33C
F_tbSnow              equ 0x340
F_tbSpeed             equ 0x330
F_lbPlaylist          equ 0x30C
F_chkRandomPlay       equ 0x320
TTrackBar_SetMax      equ 0x464624     ; eax=Self, edx=Value
TTrackBar_SetPosition equ 0x4645F4
TLabel_SetCaption     equ 0x42D75C     ; eax=Self, edx=AnsiString
TControl_SetLeft      equ 0x42CF10     ; eax=Self, edx=Value

; eax = TfrmConfigure (end of FormCreate, after the settings were loaded)
setup_change:
        push    ebx
        push    esi
        mov     ebx, eax
        call    resolve_all
        mov     esi, [ebx+F_updnChange]
        mov     eax, esi
        mov     edx, CHANGE_MIN
        call    TUpDown_SetMin
        mov     eax, esi
        mov     edx, CHANGE_MAX
        call    TUpDown_SetMax
        mov     edx, str_change         ; the saved value again: the old
        call    read_dword              ; minimum of 15 rounded anything
        test    eax, eax                ; lower up when it was loaded
        jz      .edit
        mov     edx, eax
        mov     eax, esi
        call    TUpDown_SetPosition
.edit:  mov     esi, [ebx+F_edtChange]
        mov     eax, esi
        xor     edx, edx
        call    TEdit_SetReadOnly
        mov     eax, esi
        mov     edx, 3
        call    TEdit_SetMaxLength
        mov     eax, esi
        call    TWinControl_GetHandle
        mov     esi, eax
        push    -16                     ; GWL_STYLE
        push    esi
        call    [p_GetWindowLongA]
        or      eax, 0x2000             ; ES_NUMBER: digits only
        push    eax
        push    -16
        push    esi
        call    [p_SetWindowLongA]

        mov     esi, [ebx+F_tbSnow]     ; Snow: six steps, the first none
        mov     eax, esi
        mov     edx, 5
        call    TTrackBar_SetMax
        mov     edx, str_snow
        mov     ecx, 2                  ; the original default
        call    read_dword_def
        lea     edx, [eax+1]            ; setting -1..4 -> position 0..5
        mov     eax, esi
        call    TTrackBar_SetPosition
        mov     eax, [ebx+F_lblLess]
        mov     edx, str_none_label
        call    TLabel_SetCaption
        mov     eax, [ebx+F_lblLess]
        mov     edx, 4
        call    TControl_SetLeft

        mov     esi, IDX_chkAngels      ; be told when the five characters
.wire:  mov     eax, ebx
        mov     edx, esi
        call    component_from_end
        mov     dword [eax+F_CheckBox_OnClick], on_choice_changed
        mov     [eax+F_CheckBox_OnClick+4], ebx
        dec     esi
        cmp     esi, IDX_chkAngels-4
        jae     .wire
        mov     eax, ebx                ; "Keep them together"
        mov     edx, IDX_chkTogether
        call    component_from_end
        mov     dword [eax+F_CheckBox_OnClick], on_choice_changed
        mov     [eax+F_CheckBox_OnClick+4], ebx
        mov     eax, ebx                ; and "Skip at start-up"
        mov     edx, IDX_chkSkipStartup
        call    component_from_end
        mov     dword [eax+F_CheckBox_OnClick], on_choice_changed
        mov     [eax+F_CheckBox_OnClick+4], ebx

        mov     eax, ebx
        call    update_change_enabled
        pop     esi
        pop     ebx
        ret

; TNotifyEvent: eax = the form (Data), edx = Sender. If that unticked the
; last ticked character, tick it again: at least one is always ticked.
on_choice_changed:
        push    ebx
        push    esi
        mov     ebx, eax
        mov     esi, edx
        call    dialog_chars
        test    eax, eax
        jnz     .ok
        mov     eax, esi
        mov     dl, 1
        mov     ecx, [eax]
        call    [ecx+VMT_SetChecked]
.ok:    mov     eax, ebx
        pop     esi
        pop     ebx
        jmp     update_change_enabled

; eax = TfrmConfigure
update_change_enabled:
        push    ebx
        push    esi
        mov     ebx, eax
        mov     esi, 1                  ; enabled
        call    dialog_chars
        call    scene_total
        cmp     eax, 1
        jne     .set                    ; several scenes: they change
        mov     eax, ebx
        mov     edx, IDX_chkSkipStartup
        call    component_from_end
        mov     ecx, [eax]
        call    [ecx+VMT_GetChecked]
        test    al, al
        jz      .set                    ; the logo shows first: still used
        xor     esi, esi
.set:   mov     eax, [ebx+F_edtChange]
        call    .enable
        mov     eax, [ebx+F_updnChange]
        call    .enable
        mov     eax, [ebx+F_lblSeconds]
        call    .enable
        mov     eax, [ebx+F_gbChangeEvery]
        call    .enable

        xor     esi, esi                ; Holly's own scene takes turns too:
        mov     eax, ebx                ; only with holly and others ticked,
        call    dialog_chars            ; taking turns
        cmp     edx, 2
        jne     .holly
        bt      eax, 4
        setc    cl
        movzx   esi, cl
.holly: mov     eax, ebx
        mov     edx, IDX_chkHollyTurn
        call    component_from_end
        call    .enable
        pop     esi
        pop     ebx
        ret
.enable:                                ; eax = control, esi = 0/1
        mov     edx, esi
        mov     ecx, [eax]
        jmp     [ecx+VMT_SetEnabled]

; Settings OK, saving "Change" (0x46A2BA): use the number typed in the box,
; kept within 10..999 (an empty box keeps the arrows' value).
hook_savechange:
        push    ebx
        mov     ebx, [ebp-4]            ; Self
        mov     eax, [ebx+F_edtChange]
        call    TWinControl_GetHandle
        push    16
        push    num_buf
        push    eax
        call    [p_GetWindowTextA]
        push    esi
        mov     esi, num_buf
        call    atoi
        pop     esi
        test    eax, eax
        jnz     .clamp
        mov     eax, [ebx+F_updnChange]
        call    TUpDown_GetPosition
        movsx   eax, ax
.clamp: cmp     eax, CHANGE_MIN
        jge     .min_ok
        mov     eax, CHANGE_MIN
.min_ok:
        cmp     eax, CHANGE_MAX
        jle     .max_ok
        mov     eax, CHANGE_MAX
.max_ok:
        mov     ecx, eax                ; as the original: ecx = value
        pop     ebx
        jmp     0x46A2CB

; =============================================================================
; Snow. Originally five steps, "Snow" 0..4, drawing 50 + 100 x Snow flakes.
; Now six: "Snow" -1 means none, and 0..4 mean what they always did, so
; existing settings look the same. The slider is 0..5 (= Snow + 1) and its
; left-hand label reads "None".
; =============================================================================

; TLvl1 setup, number of snowflakes (0x456EF6); eax = TLvl1
hook_snowcount:
        mov     edx, [eax+0x18]         ; Snow
        test    edx, edx
        js      .none
        imul    edx, edx, 100           ; replaced: 50 + 100 x Snow
        add     edx, 50
        jmp     0x456EFD
.none:  xor     edx, edx                ; no flakes
        jmp     0x456EFD

; Settings OK, saving "Snow" (0x46A2F4): position 0..5 -> -1..4
hook_savesnow:
        mov     eax, [ebp-4]            ; replaced instructions
        mov     eax, [eax+F_tbSnow]
        mov     ecx, [eax+0x20C]        ; TTrackBar.FPosition
        dec     ecx
        jmp     0x46A303

; =============================================================================
; Display Mode "Native (automatic)": the main display's own resolution, read
; each time the screensaver starts. Shown first in the Display Mode list;
; saved as "Native Mode" = 1 (plus the size it was then, as Width/Height).
; =============================================================================
F_cbxDisplayMode      equ 0x2F4
F_TrackBar_Position   equ 0x20C        ; TTrackBar.FPosition
CB_GETCURSEL          equ 0x147
CB_INSERTSTRING       equ 0x14A

; eax = TfrmConfigure (the list is already filled and selected)
setup_native:
        push    ebx
        push    esi
        mov     ebx, eax
        call    resolve_all
        mov     eax, [ebx+F_cbxDisplayMode]
        call    TWinControl_GetHandle
        mov     esi, eax
        push    0
        push    0
        push    CB_GETCURSEL
        push    esi
        call    [p_SendMessageA]
        push    eax                     ; what the original selected
        push    str_native_item
        push    0
        push    CB_INSERTSTRING
        push    esi
        call    [p_SendMessageA]
        mov     edx, str_native
        call    read_flag
        pop     edx
        test    eax, eax
        jz      .shift
        xor     edx, edx                ; Native chosen
        jmp     .set
.shift: test    edx, edx
        js      .set                    ; nothing was selected
        inc     edx                     ; the list moved down one
.set:   mov     eax, [ebx+F_cbxDisplayMode]
        call    TComboBox_SetItemIndex
        pop     esi
        pop     ebx
        ret

; -> dm_buf = the main display's current mode (dmPelsWidth +108,
; dmPelsHeight +112, dmDisplayFrequency +120). Preserves ebx, esi, edi, ebp.
get_native:
        call    resolve_all
        mov     word [dm_buf+36], 156   ; dmSize
        push    dm_buf
        push    -1                      ; ENUM_CURRENT_SETTINGS
        push    0                       ; the primary display
        call    [p_EnumDisplaySettingsA]
        ret

; Full-screen saver start, before cnc-ddraw loads (it answers display questions
; with its own emulated mode once loaded): note the main display's real mode.
native_probe:
        pushad
        call    resolve_all
        mov     eax, [p_SetProcessDpiAwarenessContext]
        test    eax, eax
        jz      .old
        push    -4                      ; per-monitor aware v2, as cnc-ddraw uses
        call    eax
        test    eax, eax
        jnz     .aware
.old:   mov     eax, [p_SetProcessDPIAware]
        test    eax, eax
        jz      .aware
        call    eax
.aware: call    get_native
        test    eax, eax
        jz      .out
        mov     eax, [dm_buf+108]
        mov     [native_w], eax
        mov     eax, [dm_buf+112]
        mov     [native_h], eax
        mov     eax, [dm_buf+120]
        mov     [native_hz], eax
.out:   popad
        ret

; =============================================================================
; Music Volume (0..10, default 10). Sets this program's own volume (its entry
; in Windows' Volume mixer), which the MIDI music plays through. Only the main
; full-screen copy plays music.
; =============================================================================
apply_volume:
        pushad
        cmp     byte [is_child], 0
        jne     .out
        call    resolve_all
        mov     edx, str_volume
        mov     ecx, 10
        call    read_dword_def
        cmp     eax, 10
        jbe     .ok
        mov     eax, 10
.ok:    imul    eax, eax, 0xFFFF
        xor     edx, edx
        mov     ecx, 10
        div     ecx                     ; 0..0xFFFF
        mov     edx, eax
        shl     edx, 16
        or      eax, edx                ; left and right
        push    eax
        push    0
        call    [p_waveOutSetVolume]
.out:   popad
        ret

; =============================================================================
; Lower CPU use (always on; it was a Settings option until v1.6 tidy-up, and
; the old "Lower CPU" value is now ignored). TfrmSaver.Idle (0x45CE46) draws a frame and asks
; for the next straight away, so it keeps a CPU core busy. With the option on,
; frames are paced to about 60 a second, an exact fraction of the display's
; refresh rate (sleeping in between), as the original ran on 1998 screens; the
; animation is timed by the clock, so its speed doesn't change.
; =============================================================================
; =============================================================================
; GameWorld collision pass (0x4530F1..0x4531C5): every active sprite is tested
; against every earlier one. The original fetches each sprite through
; GetGameSprite -> TList.Get, which sets up an exception frame and a string
; temporary on every call; with the many sprites of a large picture (spanning
; displays) that overhead took most of each frame. Same pairs, same order,
; same tests and calls; only the list reads are direct.
; =============================================================================
; Faster still (1.6.2): the original pair test (0x454AD8) rebuilds both
; rectangles for every corner it checks. Once a frame, the switched-on
; characters are listed (in list order) with their rectangles, and only pairs
; whose rectangles are within 2 pixels of each other get the original checks
; and pair test, which can only be true for overlapping rectangles. The pairs
; are still visited in the original order. A bump reaction (stars, penguins)
; only moves the two characters involved and swaps their places in the list,
; so their two entries are refreshed after each one. Lists longer than
; RECT_CAP use the loop below unchanged.
RECT_CAP              equ 4096
fast_collide:
        cmp     ebx, [pat_world]        ; the start-up logo across two displays
        jne     .no_pattern
        call    pattern_step
.no_pattern:
        cmp     ebx, [sp_world]         ; Spread out evenly
        jne     .no_spread
        call    spread_step
.no_spread:
        mov     eax, [ebx+0x14]         ; GameWorld.Sprites (TList)
        mov     ecx, [eax+8]
        cmp     ecx, RECT_CAP
        ja      fast_collide_plain
        xor     edx, edx
        xor     esi, esi
.coll:  cmp     edx, ecx
        jae     .listed
        call    get_sprite
        cmp     byte [eax+4], 0         ; switched on?
        je      .skip
        mov     [act_idx+esi*4], edx
        push    ecx
        call    cache_rect
        pop     ecx
        inc     esi
.skip:  inc     edx
        jmp     .coll
.listed:
        mov     [act_n], esi
        mov     dword [esp], 1          ; a
.outer: mov     eax, [esp]
        cmp     eax, [act_n]
        jae     .done
        mov     dword [esp+4], 0        ; b = 0 .. a-1
.inner: mov     eax, [esp+4]
        cmp     eax, [esp]
        jae     .next_a
        mov     ecx, [esp]
        mov     ecx, [act_idx+ecx*4]
        shl     ecx, 4
        add     ecx, rect_cache         ; rectangle i
        mov     edx, [act_idx+eax*4]
        shl     edx, 4
        add     edx, rect_cache         ; rectangle j
        mov     eax, [ecx+8]
        add     eax, 2
        cmp     eax, [edx]
        jl      .next_b
        mov     eax, [edx+8]
        add     eax, 2
        cmp     eax, [ecx]
        jl      .next_b
        mov     eax, [ecx+12]
        add     eax, 2
        cmp     eax, [edx+4]
        jl      .next_b
        mov     eax, [edx+12]
        add     eax, 2
        cmp     eax, [ecx+4]
        jl      .next_b
        mov     edx, [esp+4]            ; close: the original checks
        mov     edx, [act_idx+edx*4]
        call    get_sprite
        mov     ebp, eax                ; sprite j
        mov     edx, [esp]
        mov     edx, [act_idx+edx*4]
        call    get_sprite              ; sprite i
        cmp     word [eax+0x62], 0
        jne     .test
        cmp     word [ebp+0x62], 0
        je      .next_b
.test:  mov     edx, ebp
        call    0x454AD8                ; do they overlap?
        test    al, al
        je      .next_b
        mov     edx, [esp+4]
        mov     edx, [act_idx+edx*4]
        call    get_sprite
        mov     ebp, eax                ; sprite j
        mov     edx, [esp]
        mov     edx, [act_idx+edx*4]
        call    get_sprite
        mov     ecx, eax                ; sprite i
        mov     edx, ebp
        mov     eax, [ebp+0x64]
        inc     dword [collide_count]
        call    [ebp+0x60]              ; sprite j's OnCollide(j, i)
        mov     edx, [esp]
        mov     edx, [act_idx+edx*4]
        call    cache_rect
        mov     edx, [esp+4]
        mov     edx, [act_idx+edx*4]
        call    cache_rect
.next_b:
        inc     dword [esp+4]
        jmp     .inner
.next_a:
        inc     dword [esp]
        jmp     .outer
.done:  jmp     0x4531C6

; ebx = GameWorld, edx = list index: rect_cache[index] = the sprite's left,
; top, right, bottom, as the original rectangle (0x4541A4) has them: the
; position goes through the program's own 64-bit Round (0x402950), keeping the
; low half. A 32-bit fistp here raised "Invalid floating point operation" in
; 1.6.2 and 1.6.3: a teddy bear that drifts off the bottom restarts above the
; top at an unsigned 0 - height (0x459891): 2^32 - 223 instead of -223. Preserves all but eax and ecx.
cache_rect:
        push    edi
        push    edx
        call    get_sprite
        mov     edi, edx
        shl     edi, 4
        add     edi, rect_cache
        push    eax
        fld     qword [eax+0x90]
        call    0x402950                ; Round -> edx:eax
        mov     [edi], eax
        mov     eax, [esp]
        fld     qword [eax+0xA0]
        call    0x402950
        mov     [edi+4], eax
        mov     eax, [esp]
        call    0x4541DC                ; width
        add     eax, [edi]
        mov     [edi+8], eax
        pop     eax
        call    0x454194                ; height
        add     eax, [edi+4]
        mov     [edi+12], eax
        pop     edx
        pop     edi
        ret

fast_collide_plain:
        mov     eax, [ebx+0x14]         ; GameWorld.Sprites (TList)
        mov     esi, [eax+8]
        dec     esi
        test    esi, esi
        jle     .done
        mov     dword [esp], 1          ; i
.outer: mov     edx, [esp]
        call    get_sprite
        cmp     byte [eax+4], 0         ; active?
        je      .next_i
        mov     edi, [esp]              ; j = 0 .. i-1
        mov     dword [esp+4], 0
.inner: mov     edx, [esp+4]
        call    get_sprite
        cmp     byte [eax+4], 0
        je      .next_j
        mov     ebp, eax                ; sprite j
        mov     edx, [esp]
        call    get_sprite              ; sprite i
        cmp     word [eax+0x62], 0
        jne     .test
        cmp     word [ebp+0x62], 0
        je      .next_j
.test:  mov     edx, ebp
        call    0x454AD8                ; do they overlap?
        test    al, al
        je      .next_j
        mov     edx, [esp+4]
        call    get_sprite
        mov     ebp, eax                ; sprite j
        mov     edx, [esp]
        call    get_sprite
        mov     ecx, eax                ; sprite i
        mov     edx, ebp
        mov     eax, [ebp+0x64]
        inc     dword [collide_count]
        call    [ebp+0x60]              ; sprite j's OnCollide(j, i)
.next_j:
        inc     dword [esp+4]
        dec     edi
        jnz     .inner
.next_i:
        inc     dword [esp]
        dec     esi
        jnz     .outer
.done:  jmp     0x4531C6

; ebx = GameWorld, edx = index -> eax = sprite (out of range: the original
; GetGameSprite, which raises its exception). Preserves all but eax.
get_sprite:
        mov     eax, [ebx+0x14]
        cmp     edx, [eax+8]
        jae     .slow
        mov     eax, [eax+4]
        mov     eax, [eax+edx*4]
        ret
.slow:  mov     eax, ebx
        jmp     0x452E88

hook_idle:
        mov     byte [ebx], 0           ; replaced: Done := False
        inc     dword [frame_count]
        cmp     byte [cpu_ready], 0
        jne     .ready
        call    cpu_setup
.ready: cmp     byte [low_cpu], 0
        je      .out
        call    pace_frame
.out:   pop     ebx                     ; replaced: pop ebx; ret
        ret

; Preview (/p) loop (0x46AC7B): the small picture in Screen Saver Settings is
; drawn by its own loop (draw a frame, ProcessMessages, repeat while the
; preview window exists), which never rests. Paced the same way.
hook_pvidle:
        inc     dword [frame_count]
        cmp     byte [cpu_ready], 0
        jne     .ready
        call    cpu_setup
.ready: call    pace_frame
        mov     eax, [0x46C054]         ; replaced: Application
        mov     eax, [eax]
        jmp     0x46AC82

; Waits until the next frame is due (about 60 a second, see cpu_setup).
; Preserves all registers.
pace_frame:
        pushad
        call    [p_timeGetTime]
        shl     eax, 8                  ; now, in 1/256 ms
        mov     ecx, [next_due]
        sub     ecx, eax                ; time left until the next frame
        jle     .behind
        mov     edx, [period_fp]
        shl     edx, 1
        cmp     ecx, edx
        ja      .reset                  ; clock jumped: start afresh
        shr     ecx, 8
        jz      .next
        push    ecx
        call    [p_Sleep]
        jmp     .next
.behind:
        neg     ecx
        cmp     ecx, [period_fp]
        jbe     .next                   ; a little late: keep the rhythm
.reset: mov     [next_due], eax         ; far behind (or the first frame)
.next:  mov     eax, [period_fp]
        add     [next_due], eax
        popad
        ret

; =============================================================================
; Number of characters. Each scene tries far more characters than fit (width/2
; for most scenes, width/4 for holly) at random places. The overlap check
; (0x457644..0x45819F) throws a character away if it overlaps an earlier
; one, kept or not (its ten retries never work; see "Spread out evenly"), so the screen always fills to
; about the same number. "Amount" (REG_DWORD 0..6, default 3) changes the
; room each character needs instead: inside that check only (44 calls), the
; widths and heights are scaled by sqrt(100/p) for p = 40, 55, 75, 100, 125,
; 150, 200 per cent, so about p per cent as many fit. At 100 they are the
; originals. Holly tries too few to fill a smaller spacing, so above 100 it
; also tries p per cent as many.
; =============================================================================

; -> eax = the "Amount" setting 0..6. Preserves ebx, esi, edi, ebp.
read_amount:
        mov     edx, str_amount
        mov     ecx, 3
        call    read_dword_def
        cmp     eax, 6
        jbe     .ok
        mov     eax, 3
.ok:    ret

; Loads amount_pct and amount_k once. Preserves all registers.
load_amount:
        cmp     byte [amount_loaded], 0
        jne     .done
        pushad
        call    read_amount
        mov     ecx, [amount_table+eax*4]
        mov     [amount_pct], ecx
        mov     ecx, [space_table+eax*4]
        mov     [amount_k], ecx
        mov     byte [amount_loaded], 1
        popad
.done:  ret

; In place of call 0x4541DC / 0x454194 (eax = sprite -> its width / height)
; inside the overlap check. Like those, changes only eax and edx.
scaled_width:
        call    0x4541DC
        jmp     scale_size
scaled_height:
        call    0x454194
scale_size:
        cmp     byte [splash_active], 0 ; the start-up logo: as it was
        jne     .done
        call    load_amount
        cmp     dword [amount_k], 1000
        je      .done
        push    ecx
        imul    eax, [amount_k]
        xor     edx, edx
        mov     ecx, 1000
        div     ecx
        pop     ecx
.done:  ret

; Holly, in place of: mov eax,[edi+4] / mov ebp,[eax+0x60] / shr ebp,2
count_holly:
        mov     eax, [edi+4]
        mov     ebp, [eax+0x60]
        shr     ebp, 2
        cmp     byte [splash_active], 0 ; the start-up logo: as it was
        jne     .done
        call    load_amount
        mov     eax, [amount_pct]
        cmp     eax, 100
        jbe     .done
        push    edx
        imul    eax, ebp
        mov     ecx, 100
        xor     edx, edx
        div     ecx
        mov     ebp, eax
        pop     edx
.done:  ret

; =============================================================================
; Let them wander. Every moving sprite goes through one movement routine
; (0x4550D0: Self=ebx, the elapsed milliseconds since its last move at
; [esp+8]). With "Wander" (REG_DWORD 0/1, default off) each character now and
; then (on average every WANDER_MS) reverses its direction across or up and
; down. The original already lets teddy bears and snowflakes drift at random
; across the screen; snow is left alone, and so is the stars' up-and-down
; bounce, which has its own gravity.
; =============================================================================
; Loads wander_on once. Preserves all registers.
load_wander:
        cmp     byte [wander_loaded], 0
        jne     .done
        pushad
        mov     edx, str_wander
        call    read_dword
        test    eax, eax
        setnz   byte [wander_on]
        mov     byte [wander_loaded], 1
        popad
.done:  ret

; Angels and the mixed scene never move by themselves in the original: they
; hover while the view drifts. With Wander on, each one starts drifting in a
; random direction at about half holly's speed, and gets holly's handler
; (0x458B84), which bounces any character off the edges of its scene's
; picture. Called in place of the overlap check in those two builders
; (0x4584DB, 0x458688): eax = scene, edx = the new character.
HOLLY_HANDLER         equ 0x458B84
wander_start:
        call    load_wander
        cmp     byte [wander_on], 0
        je      0x457644
        pushad
        mov     ebx, edx
        mov     esi, eax
        mov     dword [ebx+0x68], HOLLY_HANDLER
        mov     [ebx+0x6C], esi
        mov     eax, 2
        call    0x402ABC                ; System.Random
        inc     eax
        mov     [ebx+0x98], al          ; left or right
        mov     eax, 2
        call    0x402ABC
        inc     eax
        mov     [ebx+0xA8], al          ; up or down
        call    wander_speed
        mov     edx, eax
        mov     eax, [ebx+0x9C]
        call    0x454060                ; set the speed across
        call    wander_speed
        mov     edx, eax
        mov     eax, [ebx+0xAC]
        call    0x454060                ; and up and down
        popad
        jmp     0x457644

; esi = scene -> eax = Random(10) + (Speed + 1) x 10
wander_speed:
        mov     eax, 10
        call    0x402ABC
        mov     edx, [esi+0x14]
        inc     edx
        imul    edx, edx, 10
        add     eax, edx
        ret

WANDER_MS             equ 5000
SNOW_HANDLER          equ 0x4565C8
STAR_HANDLER          equ 0x459414

hook_wander:
        call    load_wander
        cmp     byte [wander_on], 0
        je      .orig
        cmp     byte [splash_showing], 0 ; the start-up logo: its holly keeps
        jne     .orig                   ; to its mirrored pattern
        pushad
        mov     eax, [ebx+0x68]         ; the sprite's own per-move handler
        cmp     eax, SNOW_HANDLER
        je      .done
        mov     ecx, [esp+32+8]         ; elapsed ms
        test    ecx, ecx
        jle     .done
        cmp     ecx, 1000
        jbe     .chance
        mov     ecx, 1000
.chance:
        push    ecx
        mov     eax, WANDER_MS
        call    0x402ABC                ; System.Random
        pop     ecx
        cmp     eax, ecx
        jae     .done                   ; not this time
        mov     eax, 2
        call    0x402ABC                ; which way: 0 across, 1 up/down
        test    eax, eax
        jz      .across
        cmp     dword [ebx+0x68], STAR_HANDLER
        je      .across                 ; stars keep their bounce
        lea     ecx, [ebx+0xA8]
        jmp     .flip
.across:
        lea     ecx, [ebx+0x98]
.flip:  mov     al, [ecx]
        cmp     al, 1
        je      .rev
        cmp     al, 2
        jne     .done                   ; not moving that way
.rev:   xor     al, 3                   ; 1 <-> 2
        mov     [ecx], al
.done:  popad
.orig:  cmp     byte [ebx+0x98], 0      ; replaced instruction
        jmp     0x45511C

; =============================================================================
; Spread out evenly ("Spread", REG_DWORD 0/1, default off). The 1998 placement
; leaves gaps: its ten retries never work (the flag at 0x457652 isn't set
; again), and the characters it rejects stay in the list, hidden, keeping
; others out. With Spread on, that check still decides how many are shown;
; then, before the scene's first frame is drawn, the ones shown are laid out
; again, each in the emptiest of SPREAD_TRIES random spots. Characters that
; move also get a small push away from close neighbours, at most 20 x (Speed +
; 1) pixels a second on top of their own drift, or the random drifting would
; bunch them up again within a minute. Ones that only hover are left alone,
; and so is the start-up logo's scene.
;
; The table below lists the scene's shown characters. It is rebuilt whenever a
; scene is built, and dropped if the sprite list changes length.
; =============================================================================
SPREAD_TRIES          equ 24
TEDDY_HANDLER         equ 0x4598C8

; Loads spread_on once. Preserves all registers.
load_spread:
        cmp     byte [spread_loaded], 0
        jne     .done
        pushad
        mov     edx, str_spread
        call    read_dword
        test    eax, eax
        setnz   byte [spread_on]
        mov     byte [spread_loaded], 1
        popad
.done:  ret

; Start of the overlap check (0x457644; eax = scene, edx = new character),
; which every scene calls for each one: the scene needs laying out.
hook_place:
        call    load_spread
        cmp     byte [spread_on], 0
        je      .orig
        mov     dword [sp_world], 0
        cmp     byte [splash_active], 0
        jne     .orig
        push    ecx
        mov     [sp_scene], eax
        mov     ecx, [eax+0x64]
        mov     [sp_world], ecx
        mov     byte [sp_pending], 1
        pop     ecx
.orig:  push    ebx                     ; replaced instructions
        push    esi
        push    edi
        push    ebp
        add     esp, -0x94
        jmp     0x45764E

; From fast_collide, once a frame for the characters' layer, after they have
; moved. ebx = GameWorld, ebp = the time (ms). Preserves all registers.
spread_step:
        pushad
        mov     eax, [ebx+0x14]
        mov     ecx, [eax+8]            ; sprites in the list
        cmp     byte [sp_pending], 0
        je      .running
        mov     byte [sp_pending], 0
        cmp     ecx, RECT_CAP           ; too many for the table: as in 1998
        ja      .drop
        mov     [sp_listed], ecx
        mov     [sp_last], ebp
        call    spread_layout
        jmp     .out
.running:
        cmp     ecx, [sp_listed]
        je      .same
.drop:  mov     dword [sp_world], 0     ; not the scene that was laid out
        jmp     .out
.same:  mov     eax, ebp
        sub     eax, [sp_last]
        mov     [sp_last], ebp
        jle     .out
        cmp     eax, 100
        jbe     .dt_ok
        mov     eax, 100
.dt_ok: cvtsi2ss xmm0, eax
        mulss   xmm0, [f_milli]
        movss   [sp_dt], xmm0           ; seconds

        xor     esi, esi                ; where everyone is now
.where: call    spread_centre
        inc     esi
        cmp     esi, [sp_n]
        jb      .where

        mov     ecx, [sp_n]             ; new pushes for a sixteenth of them
        shr     ecx, 4
        inc     ecx
.push:  mov     esi, [sp_cursor]
        inc     esi
        cmp     esi, [sp_n]
        jb      .cur_ok
        xor     esi, esi
.cur_ok:
        mov     [sp_cursor], esi
        push    ecx
        call    spread_force
        pop     ecx
        dec     ecx
        jnz     .push

        xor     esi, esi                ; and everyone moves by theirs
.move:  call    spread_move
        inc     esi
        cmp     esi, [sp_n]
        jb      .move
.out:   popad
        ret

; Lists the scene's shown characters and lays them out. ebx = GameWorld.
spread_layout:
        mov     edi, [sp_scene]
        xor     edx, edx
        xor     esi, esi
.list:  cmp     edx, [sp_listed]
        jae     .listed
        call    get_sprite
        inc     edx
        cmp     byte [eax+4], 0         ; shown?
        je      .list
        cmp     dword [eax+0x68], SNOW_HANDLER
        je      .list
        mov     ecx, [eax+0x34]         ; its picture
        test    ecx, ecx
        jz      .list
        cmp     ecx, [edi+0x30]         ; the Zoo Software logo
        je      .list
        mov     [sp_sprite+esi*4], eax
        cvtsi2ss xmm0, dword [ecx+0x14]
        mulss   xmm0, [f_half]
        movss   [sp_hw+esi*4], xmm0
        cvtsi2ss xmm0, dword [ecx+0x10]
        mulss   xmm0, [f_half]
        movss   [sp_hh+esi*4], xmm0
        xor     eax, eax
        mov     [sp_vx+esi*4], eax
        mov     [sp_vy+esi*4], eax
        mov     [sp_frac+esi*4], eax
        inc     esi
        jmp     .list
.listed:
        mov     [sp_n], esi
        mov     dword [sp_cursor], 0
        test    esi, esi
        jnz     .some
        mov     [sp_world], esi
        ret
.some:  cvtsi2ss xmm0, dword [ebx+0x1C] ; reach = 2 x the average spacing
        cvtsi2ss xmm1, dword [ebx+0x0C]
        movss   [sp_w], xmm0
        movss   [sp_h], xmm1
        mulss   xmm0, xmm1
        cvtsi2ss xmm1, esi
        divss   xmm0, xmm1
        sqrtss  xmm0, xmm0
        addss   xmm0, xmm0
        movss   [sp_reach], xmm0
        mov     eax, [edi+0x14]         ; Speed 0..4
        inc     eax
        imul    eax, eax, 20
        cvtsi2ss xmm0, eax
        movss   [sp_push], xmm0

        xor     esi, esi
.place: mov     dword [sp_best], 0xBF800000     ; -1.0
        mov     dword [sp_tries], SPREAD_TRIES
        mov     edi, [sp_sprite+esi*4]
.try:   mov     eax, edi
        call    0x4541DC                ; width
        mov     ecx, eax
        mov     eax, [ebx+0x1C]
        sub     eax, ecx
        call    0x402ABC                ; System.Random
        mov     [sp_tx], eax
        mov     eax, edi
        call    0x454194                ; height
        mov     ecx, eax
        mov     eax, [ebx+0x0C]
        sub     eax, ecx
        call    0x402ABC
        mov     [sp_ty], eax
        mov     ecx, esi                ; against those already placed
        call    spread_room
        comiss  xmm0, [sp_best]
        jbe     .worse
        movss   [sp_best], xmm0
        mov     eax, [sp_tx]
        mov     [sp_bx], eax
        mov     eax, [sp_ty]
        mov     [sp_by], eax
.worse: dec     dword [sp_tries]
        jnz     .try
        mov     eax, [sp_bx]
        mov     edx, [sp_by]
        cmp     dword [edi+0x68], STAR_HANDLER
        jne     .not_star
        mov     [edi+0x84], edx         ; a star bounces from this height
.not_star:
        call    spread_put
        call    spread_centre
        inc     esi
        cmp     esi, [sp_n]
        jb      .place
        ret

; edi = sprite, eax = x, edx = y: put it there. Preserves ebx, esi, edi.
spread_put:
        push    edx
        cvtsi2sd xmm0, eax
        sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x4541F0                ; X := (pops its argument)
        pop     edx
        cvtsi2sd xmm0, edx
        sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x454270                ; Y :=
        ret

; esi = table entry: its middle, from where the sprite is now (or far away if
; it isn't shown). Changes eax, xmm0.
spread_centre:
        mov     eax, [sp_sprite+esi*4]
        cmp     byte [eax+4], 0
        je      .away
        cvtsd2ss xmm0, [eax+0x90]
        addss   xmm0, [sp_hw+esi*4]
        movss   [sp_cx+esi*4], xmm0
        cvtsd2ss xmm0, [eax+0xA0]
        addss   xmm0, [sp_hh+esi*4]
        movss   [sp_cy+esi*4], xmm0
        ret
.away:  mov     eax, [f_away]
        mov     [sp_cx+esi*4], eax
        mov     [sp_cy+esi*4], eax
        ret

; The free room around entry esi if it were at sp_tx, sp_ty: the squared gap
; to the nearest of the first ecx entries, leaving itself out -> xmm0. Stops
; early once it can't beat sp_best. Changes eax, xmm0-xmm7.
spread_room:
        cvtsi2ss xmm1, dword [sp_tx]
        addss   xmm1, [sp_hw+esi*4]
        cvtsi2ss xmm2, dword [sp_ty]
        addss   xmm2, [sp_hh+esi*4]
        movss   xmm0, [f_huge]
        movss   xmm7, [f_abs]
        xorps   xmm6, xmm6
        xor     eax, eax
.next:  cmp     eax, ecx
        jae     .done
        cmp     eax, esi
        je      .skip
        movss   xmm3, xmm1
        subss   xmm3, [sp_cx+eax*4]
        andps   xmm3, xmm7
        subss   xmm3, [sp_hw+eax*4]
        subss   xmm3, [sp_hw+esi*4]
        maxss   xmm3, xmm6
        movss   xmm4, xmm2
        subss   xmm4, [sp_cy+eax*4]
        andps   xmm4, xmm7
        subss   xmm4, [sp_hh+eax*4]
        subss   xmm4, [sp_hh+esi*4]
        maxss   xmm4, xmm6
        mulss   xmm3, xmm3
        mulss   xmm4, xmm4
        addss   xmm3, xmm4
        minss   xmm0, xmm3
        comiss  xmm0, [sp_best]
        jbe     .done
.skip:  inc     eax
        jmp     .next
.done:  ret

; The push on entry esi: away from each neighbour within reach, stronger the
; closer it is, and from the picture's edges as if it were mirrored there.
; Changes eax, ecx, edi, xmm0-xmm7.
spread_force:
        xor     eax, eax
        mov     [sp_vx+esi*4], eax
        mov     [sp_vy+esi*4], eax
        mov     edi, [sp_sprite+esi*4]
        cmp     byte [edi+4], 0
        je      .out
        mov     al, [edi+0x98]
        or      al, [edi+0xA8]
        jz      .out                    ; it only hovers
        xorps   xmm0, xmm0              ; sum across
        xorps   xmm1, xmm1              ; sum down
        movss   xmm7, [sp_reach]
        xor     ecx, ecx
.next:  cmp     ecx, esi
        je      .skip
        movss   xmm2, [sp_cx+esi*4]
        subss   xmm2, [sp_cx+ecx*4]
        movss   xmm3, [sp_cy+esi*4]
        subss   xmm3, [sp_cy+ecx*4]
        movss   xmm4, xmm2
        mulss   xmm4, xmm4
        movss   xmm5, xmm3
        mulss   xmm5, xmm5
        addss   xmm4, xmm5
        sqrtss  xmm4, xmm4              ; distance
        comiss  xmm4, xmm7
        jae     .skip
        comiss  xmm4, [f_one]
        jb      .skip
        movss   xmm5, xmm4              ; (1 - d / reach) / d
        divss   xmm5, xmm7
        movss   xmm6, [f_one]
        subss   xmm6, xmm5
        divss   xmm6, xmm4
        mulss   xmm2, xmm6
        addss   xmm0, xmm2
        mulss   xmm3, xmm6
        addss   xmm1, xmm3
.skip:  inc     ecx
        cmp     ecx, [sp_n]
        jb      .next

        movss   xmm2, [sp_cx+esi*4]     ; left and right edges
        call    .edge
        addss   xmm0, xmm3
        movss   xmm2, [sp_w]
        subss   xmm2, [sp_cx+esi*4]
        call    .edge
        subss   xmm0, xmm3
        cmp     dword [edi+0x68], TEDDY_HANDLER
        je      .sides_only             ; teddy bears float off and back on
        movss   xmm2, [sp_cy+esi*4]
        call    .edge
        addss   xmm1, xmm3
        movss   xmm2, [sp_h]
        subss   xmm2, [sp_cy+esi*4]
        call    .edge
        subss   xmm1, xmm3
.sides_only:
        movss   xmm2, xmm0              ; at most 1 in all
        mulss   xmm2, xmm2
        movss   xmm3, xmm1
        mulss   xmm3, xmm3
        addss   xmm2, xmm3
        movss   xmm4, [sp_push]
        comiss  xmm2, [f_one]
        jbe     .gentle
        sqrtss  xmm2, xmm2
        divss   xmm4, xmm2
.gentle:
        mulss   xmm0, xmm4
        mulss   xmm1, xmm4
        movss   [sp_vx+esi*4], xmm0
        movss   [sp_vy+esi*4], xmm1
.out:   ret
.edge:  addss   xmm2, xmm2              ; xmm2 = distance to an edge -> xmm3
        divss   xmm2, xmm7
        movss   xmm3, [f_one]
        subss   xmm3, xmm2
        xorps   xmm2, xmm2
        maxss   xmm3, xmm2
        minss   xmm3, [f_one]
        ret

; Moves entry esi by its push for this frame, keeping it inside the picture's
; edges (teddy bears only sideways). Changes eax, ecx, edx, edi, xmm0-xmm3.
spread_move:
        mov     edi, [sp_sprite+esi*4]
        cmp     byte [edi+4], 0
        je      .out
        mov     al, [edi+0x98]
        or      al, [edi+0xA8]
        jz      .out
        movss   xmm0, [sp_vx+esi*4]
        mulss   xmm0, [sp_dt]
        cvtss2sd xmm0, xmm0
        addsd   xmm0, [edi+0x90]
        movss   xmm1, [sp_w]
        subss   xmm1, [sp_hw+esi*4]
        subss   xmm1, [sp_hw+esi*4]
        cvtss2sd xmm1, xmm1
        minsd   xmm0, xmm1
        xorps   xmm2, xmm2
        maxsd   xmm0, xmm2
        sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x4541F0                ; X :=

        movss   xmm0, [sp_vy+esi*4]
        mulss   xmm0, [sp_dt]
        movss   xmm1, [sp_h]
        subss   xmm1, [sp_hh+esi*4]
        subss   xmm1, [sp_hh+esi*4]
        cmp     dword [edi+0x68], STAR_HANDLER
        je      .star
        cvtss2sd xmm0, xmm0
        cvtss2sd xmm1, xmm1
        xorps   xmm2, xmm2
        movsd   xmm3, [edi+0xA0]
        cmp     dword [edi+0x68], TEDDY_HANDLER
        jne     .clamp
        comisd  xmm3, xmm2              ; a teddy bear coming or going
        jbe     .out
        comisd  xmm3, xmm1
        jae     .out
.clamp: addsd   xmm0, xmm3
        minsd   xmm0, xmm1
        maxsd   xmm0, xmm2
.set_y: sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x454270                ; Y :=
.out:   ret

.star:  addss   xmm0, [sp_frac+esi*4]   ; a star: move the height it bounces
        cvttss2si eax, xmm0             ; from, a whole pixel at a time
        cvtsi2ss xmm2, eax
        subss   xmm0, xmm2
        movss   [sp_frac+esi*4], xmm0
        test    eax, eax
        jz      .out
        mov     ecx, [edi+0x84]
        add     eax, ecx
        jns     .not_top
        xor     eax, eax
.not_top:
        cvttss2si edx, xmm1             ; at most height - 1, as Random gives:
        dec     edx                     ; on the edge itself, the edge check
        cmp     eax, edx                ; (0x459588) turns a falling star
        jle     .base                   ; round still speeding up, and it
        mov     eax, edx                ; shoots up and down the picture
.base:  mov     [edi+0x84], eax
        sub     eax, ecx
        cvtsi2sd xmm0, eax
        addsd   xmm0, [edi+0xA0]
        jmp     .set_y

; A teddy bear that floated off the bottom restarts just above the top
; (0x4598A0; its new Y, 0 - height, is at [esp+4]). The original leaves the
; high half 0, which makes it 4294967073 instead of -223, so it never comes
; back and the scene slowly empties. Right with Spread on; as it was if not.
hook_teddy_y:
        xor     eax, eax
        cmp     byte [spread_on], 0
        je      .orig
        mov     eax, [esp+4]
        sar     eax, 31
.orig:  mov     [esp+8], eax
        jmp     0x4598A6

; The end of that routine (0x4598B8; ebx = teddy bear, esi = scene): with
; Spread on, it comes back at the emptiest of SPREAD_TRIES places along the edge.
hook_teddy_x:
        cmp     byte [spread_on], 0
        je      .orig
        cmp     byte [sp_pending], 0
        jne     .orig
        mov     eax, [esi+0x64]
        test    eax, eax
        jz      .orig
        cmp     eax, [sp_world]
        jne     .orig
        pushad
        mov     edi, ebx
        mov     ebx, eax
        xor     esi, esi                ; its place in the table
.find:  cmp     [sp_sprite+esi*4], edi
        je      .found
        inc     esi
        cmp     esi, [sp_n]
        jb      .find
        jmp     .done
.found: xor     eax, eax
        mov     [sp_vx+esi*4], eax
        mov     [sp_vy+esi*4], eax
        cvtsd2si eax, [edi+0xA0]
        mov     [sp_ty], eax
        mov     dword [sp_best], 0xBF800000     ; -1.0
        mov     dword [sp_tries], SPREAD_TRIES
.try:   mov     eax, edi
        call    0x4541DC
        mov     ecx, eax
        mov     eax, [ebx+0x1C]
        sub     eax, ecx
        call    0x402ABC
        mov     [sp_tx], eax
        mov     ecx, [sp_n]
        call    spread_room
        comiss  xmm0, [sp_best]
        jbe     .worse
        movss   [sp_best], xmm0
        mov     eax, [sp_tx]
        mov     [sp_bx], eax
.worse: dec     dword [sp_tries]
        jnz     .try
        mov     eax, [sp_bx]
        mov     edx, [sp_ty]
        call    spread_put
.done:  popad
.orig:  xor     edx, edx                ; replaced instructions
        mov     eax, ebx
        call    0x4544E4                ; show it
        jmp     0x4598C1

; =============================================================================
; The start-up logo with one picture across displays side by side. The
; original's fours (a holly, and its mirror images across, down and both)
; have one middle, the logo, so only the main display shows a pattern. Here
; the images are mirrored across around the middle of the main display and of
; the one beside it, pat_d apart. Two mirrors make a pattern that repeats
; every 2 x pat_d, so each image of the four is shown at each repeat that
; falls in the picture, and the holly still drifts from one display to the
; other. Up and down, they are mirrored around the logo, as before.
;
; The scene's own sprites are used: pat_n fours, each image having pat_copies
; sprites for its repeats. The pattern moves them all from one position per
; four; they don't move by themselves. Any not needed just now wait at the left
; edge of the scene, outside the picture. Uses the Spread out evenly tables,
; which that scene doesn't need: sp_cx = the middle of the holly, across from
; the logo; sp_cy = its top; sp_vx, sp_vy = pixels a millisecond.
; =============================================================================

; The holly scene has been built, except for the logo. edi = scene.
; Preserves all registers.
pattern_setup:
        pushad
        mov     ebx, [edi+0x64]
        xor     edx, edx
        xor     esi, esi
.list:  mov     eax, [ebx+0x14]         ; the holly shown, in fours
        cmp     edx, [eax+8]
        jae     .listed
        call    get_sprite
        inc     edx
        cmp     byte [eax+4], 0
        je      .list
        cmp     dword [eax+0x68], HOLLY_HANDLER
        jne     .list
        cmp     esi, RECT_CAP
        jae     .listed
        mov     [sp_sprite+esi*4], eax
        inc     esi
        jmp     .list
.listed:
        shr     esi, 2                  ; how many fours
        jz      .out
        mov     eax, [sp_sprite]
        call    0x4541DC
        mov     [pat_w], eax            ; holly's size
        mov     eax, [sp_sprite]
        call    0x454194
        neg     eax
        add     eax, [ebx+0x0C]
        mov     [pat_low], eax          ; the lowest its top can be
        mov     ecx, [edi+0x68]         ; the view: left, right edge
        cvttsd2si eax, [ecx+0x54]
        mov     [pat_left], eax
        add     eax, [ecx+0x4C]
        mov     [pat_right], eax
        mov     eax, [pat_w]            ; repeats that can show at once
        add     eax, [ecx+0x4C]
        mov     ebp, [pat_d]
        add     ebp, ebp                ; the pattern repeats this far apart
        xor     edx, edx
        div     ebp
        inc     eax
        mov     [pat_copies], eax
        mov     eax, esi                ; as many fours as keep the screen as
        mul     ebp                     ; full as the original's
        div     dword [ebx+0x1C]
        mov     ecx, eax
        mov     eax, esi                ; and as there are sprites for
        xor     edx, edx
        div     dword [pat_copies]
        cmp     eax, ecx
        jbe     .count
        mov     eax, ecx
.count: test    eax, eax
        jz      .out
        mov     [pat_n], eax
        shl     esi, 2
        mov     [pat_listed], esi
        cvtsi2ss xmm0, dword [pat_w]
        mulss   xmm0, [f_half]
        movss   [pat_hw], xmm0
        cvtsi2ss xmm0, dword [ebx+0x1C]
        mulss   xmm0, [f_half]
        movss   [pat_mid], xmm0
        cvtsi2ss xmm0, ebp
        movss   [pat_rep], xmm0

        mov     esi, [pat_n]            ; the last first: each uses sprites
.four:  dec     esi                     ; at or after its original's
        mov     ecx, esi
        shl     ecx, 2
        mov     edi, [sp_sprite+ecx*4]  ; the original of the four
        cvtsd2ss xmm0, [edi+0x90]
        addss   xmm0, [pat_hw]
        subss   xmm0, [pat_mid]
        call    pattern_wrap
        movss   [sp_cx+esi*4], xmm0
        cvtsd2ss xmm0, [edi+0xA0]
        movss   [sp_cy+esi*4], xmm0
        mov     eax, [edi+0x9C]
        mov     dl, [edi+0x98]
        call    .speed
        movss   [sp_vx+esi*4], xmm0
        mov     eax, [edi+0xAC]
        mov     dl, [edi+0xA8]
        call    .speed
        movss   [sp_vy+esi*4], xmm0
        movsd   xmm0, [edi+0x20]        ; its picture number, and the mirror
        movsd   [pat_frame], xmm0       ; images', which turn the other way
        cvtss2sd xmm1, [0x458B80]
        subsd   xmm1, xmm0
        movsd   [pat_frame+8], xmm1
        mov     al, [edi+0x28]
        mov     [pat_turn], al
        xor     edx, edx                ; image 0..3: 1 = across, 2 = down
.image: xor     ecx, ecx
.copy:  call    pattern_sprite
        mov     byte [eax+0x98], 0
        mov     byte [eax+0xA8], 0
        mov     ebp, edx
        and     ebp, 1
        movsd   xmm0, [pat_frame+ebp*8]
        movsd   [eax+0x20], xmm0
        push    edx
        and     dl, 1
        xor     dl, [pat_turn]
        mov     [eax+0x28], dl
        pop     edx
        inc     ecx
        cmp     ecx, [pat_copies]
        jb      .copy
        inc     edx
        cmp     edx, 4
        jb      .image
        test    esi, esi
        jnz     .four

        mov     ecx, [pat_n]            ; put the spare ones away
        imul    ecx, [pat_copies]
        shl     ecx, 2
.spare: cmp     ecx, [pat_listed]
        jae     .ready
        mov     eax, [sp_sprite+ecx*4]
        mov     byte [eax+4], 0
        inc     ecx
        jmp     .spare
.ready: mov     [pat_world], ebx
        call    0x40630C                ; the time (ms)
        mov     [pat_last], eax
        call    pattern_place
.out:   popad
        ret
; eax = speed object, dl = direction (1 back, 2 on) -> xmm0 = pixels a ms
.speed: cvtsi2ss xmm0, dword [eax+0x44]
        mulss   xmm0, [f_milli]
        cmp     dl, 1
        jne     .on
        xorps   xmm1, xmm1
        subss   xmm1, xmm0
        movss   xmm0, xmm1
.on:    ret

; esi = four, edx = image, ecx = repeat's sprite -> eax = sprite
pattern_sprite:
        lea     eax, [esi*4+edx]
        imul    eax, [pat_copies]
        add     eax, ecx
        mov     eax, [sp_sprite+eax*4]
        ret

; xmm0 = a place across from the logo -> the same one within the repeat that
; has the logo in its middle. Changes xmm1.
pattern_wrap:
        movss   xmm1, [pat_rep]
        mulss   xmm1, [f_half]
.over:  comiss  xmm0, xmm1
        jb      .under
        subss   xmm0, [pat_rep]
        jmp     .over
.under: xorps   xmm2, xmm2
        subss   xmm2, xmm1
.more:  comiss  xmm0, xmm2
        jae     .done
        addss   xmm0, [pat_rep]
        jmp     .more
.done:  ret

; From fast_collide, once a frame. ebx = GameWorld, ebp = the time (ms).
; Preserves all registers.
pattern_step:
        pushad
        mov     eax, ebp
        sub     eax, [pat_last]
        jle     .out
        mov     [pat_last], ebp
        cmp     eax, 100
        jbe     .dt_ok
        mov     eax, 100
.dt_ok: cvtsi2ss xmm7, eax
        cvtsi2ss xmm6, dword [pat_low]
        xorps   xmm5, xmm5
        xor     esi, esi
.next:  movss   xmm0, [sp_vx+esi*4]
        mulss   xmm0, xmm7
        addss   xmm0, [sp_cx+esi*4]
        call    pattern_wrap
        movss   [sp_cx+esi*4], xmm0
        movss   xmm0, [sp_vy+esi*4]
        mulss   xmm0, xmm7
        addss   xmm0, [sp_cy+esi*4]
        comiss  xmm0, xmm5              ; it turns back at the top and bottom
        jbe     .turn                   ; of the scene, above and below the
        comiss  xmm0, xmm6              ; picture, as the original does
        jb      .y_ok
.turn:  maxss   xmm0, xmm5
        minss   xmm0, xmm6
        movss   xmm1, [sp_vy+esi*4]
        andps   xmm1, [f_abs]
        comiss  xmm0, xmm5
        jbe     .down
        xorps   xmm2, xmm2
        subss   xmm2, xmm1
        movss   xmm1, xmm2
.down:  movss   [sp_vy+esi*4], xmm1
.y_ok:  movss   [sp_cy+esi*4], xmm0
        inc     esi
        cmp     esi, [pat_n]
        jb      .next
        call    pattern_place
.out:   popad
        ret

; Puts every sprite of the pattern in its place. Changes all registers but
; ebx and esp.
pattern_place:
        xor     esi, esi
.four:  xor     edx, edx
.image: mov     [pat_image], edx
        movss   xmm0, [sp_cx+esi*4]     ; across: from the logo
        test    dl, 1
        jz      .across
        xorps   xmm1, xmm1
        subss   xmm1, xmm0
        movss   xmm0, xmm1
.across:
        addss   xmm0, [pat_mid]
        subss   xmm0, [pat_hw]
        movss   [pat_x], xmm0
        movss   xmm1, [sp_cy+esi*4]     ; down
        test    dl, 2
        jz      .downward
        cvtsi2ss xmm2, dword [pat_low]
        subss   xmm2, xmm1
        movss   xmm1, xmm2
.downward:
        movss   [pat_y], xmm1
        mov     eax, [pat_left]         ; the first repeat in the picture
        sub     eax, [pat_w]
        cvtsi2ss xmm1, eax
        subss   xmm1, xmm0
        divss   xmm1, [pat_rep]
        cvttss2si ebp, xmm1
        cvtsi2ss xmm2, ebp
        comiss  xmm2, xmm1
        jbe     .floor
        dec     ebp
.floor: inc     ebp
        mov     dword [pat_left_to_do], 0
.copy:  mov     eax, ebp                ; a repeat always has the same sprite
        cdq
        idiv    dword [pat_copies]
        mov     ecx, edx
        test    ecx, ecx
        jns     .which
        add     ecx, [pat_copies]
.which: mov     edx, [pat_image]
        call    pattern_sprite
        mov     edi, eax
        test    ecx, ecx
        jz      .first
        xor     ecx, ecx                ; and they all turn together
        call    pattern_sprite
        movsd   xmm0, [eax+0x20]
        movsd   [edi+0x20], xmm0
        mov     cl, [eax+0x28]
        mov     [edi+0x28], cl
        mov     ecx, [eax+0x0C]
        mov     [edi+0x0C], ecx
.first: cvtsi2ss xmm0, ebp
        mulss   xmm0, [pat_rep]
        addss   xmm0, [pat_x]
        cvtsi2ss xmm1, dword [pat_right]
        comiss  xmm0, xmm1
        jb      .shown
        xorps   xmm0, xmm0              ; not in the picture: out of the way
.shown: cvtss2sd xmm0, xmm0
        sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x4541F0                ; X :=
        cvtss2sd xmm0, [pat_y]
        sub     esp, 8
        movsd   [esp], xmm0
        mov     eax, edi
        call    0x454270                ; Y :=
        inc     ebp
        inc     dword [pat_left_to_do]
        mov     eax, [pat_left_to_do]
        cmp     eax, [pat_copies]
        jb      .copy
        mov     edx, [pat_image]
        inc     edx
        cmp     edx, 4
        jb      .image
        inc     esi
        cmp     esi, [pat_n]
        jb      .four
        ret

; Palette fades (0x453B60): before each step the original keeps asking
; DirectDraw whether the screen is in its vertical blank, in a tight loop (and
; every answer is also turned into an error-message string). Under the
; full-screen add-on that only burns CPU, and it held fades to about 40 frames
; a second. With "Lower CPU use" the step is applied at once; the frames are
; paced in hook_idle like any other, and the fade's length is clock-based, so
; it is unchanged.
hook_vbwait:
        cmp     byte [cpu_ready], 0
        jne     .ready
        call    cpu_setup
.ready: cmp     byte [low_cpu], 0
        jne     0x453B7F                ; skip the wait
        lea     edx, [esp+0x10]         ; replaced instructions
        mov     eax, [ebx+0x3438]
        jmp     0x453B6A

cpu_setup:
        pushad
        mov     byte [cpu_ready], 1
        call    resolve_all
        mov     byte [low_cpu], 1       ; always on (it was an option, "Lower CPU")
        push    1
        call    [p_timeBeginPeriod]     ; Sleep to the millisecond
        mov     ecx, [native_hz]        ; refresh rate
        cmp     ecx, 30
        jb      .def
        cmp     ecx, 500
        jbe     .rate
.def:   mov     ecx, 60
.rate:  lea     eax, [ecx+74]           ; frames: every Nth refresh, N chosen
        xor     edx, edx                ; so the rate is at most 75 a second
        mov     ebx, 75                 ; (60 Hz -> 60, 144 Hz -> 72,
        div     ebx                     ;  239 Hz -> 59.75)
        imul    eax, eax, 256000
        xor     edx, edx
        div     ecx
        mov     [period_fp], eax        ; frame time in 1/256 ms
.out:   popad
        ret

; =============================================================================
; Background choice. "Background" (REG_DWORD), as listed in Settings:
;   0 matching (each scene's own: original)   1 Christmas tree   2 ice
;   3 starry sky   4 red   5 black (as behind the holly)
; The four backgrounds are 256x256 tiles 0..3 of the TILES picture; a scene
; covers its background layer [+0x5C] with one of them (angels 0, penguins 1,
; stars 2, teddy bears 3, everyone together a random one, holly none).
; With a chosen background the scene switch lays the chosen tile (or none)
; and each scene skips its own tiling loop. The start-up logo scene keeps
; its own black background.
; =============================================================================

; Scene build, just before the per-scene switch (0x457584); esi = TLvl1.
hook_switch:
        mov     byte [bg_active], 0
        mov     dword [pat_world], 0
        cmp     byte [splash_active], 0
        jne     .splash                 ; the start-up logo: as it was
        call    load_background
        cmp     eax, 5
        jne     .chosen
        mov     eax, 5                  ; Random: any of the five, per scene
        call    0x402ABC                ; System.Random
.chosen:
        cmp     eax, -1
        je      .orig                   ; matching
        mov     byte [bg_active], 1
        cmp     eax, 4
        je      .orig                   ; black: no tiles
        call    build_tiles
        jmp     .orig

; The start-up logo is in the middle of its scene, with the holly mirrored
; around it. One picture across all displays: look at the scene from further
; over (its view, [scene+0x68]), so that middle is the main display's. The
; scene is twice the picture's size, so the view always stays inside it.
.splash:
        mov     eax, [esi+0x68]
        fild    dword [logo_dx]
        fsubr   qword [eax+0x54]
        sub     esp, 8
        fstp    qword [esp]
        call    0x455288                ; X :=
        mov     eax, [esi+0x68]
        fild    dword [logo_dy]
        fsubr   qword [eax+0x64]
        sub     esp, 8
        fstp    qword [esp]
        call    0x4552F4                ; Y :=
.orig:  mov     eax, [esi+0x10]         ; replaced instructions
        cmp     eax, 5
        jmp     0x45758A

; Start of each scene's tiling loop: skip it when a background was laid.
hook_tiles0:
        cmp     byte [bg_active], 0
        jne     0x458327
        mov     eax, [esi+0x5C]
        mov     eax, [eax+0x1C]
        jmp     0x45827E
hook_tiles1:
        cmp     byte [bg_active], 0
        jne     0x4585B6
        mov     eax, [esi+0x5C]
        mov     eax, [eax+0x1C]
        jmp     0x45850F
hook_tiles3:
        cmp     byte [bg_active], 0
        jne     0x458D22
        mov     eax, [esi+0x5C]
        mov     eax, [eax+0x1C]
        jmp     0x458C77
hook_tiles4:
        cmp     byte [bg_active], 0
        jne     0x459212
        mov     eax, [esi+0x5C]
        mov     eax, [eax+0x1C]
        jmp     0x459167
hook_tiles5:
        cmp     byte [bg_active], 0
        jne     0x45968E
        mov     eax, [esi+0x5C]
        mov     eax, [eax+0x1C]
        jmp     0x4595E3

; eax = tile 0..3, esi = TLvl1. Covers the background layer exactly as the
; scenes do: tiles at (i*256-128, j*256-128) for i <= width/256+1,
; j <= height/256+1.
build_tiles:
        pushad
        mov     edx, [tile_frame_hi+eax*4]
        mov     [t_frame_hi], edx
        mov     eax, [esi+0x5C]
        mov     ecx, [eax+0x1C]
        shr     ecx, 8
        add     ecx, 2
        mov     [t_ni], ecx
        mov     ecx, [eax+0x0C]
        shr     ecx, 8
        add     ecx, 2
        mov     [t_nj], ecx
        mov     dword [t_i], 0
.li:    mov     dword [t_j], 0
.lj:    mov     ecx, [esi+0x5C]         ; new sprite on the background layer
        mov     dl, 1
        mov     eax, [0x452504]
        call    0x454338
        mov     ebx, eax
        mov     dword [ebx+0x20], 0     ; frame (a double)
        mov     edx, [t_frame_hi]
        mov     [ebx+0x24], edx
        mov     edx, [esi+0x2C]         ; the TILES picture
        mov     eax, ebx
        call    0x45432C
        mov     eax, [t_i]
        call    tile_coord
        mov     eax, ebx
        call    0x4541F0                ; X
        mov     eax, [t_j]
        call    tile_coord
        mov     eax, ebx
        call    0x454270                ; Y
        xor     edx, edx
        mov     eax, ebx
        call    0x4544E4
        inc     dword [t_j]
        mov     eax, [t_j]
        cmp     eax, [t_nj]
        jb      .lj
        inc     dword [t_i]
        mov     eax, [t_i]
        cmp     eax, [t_ni]
        jb      .li
        popad
        ret

; eax = cell -> (cell*256-128) pushed as a double for the next call
tile_coord:
        shl     eax, 8
        sub     eax, 0x80
        mov     [t_tmp], eax
        fild    dword [t_tmp]
        pop     edx                     ; return address
        sub     esp, 8
        fstp    qword [esp]
        jmp     edx

; -> eax = tile 0..3, 4 for black, -1 for matching
load_background:
        cmp     byte [bg_loaded], 0
        jne     .have
        mov     edx, str_background
        call    read_dword
        cmp     eax, 6
        jbe     .ok
        xor     eax, eax
.ok:    dec     eax                     ; 0 -> -1, 1..5 -> 0..4, 6 -> 5 (random)
        mov     [bg_choice], eax
        mov     byte [bg_loaded], 1
.have:  mov     eax, [bg_choice]
        ret

; -> eax = "Background" setting 0..5 (anything else counts as 0)
read_background:
        mov     edx, str_background
        call    read_dword
        cmp     eax, 6
        jbe     .ok
        xor     eax, eax
.ok:    ret

; =============================================================================
; Multiple Displays, at the start of /S, before any window exists.
;   0  main display only: the original behaviour (full-screen on the main
;      display at the Display Mode chosen in Settings)
;   1  each display: this copy covers the main display and starts one more
;      copy of itself per other display (FF98_MONITOR = its monitor number,
;      FF98_PARENT = our process id)
;   2  one picture across all displays: a single window over the whole desktop
; With 1 or 2 every copy uses a borderless cnc-ddraw window exactly covering
; its area at native resolution, set through its own ini file in %TEMP%.
; With one display, 1 and 2 cover it at its native resolution (only 0 uses
; the Display Mode setting). If no display can be found, they behave like 0.
; All copies end together: the extra copies are in a job object that kills
; them when the main copy ends, and each side watches the other.
; =============================================================================
MAX_MON         equ 16
MAXP            equ 300

multi_setup:
        pushad
        call    read_multi
        test    eax, eax
        jz      .out
        mov     [multi_mode], eax
        call    resolve_all

        ; DPI awareness first, so that monitor rectangles are in real pixels
        ; (cnc-ddraw asks for the same per-monitor awareness when it loads).
        mov     eax, [p_SetProcessDpiAwarenessContext]
        test    eax, eax
        jz      .dpi_old
        push    -4                      ; DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2
        call    eax
        test    eax, eax
        jnz     .dpi_done
.dpi_old:
        mov     eax, [p_SetProcessDPIAware]
        test    eax, eax
        jz      .dpi_done
        call    eax
.dpi_done:
        mov     dword [mon_count], 0
        push    0
        push    enum_proc
        push    0
        push    0
        call    [p_EnumDisplayMonitors]
        cmp     dword [mon_count], 1
        jb      .single

        push    16
        push    env_buf
        push    str_env_monitor
        call    [p_GetEnvironmentVariableA]
        test    eax, eax
        jz      .main_copy

        ; ---- an extra copy, for one other display
        mov     byte [is_child], 1
        mov     esi, env_buf
        call    atoi
        cmp     eax, [mon_count]
        jae     .quit                   ; that display has gone
        mov     [my_index], eax
        call    use_monitor
        push    16
        push    env_buf
        push    str_env_parent
        call    [p_GetEnvironmentVariableA]
        mov     esi, env_buf
        call    atoi
        push    eax
        push    0
        push    0x100000                ; SYNCHRONIZE
        call    [p_OpenProcess]
        test    eax, eax
        jz      .configure
        mov     [parent_handle], eax
        push    0
        push    0
        push    0
        push    parent_watch
        push    0
        push    0
        call    [p_CreateThread]
        jmp     .configure

.main_copy:
        cmp     dword [multi_mode], 2
        je      .span
        call    find_primary
        mov     [my_index], eax
        call    use_monitor
        call    spawn_children
        jmp     .configure

.span:  mov     dword [my_index], 99
        push    76                      ; SM_XVIRTUALSCREEN
        call    [p_GetSystemMetrics]
        mov     [my_rect], eax
        push    77                      ; SM_YVIRTUALSCREEN
        call    [p_GetSystemMetrics]
        mov     [my_rect+4], eax
        push    78                      ; SM_CXVIRTUALSCREEN
        call    [p_GetSystemMetrics]
        add     eax, [my_rect]
        mov     [my_rect+8], eax
        push    79                      ; SM_CYVIRTUALSCREEN
        call    [p_GetSystemMetrics]
        add     eax, [my_rect+4]
        mov     [my_rect+12], eax
        call    find_primary            ; centre the logo on the main display
        shl     eax, 4
        mov     edx, [mon_rects+eax+8]  ; main display: left,top = 0,0, so
        sub     edx, [my_rect]          ; right,bottom = its width,height.
        sub     edx, [my_rect+8]        ; offset = main centre - picture
        sar     edx, 1                  ; centre = (W - L - R) / 2
        mov     [logo_dx], edx
        mov     edx, [mon_rects+eax+12]
        sub     edx, [my_rect+4]
        sub     edx, [my_rect+12]
        sar     edx, 1
        mov     [logo_dy], edx
        call    pattern_axis

.configure:
        mov     eax, [my_rect+8]
        sub     eax, [my_rect]
        mov     [my_w], eax
        mov     eax, [my_rect+12]
        sub     eax, [my_rect+4]
        mov     [my_h], eax
        call    write_cnc_ini
        jmp     .out
.single:
        mov     dword [multi_mode], 0
.out:
        popad
        ret
.quit:
        push    0
        call    [p_ExitProcess]

; The start-up logo's holly is mirrored around the middle of the main display
; and, with another display beside it, around that one's too. eax = 16 x the
; main display's number -> pat_d = the distance across between the two
; middles: the nearest one's, or 0 if none is beside it. Preserves all registers.
pattern_axis:
        pushad
        mov     esi, [mon_rects+eax]    ; left + right = twice its middle
        add     esi, [mon_rects+eax+8]
        mov     edi, [mon_rects+eax+8]
        sub     edi, [mon_rects+eax]    ; its width
        xor     ebx, ebx                ; nearest so far, doubled
        xor     ecx, ecx
.next:  cmp     ecx, [mon_count]
        jae     .done
        mov     edx, ecx
        inc     ecx
        shl     edx, 4
        cmp     edx, eax
        je      .next
        mov     ebp, [mon_rects+edx]
        add     ebp, [mon_rects+edx+8]
        sub     ebp, esi
        jns     .right
        neg     ebp
.right: cmp     ebp, edi                ; above or below, not beside
        jle     .next
        test    ebx, ebx
        jz      .take
        cmp     ebp, ebx
        jae     .next
.take:  mov     ebx, ebp
        jmp     .next
.done:  shr     ebx, 1
        mov     [pat_d], ebx
        popad
        ret

; EnumDisplayMonitors callback (hMonitor, hdc, lprcMonitor, dwData), stdcall
enum_proc:
        push    esi
        push    edi
        mov     eax, [mon_count]
        cmp     eax, MAX_MON
        jae     .done
        mov     esi, [esp+8+12]         ; lprcMonitor
        mov     edi, eax
        shl     edi, 4
        add     edi, mon_rects
        movsd
        movsd
        movsd
        movsd
        inc     dword [mon_count]
.done:  pop     edi
        pop     esi
        mov     eax, 1                  ; carry on
        ret     16

; -> eax = number of the main display (the one whose top-left is 0,0)
find_primary:
        xor     eax, eax
.l:     cmp     eax, [mon_count]
        jae     .none
        mov     edx, eax
        shl     edx, 4
        cmp     dword [mon_rects+edx], 0
        jne     .n
        cmp     dword [mon_rects+edx+4], 0
        je      .found
.n:     inc     eax
        jmp     .l
.none:  xor     eax, eax
.found: ret

; my_rect := mon_rects[my_index]
use_monitor:
        push    esi
        push    edi
        mov     esi, [my_index]
        shl     esi, 4
        add     esi, mon_rects
        mov     edi, my_rect
        movsd
        movsd
        movsd
        movsd
        pop     edi
        pop     esi
        ret

; Start one copy of this program per display other than my_index.
spawn_children:
        push    0
        push    0
        call    [p_CreateJobObjectA]
        mov     [job], eax
        test    eax, eax
        jz      .nojob
        mov     dword [job_info+16], 0x2000     ; JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
        push    112                             ; sizeof JOBOBJECT_EXTENDED_LIMIT_INFORMATION
        push    job_info
        push    9                               ; JobObjectExtendedLimitInformation
        push    eax
        call    [p_SetInformationJobObject]
.nojob:
        push    MAXP
        push    exe_path
        push    0
        call    [p_GetModuleFileNameA]
        call    [p_GetCurrentProcessId]
        push    eax
        push    fmt_d
        push    env_buf
        call    [p_wsprintfA]
        add     esp, 12
        push    env_buf
        push    str_env_parent
        call    [p_SetEnvironmentVariableA]
        push    exe_path
        push    fmt_cmd
        push    cmd_buf
        call    [p_wsprintfA]
        add     esp, 12

        xor     ebx, ebx
.loop:  cmp     ebx, [mon_count]
        jae     .done
        cmp     ebx, [my_index]
        je      .next
        push    ebx
        push    fmt_d
        push    env_buf
        call    [p_wsprintfA]
        add     esp, 12
        push    env_buf
        push    str_env_monitor
        call    [p_SetEnvironmentVariableA]
        mov     edi, startup_info
        mov     ecx, 17
        xor     eax, eax
        rep     stosd
        mov     dword [startup_info], 68        ; cb
        push    proc_info
        push    startup_info
        push    0                               ; current directory
        push    0                               ; environment: ours
        push    4                               ; CREATE_SUSPENDED
        push    0                               ; inherit handles
        push    0
        push    0
        push    cmd_buf
        push    exe_path
        call    [p_CreateProcessA]
        test    eax, eax
        jz      .next
        mov     eax, [job]
        test    eax, eax
        jz      .resume
        push    dword [proc_info]
        push    eax
        call    [p_AssignProcessToJobObject]
.resume:
        push    dword [proc_info+4]
        call    [p_ResumeThread]
        push    dword [proc_info+4]
        call    [p_CloseHandle]
        mov     eax, [child_count]
        mov     edx, [proc_info]
        mov     [child_handles+eax*4], edx
        inc     dword [child_count]
.next:  inc     ebx
        jmp     .loop
.done:
        push    0
        push    str_env_monitor
        call    [p_SetEnvironmentVariableA]     ; remove ours again
        push    0
        push    str_env_parent
        call    [p_SetEnvironmentVariableA]
        cmp     dword [child_count], 0
        je      .ret
        push    0
        push    0
        push    0
        push    children_watch
        push    0
        push    0
        call    [p_CreateThread]
.ret:   ret

; Threads: when any extra copy ends (the mouse moved or a key was pressed on
; its display), end this one too, which ends the rest through the job object.
; An extra copy ends when the main copy does.
children_watch:
        push    -1
        push    0
        push    child_handles
        push    dword [child_count]
        call    [p_WaitForMultipleObjects]
        push    0
        call    [p_ExitProcess]
parent_watch:
        push    -1
        push    dword [parent_handle]
        call    [p_WaitForSingleObject]
        push    0
        call    [p_ExitProcess]

; Write %TEMP%\FF98DD-<n>.ini: ddraw.ini from beside the .scr, changed to a
; borderless window exactly covering my_rect, and point cnc-ddraw at it.
write_cnc_ini:
        push    MAXP
        push    exe_path
        push    0
        call    [p_GetModuleFileNameA]
        mov     esi, exe_path
        mov     edi, base_ini
        mov     edx, edi
.cp:    lodsb
        stosb
        cmp     al, '\'
        jne     .nb
        mov     edx, edi                ; just after the last backslash
.nb:    test    al, al
        jnz     .cp
        mov     edi, edx
        mov     esi, str_ddraw_ini
.cp2:   lodsb
        stosb
        test    al, al
        jnz     .cp2

        push    tmp_dir
        push    MAXP
        call    [p_GetTempPathA]
        push    dword [my_index]
        push    tmp_dir
        push    fmt_ini
        push    tmp_ini
        call    [p_wsprintfA]
        add     esp, 16
        push    0                       ; overwrite
        push    tmp_ini
        push    base_ini
        call    [p_CopyFileA]

        mov     esi, ini_fixed          ; key/value pairs
.kv:    mov     eax, [esi]
        test    eax, eax
        jz      .ints
        push    tmp_ini
        push    dword [esi+4]
        push    eax
        push    str_ddraw
        call    [p_WritePrivateProfileStringA]
        add     esi, 8
        jmp     .kv
.ints:  mov     eax, [my_rect]
        mov     edx, str_posx
        call    write_ini_int
        mov     eax, [my_rect+4]
        mov     edx, str_posy
        call    write_ini_int
        mov     eax, [my_w]
        mov     edx, str_width
        call    write_ini_int
        mov     eax, [my_h]
        mov     edx, str_height
        call    write_ini_int
        push    tmp_ini
        push    str_env_cnc
        call    [p_SetEnvironmentVariableA]
        ret

; eax = value, edx = key name
write_ini_int:
        push    edx
        push    eax
        push    fmt_d
        push    num_buf
        call    [p_wsprintfA]
        add     esp, 12
        pop     edx
        push    tmp_ini
        push    num_buf
        push    edx
        push    str_ddraw
        call    [p_WritePrivateProfileStringA]
        ret

; esi = decimal string -> eax
atoi:   xor     eax, eax
.l:     movzx   edx, byte [esi]
        sub     edx, '0'
        cmp     edx, 9
        ja      .e
        imul    eax, eax, 10
        add     eax, edx
        inc     esi
        jmp     .l
.e:     ret

; Look up the Windows functions used above (they're not all imported).
resolve_all:
        push    esi
        mov     esi, api_table
.l:     mov     edx, [esi]
        test    edx, edx
        jz      .e
        push    dword [esi+4]
        push    edx
        call    [IAT_GetModuleHandleA]
        pop     ecx
        test    eax, eax
        jz      .s
        push    ecx
        push    eax
        call    [IAT_GetProcAddress]
.s:     mov     edx, [esi+8]
        mov     [edx], eax
        add     esi, 12
        jmp     .l
.e:     pop     esi
        ret

; =============================================================================
; DirectDrawCreate import thunk (0x44F210), stdcall (lpGUID, lplpDD, pUnkOuter).
; In saver mode call cnc-ddraw's DirectDrawCreate (loaded by load_cnc at the
; start of the /S branch); otherwise, or if it couldn't be loaded, Windows'.
; cnc-ddraw is written for games: when it loads it asks Windows to keep the
; display on and switches the screensaver off. Both are undone here, so the
; monitor can still go to sleep while the screensaver is running.
; =============================================================================
hook_ddcreate:
        cmp     byte [saver_mode], 0
        je      .system
        mov     eax, [cnc_proc]
        test    eax, eax
        jz      .system
        jmp     eax
.system:
        jmp     [IAT_DirectDrawCreate]

load_cnc:
        pushad
        push    0
        push    ssa_state
        push    0
        push    SPI_GETSCREENSAVEACTIVE
        call    [IAT_SystemParametersInfoA]
        push    str_cnc_dll
        call    [IAT_LoadLibraryA]
        test    eax, eax
        jz      .undo
        push    str_ddcreate
        push    eax
        call    [IAT_GetProcAddress]
        mov     [cnc_proc], eax
.undo:
        push    str_kernel32
        call    [IAT_GetModuleHandleA]
        push    str_stes
        push    eax
        call    [IAT_GetProcAddress]
        test    eax, eax
        jz      .spi
        push    ES_CONTINUOUS           ; clear ES_DISPLAY_REQUIRED
        call    eax
.spi:
        push    0
        push    0
        push    dword [ssa_state]       ; put the screensaver setting back
        push    SPI_SETSCREENSAVEACTIVE
        call    [IAT_SystemParametersInfoA]
        popad
        ret

; =============================================================================
; Helpers
; =============================================================================

; eax = owner component, edx = n -> eax = Components[ComponentCount - n]
component_from_end:
        mov     eax, [eax+F_Components]
        mov     ecx, [eax+F_ListCount]
        sub     ecx, edx
        mov     eax, [eax+F_ListItems]
        mov     eax, [eax+ecx*4]
        ret

; edx = value name -> eax = 1 if the value exists, is a REG_DWORD and is
; non-zero, else 0. Preserves ebx, esi, edi, ebp.
read_flag:
        call    read_dword
        neg     eax
        sbb     eax, eax
        neg     eax
        ret

; -> eax = "Multi Display" (0 main display only, 1 each display, 2 one picture
; across all displays); anything else counts as 0.
read_multi:
        mov     edx, str_multi
        call    read_dword
        cmp     eax, 2
        jbe     .ok
        xor     eax, eax
.ok:    ret

; edx = value name -> eax = the REG_DWORD's value, or 0 if it is missing or
; not a REG_DWORD. Preserves ebx, esi, edi, ebp.
read_dword:
        push    ebp
        mov     ebp, esp
        sub     esp, 16                 ; -4 hkey, -8 type, -12 data, -16 size
        push    esi
        mov     esi, edx
        xor     eax, eax
        mov     [ebp-4], eax
        mov     [ebp-8], eax
        mov     [ebp-12], eax
        mov     dword [ebp-16], 4
        lea     eax, [ebp-4]
        push    eax                     ; phkResult
        push    KEY_READ                ; samDesired
        push    0                       ; ulOptions
        push    key_path                ; lpSubKey
        push    HKEY_CURRENT_USER
        call    [IAT_RegOpenKeyExA]
        test    eax, eax
        jnz     .no
        lea     eax, [ebp-16]
        push    eax                     ; lpcbData
        lea     eax, [ebp-12]
        push    eax                     ; lpData
        lea     eax, [ebp-8]
        push    eax                     ; lpType
        push    0                       ; lpReserved
        push    esi                     ; lpValueName
        push    dword [ebp-4]           ; hKey
        call    [IAT_RegQueryValueExA]
        push    eax
        push    dword [ebp-4]
        call    [IAT_RegCloseKey]
        pop     eax
        test    eax, eax
        jnz     .no
        cmp     dword [ebp-8], REG_DWORD
        jne     .no
        mov     eax, [ebp-12]
        jmp     .out
.no:
        xor     eax, eax
        cmp     byte [rd_use_default], 0
        je      .out
        mov     eax, [rd_default]
.out:
        pop     esi
        mov     esp, ebp
        pop     ebp
        ret

; edx = value name, ecx = default -> eax = the REG_DWORD's value, or the
; default if it is missing or not a REG_DWORD.
read_dword_def:
        mov     [rd_default], ecx
        mov     byte [rd_use_default], 1
        call    read_dword
        mov     byte [rd_use_default], 0
        ret

; edx = value name, ecx = value. Writes a REG_DWORD (creating the key if
; needed). Preserves ebx, esi, edi, ebp.
write_flag:
        push    ebp
        mov     ebp, esp
        sub     esp, 8                  ; -4 hkey, -8 data
        push    esi
        mov     esi, edx
        mov     [ebp-8], ecx
        xor     eax, eax
        mov     [ebp-4], eax
        push    0                       ; lpdwDisposition
        lea     eax, [ebp-4]
        push    eax                     ; phkResult
        push    0                       ; lpSecurityAttributes
        push    KEY_WRITE               ; samDesired
        push    0                       ; dwOptions
        push    0                       ; lpClass
        push    0                       ; Reserved
        push    key_path                ; lpSubKey
        push    HKEY_CURRENT_USER
        call    [IAT_RegCreateKeyExA]
        test    eax, eax
        jnz     .out
        push    4                       ; cbData
        lea     eax, [ebp-8]
        push    eax                     ; lpData
        push    REG_DWORD               ; dwType
        push    0                       ; Reserved
        push    esi                     ; lpValueName
        push    dword [ebp-4]           ; hKey
        call    [IAT_RegSetValueExA]
        push    dword [ebp-4]
        call    [IAT_RegCloseKey]
.out:
        pop     esi
        mov     esp, ebp
        pop     ebp
        ret

; =============================================================================
; Data
; =============================================================================
key_path:           db 'Software\Zoo Software Solutions\Festive Fun 98\1.0', 0
str_skip_startup:   db 'Skip Startup Splash', 0
str_skip_settings:  db 'Skip Settings Splash', 0
str_cnc_dll:        db 'FF98DD.DLL', 0
str_ddcreate:       db 'DirectDrawCreate', 0
str_kernel32:       db 'kernel32.dll', 0
str_stes:           db 'SetThreadExecutionState', 0
str_multi:          db 'Multi Display', 0
str_scene:          db 'Scene', 0
str_chars:          db 'Characters', 0
str_together:       db 'Together', 0
str_amount:         db 'Amount', 0
str_wander:         db 'Wander', 0
str_spread:         db 'Spread', 0
str_holly_turn:     db 'Holly Turn', 0
mode_str:           times 24 db 0
str_background:     db 'Background', 0
str_volume:         db 'Music Volume', 0
str_native:         db 'Native Mode', 0
str_reg_width:      db 'Width', 0
str_reg_height:     db 'Height', 0
str_native_item:    db 'Native (automatic)', 0
str_change:         db 'Change', 0
str_mutex_preview:  db 'ff98 preview', 0
str_mutex_saver:    db 'ff98', 0
str_snow:           db 'Snow', 0
align 4
                    dd -1, 4            ; Delphi string constant header
str_none_label:     db 'None', 0
str_user32:         db 'user32.dll', 0
str_winmm:          db 'winmm.dll', 0
str_env_monitor:    db 'FF98_MONITOR', 0
str_env_parent:     db 'FF98_PARENT', 0
str_env_cnc:        db 'CNC_DDRAW_CONFIG_FILE', 0
str_ddraw_ini:      db 'ddraw.ini', 0
str_ddraw:          db 'ddraw', 0
str_posx:           db 'posX', 0
str_posy:           db 'posY', 0
str_width:          db 'width', 0
str_height:         db 'height', 0
str_true:           db 'true', 0
str_false:          db 'false', 0
str_zero:           db '0', 0
k_windowed:         db 'windowed', 0
k_fullscreen:       db 'fullscreen', 0
k_border:           db 'border', 0
k_center:           db 'center_window', 0
k_maintas:          db 'maintas', 0
k_boxing:           db 'boxing', 0
k_resizable:        db 'resizable', 0
k_singlecpu:        db 'singlecpu', 0
k_devmode:          db 'devmode', 0
fmt_d:              db '%d', 0
fmt_cmd:            db '"%s" /s', 0
fmt_ini:            db '%sFF98DD-%d.ini', 0
own_scene:          db 1, 3, 4, 5, 2  ; each character's own scene (mask bit order)
mix_picture:        db 0, 2, 3, 4, 1  ; its picture in the mixed scene
old_scene_chars:    db 31, 31, 1, 2, 4, 8, 16 ; the older "Scene" 0..6 as Characters
align 4
tile_frame_hi:      dd 0, 0x3FF00000, 0x40000000, 0x40080000   ; 0.0 1.0 2.0 3.0

align 4
ini_fixed:          ; settings for a borderless window at native resolution
        dd k_windowed, str_true
        dd k_fullscreen, str_false
        dd k_border, str_false
        dd k_center, str_zero
        dd k_maintas, str_false
        dd k_boxing, str_false
        dd k_resizable, str_false
        dd k_singlecpu, str_false       ; each copy on its own CPU core
        dd k_devmode, str_true          ; pass the mouse through: never trap it
        dd 0

api_table:
        dd str_user32, n_EnumDisplayMonitors, p_EnumDisplayMonitors
        dd str_user32, n_GetSystemMetrics, p_GetSystemMetrics
        dd str_user32, n_SetProcessDpiAwarenessContext, p_SetProcessDpiAwarenessContext
        dd str_user32, n_SetProcessDPIAware, p_SetProcessDPIAware
        dd str_user32, n_wsprintfA, p_wsprintfA
        dd str_user32, n_GetCursorPos, p_GetCursorPos
        dd str_user32, n_GetWindowLongA, p_GetWindowLongA
        dd str_user32, n_SetWindowLongA, p_SetWindowLongA
        dd str_user32, n_GetWindowTextA, p_GetWindowTextA
        dd str_user32, n_EnumDisplaySettingsA, p_EnumDisplaySettingsA
        dd str_user32, n_SendMessageA, p_SendMessageA
        dd str_winmm, n_timeGetTime, p_timeGetTime
        dd str_winmm, n_timeBeginPeriod, p_timeBeginPeriod
        dd str_winmm, n_waveOutSetVolume, p_waveOutSetVolume
        dd str_kernel32, n_GetEnvironmentVariableA, p_GetEnvironmentVariableA
        dd str_kernel32, n_SetEnvironmentVariableA, p_SetEnvironmentVariableA
        dd str_kernel32, n_CreateProcessA, p_CreateProcessA
        dd str_kernel32, n_CreateJobObjectA, p_CreateJobObjectA
        dd str_kernel32, n_SetInformationJobObject, p_SetInformationJobObject
        dd str_kernel32, n_AssignProcessToJobObject, p_AssignProcessToJobObject
        dd str_kernel32, n_ResumeThread, p_ResumeThread
        dd str_kernel32, n_CloseHandle, p_CloseHandle
        dd str_kernel32, n_OpenMutexA, p_OpenMutexA
        dd str_kernel32, n_Sleep, p_Sleep
        dd str_kernel32, n_CreateThread, p_CreateThread
        dd str_kernel32, n_WaitForMultipleObjects, p_WaitForMultipleObjects
        dd str_kernel32, n_WaitForSingleObject, p_WaitForSingleObject
        dd str_kernel32, n_OpenProcess, p_OpenProcess
        dd str_kernel32, n_ExitProcess, p_ExitProcess
        dd str_kernel32, n_GetCurrentProcessId, p_GetCurrentProcessId
        dd str_kernel32, n_GetTempPathA, p_GetTempPathA
        dd str_kernel32, n_CopyFileA, p_CopyFileA
        dd str_kernel32, n_WritePrivateProfileStringA, p_WritePrivateProfileStringA
        dd str_kernel32, n_GetModuleFileNameA, p_GetModuleFileNameA
        dd 0
n_EnumDisplayMonitors:          db 'EnumDisplayMonitors', 0
n_GetSystemMetrics:             db 'GetSystemMetrics', 0
n_SetProcessDpiAwarenessContext: db 'SetProcessDpiAwarenessContext', 0
n_SetProcessDPIAware:           db 'SetProcessDPIAware', 0
n_wsprintfA:                    db 'wsprintfA', 0
n_GetCursorPos:                 db 'GetCursorPos', 0
n_GetWindowLongA:              db 'GetWindowLongA', 0
n_SetWindowLongA:              db 'SetWindowLongA', 0
n_GetWindowTextA:              db 'GetWindowTextA', 0
n_EnumDisplaySettingsA:         db 'EnumDisplaySettingsA', 0
n_SendMessageA:                 db 'SendMessageA', 0
n_timeGetTime:                  db 'timeGetTime', 0
n_timeBeginPeriod:              db 'timeBeginPeriod', 0
n_waveOutSetVolume:             db 'waveOutSetVolume', 0
n_GetEnvironmentVariableA:      db 'GetEnvironmentVariableA', 0
n_SetEnvironmentVariableA:      db 'SetEnvironmentVariableA', 0
n_CreateProcessA:               db 'CreateProcessA', 0
n_CreateJobObjectA:             db 'CreateJobObjectA', 0
n_SetInformationJobObject:      db 'SetInformationJobObject', 0
n_AssignProcessToJobObject:     db 'AssignProcessToJobObject', 0
n_ResumeThread:                 db 'ResumeThread', 0
n_CloseHandle:                  db 'CloseHandle', 0
n_OpenMutexA:                   db 'OpenMutexA', 0
n_Sleep:                        db 'Sleep', 0
n_CreateThread:                 db 'CreateThread', 0
n_WaitForMultipleObjects:       db 'WaitForMultipleObjects', 0
n_WaitForSingleObject:          db 'WaitForSingleObject', 0
n_OpenProcess:                  db 'OpenProcess', 0
n_ExitProcess:                  db 'ExitProcess', 0
n_GetCurrentProcessId:          db 'GetCurrentProcessId', 0
n_GetTempPathA:                 db 'GetTempPathA', 0
n_CopyFileA:                    db 'CopyFileA', 0
n_WritePrivateProfileStringA:   db 'WritePrivateProfileStringA', 0
n_GetModuleFileNameA:           db 'GetModuleFileNameA', 0

; ---- variables (the section is writable) ------------------------------------
align 4
cnc_proc:           dd 0
char_mask:          dd 31
scene_count:        dd 0
scene_list:         times 6 dd 0
bg_choice:          dd -1
t_frame_hi:         dd 0
t_ni:               dd 0
t_nj:               dd 0
t_i:                dd 0
t_j:                dd 0
t_tmp:              dd 0
ssa_state:          dd 0
multi_mode:         dd 0
mon_count:          dd 0
my_index:           dd 0
my_w:               dd 0                ; 0 = use the Display Mode setting
my_h:               dd 0
logo_dx:            dd 0                ; main display's middle from the middle of
logo_dy:            dd 0                ; the picture (0 = original)
my_rect:            dd 0, 0, 0, 0       ; left, top, right, bottom
mon_rects:          times MAX_MON*4 dd 0
child_count:        dd 0
child_handles:      times MAX_MON dd 0
parent_handle:      dd 0
job:                dd 0
job_info:           times 112 db 0
startup_info:       times 68 db 0
proc_info:          dd 0, 0, 0, 0
p_EnumDisplayMonitors:          dd 0
p_GetSystemMetrics:             dd 0
p_SetProcessDpiAwarenessContext: dd 0
p_SetProcessDPIAware:           dd 0
p_wsprintfA:                    dd 0
p_GetCursorPos:                 dd 0
p_GetWindowLongA:               dd 0
p_SetWindowLongA:               dd 0
p_GetWindowTextA:               dd 0
p_EnumDisplaySettingsA:         dd 0
p_SendMessageA:                 dd 0
p_timeGetTime:                  dd 0
p_timeBeginPeriod:              dd 0
p_waveOutSetVolume:             dd 0
cur_start:                      dd 0, 0
cur_now:                        dd 0, 0
p_GetEnvironmentVariableA:      dd 0
p_SetEnvironmentVariableA:      dd 0
p_CreateProcessA:               dd 0
p_CreateJobObjectA:             dd 0
p_SetInformationJobObject:      dd 0
p_AssignProcessToJobObject:     dd 0
p_ResumeThread:                 dd 0
p_CloseHandle:                  dd 0
p_OpenMutexA:                  dd 0
p_Sleep:                   dd 0
p_CreateThread:                 dd 0
p_WaitForMultipleObjects:       dd 0
p_WaitForSingleObject:          dd 0
p_OpenProcess:                  dd 0
p_ExitProcess:                  dd 0
p_GetCurrentProcessId:          dd 0
p_GetTempPathA:                 dd 0
p_CopyFileA:                    dd 0
p_WritePrivateProfileStringA:   dd 0
p_GetModuleFileNameA:           dd 0
saver_mode:         db 0
splash_active:      db 0
splash_showing:     db 0                ; the scene on screen is the start-up logo
scene_locked:       db 0
scene_loaded:       db 0
bg_active:          db 0
rd_use_default:     db 0
align 4
rd_default:         dd 0
bg_loaded:          db 0
cpu_ready:          db 0
low_cpu:            db 0
amount_loaded:      db 0
wander_loaded:      db 0
wander_on:          db 0
spread_loaded:      db 0
spread_on:          db 0
sp_pending:         db 0
                    align 4
amount_pct:         dd 100
amount_k:           dd 1000
space_table:        dd 1600, 1350, 1150, 1000, 894, 816, 707
amount_table:       dd 40, 55, 75, 100, 125, 150, 200
align 4
f_half:             dd 0.5
f_one:              dd 1.0
f_milli:            dd 0.001
f_huge:             dd 1.0e30
f_away:             dd 1.0e9
align 16, db 0
f_abs:              dd 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF
pat_d:              dd 0                ; between the two displays' middles; 0 = one
pat_world:          dd 0
pat_last:           dd 0
pat_n:              dd 0
pat_copies:         dd 0
pat_listed:         dd 0
pat_w:              dd 0
pat_low:            dd 0
pat_left:           dd 0
pat_right:          dd 0
pat_image:          dd 0
pat_left_to_do:     dd 0
pat_hw:             dd 0.0
pat_mid:            dd 0.0
pat_rep:            dd 0.0
pat_x:              dd 0.0
pat_y:              dd 0.0
pat_frame:          dq 0.0, 0.0
pat_turn:           db 0
align 4, db 0
sp_world:           dd 0                ; the layer being kept even, or 0
sp_scene:           dd 0
sp_listed:          dd 0
sp_last:            dd 0
sp_n:               dd 0
sp_cursor:          dd 0
sp_tries:           dd 0
sp_tx:              dd 0
sp_ty:              dd 0
sp_bx:              dd 0
sp_by:              dd 0
sp_best:            dd 0.0
sp_dt:              dd 0.0
sp_w:               dd 0.0
sp_h:               dd 0.0
sp_reach:           dd 0.0
sp_push:            dd 0.0
period_fp:          dd 4267
next_due:           dd 0
frame_sig:          db 'FF98FRAMES', 0
frame_count:        dd 0
act_n:              dd 0
collide_count:      dd 0
native_w:           dd 0
native_h:           dd 0
native_hz:          dd 0
dm_buf:             times 160 db 0
is_child:           db 0
env_buf:            times 16 db 0
num_buf:            times 16 db 0
exe_path:           times MAXP db 0
base_ini:           times MAXP db 0
tmp_dir:            times MAXP db 0
tmp_ini:            times MAXP+32 db 0
cmd_buf:            times MAXP+16 db 0
act_idx:            times RECT_CAP dd 0
rect_cache:         times RECT_CAP*4 dd 0
sp_sprite:          times RECT_CAP dd 0
sp_cx:              times RECT_CAP dd 0
sp_cy:              times RECT_CAP dd 0
sp_hw:              times RECT_CAP dd 0
sp_hh:              times RECT_CAP dd 0
sp_vx:              times RECT_CAP dd 0
sp_vy:              times RECT_CAP dd 0
sp_frac:            times RECT_CAP dd 0
