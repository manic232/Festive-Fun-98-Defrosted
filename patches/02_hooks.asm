; Hooks into the new .ff98 section (patches/cave.asm) for the two
; "skip splash" options. Each block replaces the listed original bytes.

; TLvl1 constructor: "if not Preview then Scene := 2" -> hook_lvl
;   mov eax,[ebp-4] / mov dword [eax+0x10],2 / jmp 0x4566E1
;@ VA=0x4566B9 EXPECT=8B45FCC7401002000000EB1C
    jmp 0x57F000
    times 7 nop
;@ END

; TfrmConfigure.FormCreate: end of settings load -> hook_cfgcreate
;   xor eax,eax / pop edx / pop ecx / pop ecx
;@ VA=0x469D0D EXPECT=33C05A5959
    jmp 0x57F005
;@ END

; TfrmConfigure.btnOKClick: end of the "reveal options" branch -> hook_reveal
;   jmp 0x46A489
;@ VA=0x46A1AB EXPECT=E9D9020000
    jmp 0x57F00A
;@ END

; TfrmConfigure.btnOKClick: save branch, before Registry.CloseKey -> hook_save
;   mov eax,[ebp-8] / call TRegistry.CloseKey
;@ VA=0x46A45C EXPECT=8B45F8E8B8BAFEFF
    jmp 0x57F00F
    times 3 nop
;@ END
;@ VA=0x44F210 EXPECT=FF252CE74600
    jmp 0x57F014
    nop
;@ END
;@ VA=0x46AD8C EXPECT=6814AF46006A01
    jmp 0x57F019
    times 2 nop
;@ END
;@ VA=0x45CA19 EXPECT=8B45FC699048030000E8030000
    jmp 0x57F01E
    times 8 nop
;@ END
;@ VA=0x45CD3C EXPECT=558BEC8BC8
    jmp 0x57F023
;@ END
;@ VA=0x45CD80 EXPECT=0560030000
    jmp 0x57F028
;@ END
;@ VA=0x458B17 EXPECT=8B57648B521CD1EA
    jmp 0x57F02D
    times 3 nop
;@ END
;@ VA=0x458B46 EXPECT=8B57648B520CD1EA
    jmp 0x57F032
    times 3 nop
;@ END
;@ VA=0x4566C5 EXPECT=E83AC2FAFF
    jmp 0x57F037
;@ END
;@ VA=0x4575DF EXPECT=B806000000
    jmp 0x57F03C
;@ END
;@ VA=0x45D09C EXPECT=8B905C030000
    jmp 0x57F041
    nop
;@ END
;@ VA=0x458AF3 EXPECT=8B4F64B201A104254500
    jmp 0x57F046
    times 5 nop
;@ END
;@ VA=0x457584 EXPECT=8B461083F805
    jmp 0x57F04B
    nop
;@ END
;@ VA=0x458278 EXPECT=8B465C8B401C
    jmp 0x57F050
    nop
;@ END
;@ VA=0x458509 EXPECT=8B465C8B401C
    jmp 0x57F055
    nop
;@ END
;@ VA=0x458C71 EXPECT=8B465C8B401C
    jmp 0x57F05A
    nop
;@ END
;@ VA=0x459161 EXPECT=8B465C8B401C
    jmp 0x57F05F
    nop
;@ END
;@ VA=0x4595DD EXPECT=8B465C8B401C
    jmp 0x57F064
    nop
;@ END
;@ VA=0x46A2BA EXPECT=8B45FC8B8000030000E8D0ABFFFF0FBFC8
    jmp 0x57F069
    times 12 nop
;@ END
;@ VA=0x456EF6 EXPECT=6B50186483C232
    jmp 0x57F06E
    times 2 nop
;@ END
;@ VA=0x46A2F4 EXPECT=8B45FC8B80400300008B880C020000
    jmp 0x57F073
    times 10 nop
;@ END
;@ VA=0x46AB23 EXPECT=6814AF46006A01
    jmp 0x57F078
    times 2 nop
;@ END
; Screensaver: keep the "ff98" lock until the process has ended (Windows
; closes it then), instead of closing it before the forms and DirectDraw are
; released. A preview waits for this lock to disappear before it sets up.
;@ VA=0x46AE1C EXPECT=50E82AB4F9FF
    times 6 nop
;@ END
; Lower CPU use: pace frames in TfrmSaver.Idle
;@ VA=0x45CE46 EXPECT=C603005BC3
    jmp 0x57F07D
;@ END
; Faster GameWorld collision pass (same results; direct list reads)
;@ VA=0x4530F1 EXPECT=8B43148B70084E85F60F8EC6000000
    jmp 0x57F082
    times 10 nop
;@ END
;@ VA=0x458374 EXPECT=B805000000E83EA7FAFF
    call 0x57F087
    times 5 nop
;@ END
;@ VA=0x453B60 EXPECT=8D5424108B8338340000
    jmp 0x57F08C
    times 5 nop
;@ END
;@ VA=0x46AC7B EXPECT=A154C046008B00
    jmp 0x57F091
    times 2 nop
;@ END
;@ VA=0x4586B5 EXPECT=8B47048B6860C1ED02
    call 0x57F09B
    times 4 nop
;@ END
;@ VA=0x455115 EXPECT=80BB9800000000
    jmp 0x57F0A0
    times 2 nop
;@ END
;@ VA=0x457693 EXPECT=E844CBFFFF
    call 0x57F096
;@ END
;@ VA=0x4576D2 EXPECT=E8BDCAFFFF
    call 0x57F0A5
;@ END
;@ VA=0x457704 EXPECT=E8D3CAFFFF
    call 0x57F096
;@ END
;@ VA=0x457739 EXPECT=E89ECAFFFF
    call 0x57F096
;@ END
;@ VA=0x457769 EXPECT=E826CAFFFF
    call 0x57F0A5
;@ END
;@ VA=0x45779E EXPECT=E8F1C9FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457816 EXPECT=E8C1C9FFFF
    call 0x57F096
;@ END
;@ VA=0x457859 EXPECT=E836C9FFFF
    call 0x57F0A5
;@ END
;@ VA=0x4578B3 EXPECT=E824C9FFFF
    call 0x57F096
;@ END
;@ VA=0x457902 EXPECT=E8D5C8FFFF
    call 0x57F096
;@ END
;@ VA=0x457937 EXPECT=E8A0C8FFFF
    call 0x57F096
;@ END
;@ VA=0x457965 EXPECT=E82AC8FFFF
    call 0x57F0A5
;@ END
;@ VA=0x4579DE EXPECT=E8B1C7FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457A0E EXPECT=E8C9C7FFFF
    call 0x57F096
;@ END
;@ VA=0x457A51 EXPECT=E83EC7FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457A86 EXPECT=E809C7FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457ACB EXPECT=E80CC7FFFF
    call 0x57F096
;@ END
;@ VA=0x457B08 EXPECT=E887C6FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457B38 EXPECT=E89FC6FFFF
    call 0x57F096
;@ END
;@ VA=0x457B6D EXPECT=E86AC6FFFF
    call 0x57F096
;@ END
;@ VA=0x457B9B EXPECT=E8F4C5FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457BD0 EXPECT=E8BFC5FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457C08 EXPECT=E8CFC5FFFF
    call 0x57F096
;@ END
;@ VA=0x457C51 EXPECT=E83EC5FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457C9A EXPECT=E83DC5FFFF
    call 0x57F096
;@ END
;@ VA=0x457CD1 EXPECT=E806C5FFFF
    call 0x57F096
;@ END
;@ VA=0x457CFF EXPECT=E890C4FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457D39 EXPECT=E856C4FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457DBB EXPECT=E81CC4FFFF
    call 0x57F096
;@ END
;@ VA=0x457DF4 EXPECT=E89BC3FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457E2A EXPECT=E8ADC3FFFF
    call 0x57F096
;@ END
;@ VA=0x457E90 EXPECT=E847C3FFFF
    call 0x57F096
;@ END
;@ VA=0x457EC5 EXPECT=E812C3FFFF
    call 0x57F096
;@ END
;@ VA=0x457F00 EXPECT=E88FC2FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457F55 EXPECT=E83AC2FFFF
    call 0x57F0A5
;@ END
;@ VA=0x457FA9 EXPECT=E82EC2FFFF
    call 0x57F096
;@ END
;@ VA=0x457FD5 EXPECT=E8BAC1FFFF
    call 0x57F0A5
;@ END
;@ VA=0x45800A EXPECT=E885C1FFFF
    call 0x57F0A5
;@ END
;@ VA=0x458042 EXPECT=E895C1FFFF
    call 0x57F096
;@ END
;@ VA=0x458089 EXPECT=E806C1FFFF
    call 0x57F0A5
;@ END
;@ VA=0x4580D0 EXPECT=E807C1FFFF
    call 0x57F096
;@ END
;@ VA=0x458105 EXPECT=E8D2C0FFFF
    call 0x57F096
;@ END
;@ VA=0x458133 EXPECT=E85CC0FFFF
    call 0x57F0A5
;@ END
;@ VA=0x45816B EXPECT=E824C0FFFF
    call 0x57F0A5
;@ END
;@ VA=0x4584DB EXPECT=E864F1FFFF
    call 0x57F0AA
;@ END
;@ VA=0x458688 EXPECT=E8B7EFFFFF
    call 0x57F0AA
;@ END

; ---- Spread out evenly --------------------------------------------------------
; overlap check, first instructions: note the scene for laying out
;@ VA=0x457644 EXPECT=5356575581C46CFFFFFF
    jmp 0x57F0AF
;@ END
; teddy bear back at the top: high half of 0 - height
;@ VA=0x4598A0 EXPECT=33C089442408
    jmp 0x57F0B4
;@ END
; teddy bear back on: where along the edge
;@ VA=0x4598B8 EXPECT=33D28BC3E823ACFFFF
    jmp 0x57F0B9
;@ END
