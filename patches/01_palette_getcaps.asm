; TDirectDrawPalette: IDirectDrawPalette::GetCaps is not implemented by cnc-ddraw
; (returns DDERR_INVALIDOBJECT), which the Delphi DirectDraw wrapper turns into a
; fatal "GetCaps: Invalid Object" exception. If GetCaps fails, store the standard
; 256-colour palette caps (DDPCAPS_8BIT | DDPCAPS_ALLOW256) and clear the error
; instead of raising. With a DirectDraw that implements GetCaps nothing changes.
;   esi = &Caps, ebx = Self, [ebx+0x10] = last HRESULT, eax = FAILED(hr)
;@ VA=0x450154 EXPECT=85C074248D45FC8B4B0CBAA8014500E8DC3AFBFF8B4DFCB201A114F34400E87D8FFBFFE8F832FBFF
    test eax, eax
    jz   0x45017c
    mov  dword [esi], 0x44
    and  dword [ebx+0x10], 0
    jmp  0x45017c
;@ END
