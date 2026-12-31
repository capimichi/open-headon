
/* 00401000 FUN_00401000 undefined4 __stdcall FUN_00401000(float param_1, undefined4 param_2, undefined4 param_3, undefined4 param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_00401000(float param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4)

{
  float fVar1;
  float fVar2;
  float fVar3;
  float fVar4;
  char cVar5;
  byte bVar6;
  HWND hWnd;
  int *piVar7;
  BOOL BVar8;
  uint uVar9;
  uint uVar10;
  int iVar11;
  char *pcVar12;
  uint *puVar13;
  char *pcVar14;
  uint uVar15;
  int iVar16;
  int iVar17;
  float10 fVar18;
  float10 fVar19;
  float10 fVar20;
  float10 fVar21;
  longlong lVar22;
  longlong lVar23;
  float fVar24;
  undefined4 uVar25;
  int iVar26;
  undefined4 uVar27;
  int iVar28;
  float local_38;
  int local_30;
  tagMSG local_1c;
  
  hWnd = FindWindowA(s_HEAD_ON_00422300,s_HEAD_ON_00422300);
  if (hWnd != (HWND)0x0) {
    OpenIcon(hWnd);
    return 0;
  }
  DAT_004686e4 = (FILE *)FUN_004143d1(s_gameData_logFile_txt_004222e4,&DAT_004222fc);
  if ((((((DAT_004686e4 != (FILE *)0x0) &&
         (FUN_00414310(DAT_004686e4,(int *)0x0,4,0), DAT_004686e4 != (FILE *)0x0)) &&
        (FUN_004142de((int *)DAT_004686e4,(byte *)s_HEAD_ON_Version__s_RETAIL___s_004222a4),
        DAT_004686e4 != (FILE *)0x0)) &&
       ((FUN_004142de((int *)DAT_004686e4,&DAT_00422280), DAT_004686e4 != (FILE *)0x0 &&
        (FUN_004142de((int *)DAT_004686e4,(byte *)s_Homepage__http___headon_gnus_no_0042225c),
        DAT_004686e4 != (FILE *)0x0)))) &&
      (FUN_004142de((int *)DAT_004686e4,(byte *)s_Mirror_1__http___home_no_net_hea_00422234),
      DAT_004686e4 != (FILE *)0x0)) &&
     (FUN_004142de((int *)DAT_004686e4,(byte *)s_Mirror_2__http___baeverfj_home_o_00422200),
     DAT_004686e4 != (FILE *)0x0)) {
    FUN_004142de((int *)DAT_004686e4,(byte *)s_E_Mail__headon_start_no_004221e4);
  }
  DAT_00460984 = param_1;
  DAT_00460960 = param_4;
  DAT_0046096c = 0;
  DAT_00430504 = 0;
  FUN_00411fa0();
  FUN_00407e80();
  FUN_00412ba0();
  FUN_004037a0();
  iVar26 = DAT_00460988;
  iVar11 = DAT_0042990c;
  iVar16 = DAT_004220ac;
  iVar17 = DAT_004220a8;
  piVar7 = &DAT_00429968;
  do {
    piVar7[1] = iVar16;
    *piVar7 = iVar17;
    piVar7[-2] = 0;
    piVar7[-1] = 0;
    piVar7[2] = 0;
    piVar7[3] = 0;
    piVar7[6] = iVar11;
    piVar7[5] = iVar26;
    piVar7[4] = 8;
    piVar7 = piVar7 + 9;
  } while ((int)piVar7 < 0x429a88);
  FUN_00403850();
  FUN_0040b5b0(0,0,0);
  _DAT_0042204c = 0;
  do {
    while( true ) {
      while (BVar8 = PeekMessageA(&local_1c,(HWND)0x0,0,0,0), BVar8 != 0) {
        BVar8 = GetMessageA(&local_1c,(HWND)0x0,0,0);
        if (BVar8 == 0) {
          return local_1c.wParam;
        }
        TranslateMessage(&local_1c);
        DispatchMessageA(&local_1c);
      }
      if (DAT_00429908 != 0) break;
      WaitMessage();
    }
    if (DAT_00468744 != '\0') {
      FUN_00403960();
    }
    FUN_004038e0();
    FUN_00411b70();
    QueryPerformanceCounter((LARGE_INTEGER *)&DAT_0043cf68);
    uVar27 = DAT_0043cf6c;
    uVar25 = DAT_0043cf68;
    lVar22 = __ftol();
    iVar17 = DAT_0043b42c;
    DAT_00430500 = (int)lVar22;
    if (DAT_00430500 < 0xb) {
      DAT_00430500 = 10;
    }
    DAT_004299a8 = uVar25;
    DAT_004299ac = uVar27;
    _DAT_00422084 = _DAT_0042063c / (float)DAT_00430500;
    iVar16 = DAT_0043b42c + 1;
    _DAT_00422088 = _DAT_00422084 * _DAT_00420638;
    _DAT_0042208c = _DAT_00420648 - _DAT_00422084 * _DAT_00420634;
    if (0 < iVar16) {
      lVar22 = __ftol();
      puVar13 = &DAT_0043becc;
      do {
        uVar15 = *puVar13 - (int)lVar22;
        iVar16 = iVar16 + -1;
        *puVar13 = uVar15 & ((int)uVar15 < 0) - 1;
        puVar13 = puVar13 + 0x3c;
      } while (iVar16 != 0);
    }
    DAT_00422048 = 0;
    if ((DAT_00422090 != 4) || (iVar17 == 1)) {
      DAT_00422048 = 1;
    }
    FUN_00408400();
    if (DAT_00422098 == 0) {
      uVar15 = FUN_004142c0();
      uVar9 = FUN_004142c0();
      DAT_00422098 = uVar15 << 0x10 | uVar9;
    }
    _DAT_00422038 = _DAT_00422038 + _DAT_00422084;
    if (DAT_00422090 != 4) {
      uVar15 = FUN_004085f0();
      if (uVar15 == 0) {
        _DAT_00422038 = 110.0;
      }
      DAT_0043be3c = 0;
      DAT_0043bf2c = 0;
    }
    if (DAT_004688c4 != '\0') {
      DAT_00422090 = 99;
    }
    switch(DAT_00422090) {
    case 1:
      FUN_0040eff0();
      break;
    case 2:
      FUN_0040fd90();
      break;
    case 3:
      FUN_0040e180();
      break;
    case 4:
      FUN_0040b4b0();
      if (DAT_0043b42c == 2) {
        if (DAT_0043bfac < DAT_0043bebc) {
          DAT_0043bde0 = 0x3f933333;
          _DAT_0043bde4 = 0x3f800000;
        }
        if (DAT_0043bebc < DAT_0043bfac) {
          DAT_0043bde0 = 0x3f800000;
          _DAT_0043bde4 = 0x3f933333;
        }
        if (DAT_0043bebc == DAT_0043bfac) {
          DAT_0043bde0 = 0x3f800000;
          _DAT_0043bde4 = 0x3f800000;
        }
      }
      local_30 = 0;
      if (0 < DAT_0043b42c) {
        do {
          iVar17 = local_30 * 0xf0;
          (&DAT_0043be10)[local_30 * 0x3c] = (&DAT_0043be24)[local_30 * 0x3c];
          (&DAT_0043be18)[local_30 * 0x3c] = (&DAT_0043be2c)[local_30 * 0x3c];
          (&DAT_0043be14)[local_30 * 0x3c] = (&DAT_0043be28)[local_30 * 0x3c];
          if ((int)(&DAT_0043beb0)[local_30 * 0x3c] < 1) {
            FUN_00411d80(DAT_004687f0);
            if (DAT_00422047 != '\0') {
              (&DAT_0043beb8)[local_30 * 0x3c] =
                   (&DAT_0043beb8)[local_30 * 0x3c] - 1 &
                   ((int)((&DAT_0043beb8)[local_30 * 0x3c] - 1) < 1) - 1;
              (&DAT_0043bfac)[local_30 * -0x3c] = (&DAT_0043bfac)[local_30 * -0x3c] + 0xfa;
            }
            (&DAT_0043be3c)[local_30 * 0x3c] = 0x43340000;
            FUN_004095c0((&DAT_0043be1c)[local_30 * 0x3c],(&DAT_0043be20)[local_30 * 0x3c],
                         (float)(&DAT_0043be24)[local_30 * 0x3c],(&DAT_0043be28)[local_30 * 0x3c],
                         local_30);
            (&DAT_0043be2c)[local_30 * 0x3c] = 0x43340000;
            (&DAT_0043be18)[local_30 * 0x3c] = 0x43340000;
            (&DAT_0043be10)[local_30 * 0x3c] = 0;
            (&DAT_0043be14)[local_30 * 0x3c] = 0;
            (&DAT_0043be24)[local_30 * 0x3c] = 0;
            (&DAT_0043be28)[local_30 * 0x3c] = 0.0;
            (&DAT_0043be38)[local_30 * 0x3c] = 0;
            (&DAT_0043be48)[local_30 * 0x3c] = 0;
            (&DAT_0043beb0)[local_30 * 0x3c] = 0xffff;
            (&DAT_0043beb4)[local_30 * 0x3c] = 0xffff;
            (&DAT_0043bec0)[local_30 * 0x3c] = 0xffff;
            (&DAT_0043bec4)[local_30 * 0x3c] = 0xffff;
            FUN_004105c0(local_30);
            FUN_00411e20(DAT_004687f4);
          }
          if (10000 < (int)(&DAT_0043beb0)[local_30 * 0x3c]) {
            (&DAT_0043be48)[local_30 * 0x3c] = 0;
          }
          if (((int)(&DAT_0043beb0)[local_30 * 0x3c] < 10000) &&
             ((float)(&DAT_0043be48)[local_30 * 0x3c] == _DAT_0042062c)) {
            uVar15 = FUN_004086f0(0x3f);
            uVar9 = FUN_004086f0(0x3f);
            (&DAT_0043be48)[local_30 * 0x3c] = (float)(int)(uVar15 - uVar9);
            param_1 = (float)(uint)(_DAT_00420628 < (float)(int)(uVar15 - uVar9));
            if (ABS((double)(int)param_1) == _DAT_00420620) {
              (&DAT_0043be48)[local_30 * 0x3c] = 0x3f800000;
            }
            else {
              FUN_00411dd0(DAT_004687f4);
              iVar16 = 8;
              do {
                iVar28 = 0x10;
                iVar26 = 0x50;
                iVar11 = local_30;
                uVar15 = FUN_004086f0(7);
                fVar1 = (float)(&DAT_0043be44)[local_30 * 0x3c];
                fVar2 = (float)(&DAT_0043be20)[local_30 * 0x3c];
                uVar9 = FUN_004086f0(7);
                fVar24 = ((float)(int)uVar15 + fVar1 + fVar2) - (float)(int)uVar9;
                uVar15 = FUN_004086f0(7);
                fVar1 = (float)(&DAT_0043be40)[local_30 * 0x3c];
                fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
                uVar9 = FUN_004086f0(7);
                FUN_00408f10(((float)(int)uVar15 + fVar1 + fVar2) - (float)(int)uVar9,fVar24,iVar26,
                             iVar28,iVar11);
                iVar16 = iVar16 + -1;
              } while (iVar16 != 0);
              (&DAT_0043beb0)[local_30 * 0x3c] = 9999;
            }
          }
          if ((float)(&DAT_0043be3c)[local_30 * 0x3c] == _DAT_0042062c &&
              (&DAT_0043beb8)[local_30 * 0x3c] == 0) {
            FUN_0040b7d0();
            DAT_00422090 = 5;
            DAT_0043be3c = 0;
            DAT_0043bf2c = 0;
          }
          if (_DAT_0042062c < (float)(&DAT_0043be3c)[local_30 * 0x3c]) {
            (&DAT_0043be3c)[local_30 * 0x3c] =
                 (float)(&DAT_0043be3c)[local_30 * 0x3c] - _DAT_00422084;
          }
          if ((float)(&DAT_0043be3c)[local_30 * 0x3c] < _DAT_0042062c) {
            (&DAT_0043be3c)[local_30 * 0x3c] = 0;
          }
          if (((&DAT_0043bed0)[local_30 * 0x3c] != 0) && (uVar15 = FUN_004085f0(), uVar15 == 0)) {
            (&DAT_0043be30)[local_30 * 0x3c] = 0;
          }
          fVar18 = (float10)FUN_0040d3a0(local_30);
          if (fVar18 != (float10)_DAT_0042062c) {
            iVar16 = (&DAT_0043bed0)[local_30 * 0x3c];
            if (iVar16 == 0) {
              if ((&DAT_0043bee6)[iVar17] == '\0') {
                fVar18 = FUN_00408670((float)((float10)(float)(&DAT_0043be2c)[local_30 * 0x3c] -
                                             (float10)_DAT_00422084 * fVar18 *
                                             (float10)_DAT_00420610));
                (&DAT_0043be18)[local_30 * 0x3c] = (float)fVar18;
              }
            }
            else if (iVar16 == 1) {
              if (((float10)_DAT_00420618 <= fVar18) &&
                 ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
                  ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c))) {
                iVar16 = (&DAT_0043bed4)[local_30 * 0x3c];
                (&DAT_0043bed4)[local_30 * 0x3c] = iVar16 + 1;
                if (4 < iVar16 + 1) {
                  (&DAT_0043bed4)[local_30 * 0x3c] = 4;
                }
                (&DAT_0043be30)[local_30 * 0x3c] = 0x41800000;
              }
            }
            else if (((iVar16 == 2) && ((float10)_DAT_00420618 <= fVar18)) &&
                    ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
                     ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c))) {
              iVar16 = (&DAT_0043bed8)[local_30 * 0x3c];
              (&DAT_0043bed8)[local_30 * 0x3c] = iVar16 + 1;
              if (4 < iVar16 + 1) {
                (&DAT_0043bed8)[local_30 * 0x3c] = 4;
              }
              (&DAT_0043be30)[local_30 * 0x3c] = 0x41800000;
            }
          }
          fVar18 = (float10)FUN_0040d290(local_30);
          if (fVar18 != (float10)_DAT_0042062c) {
            iVar16 = (&DAT_0043bed0)[local_30 * 0x3c];
            if (iVar16 == 0) {
              if ((&DAT_0043bee6)[iVar17] == '\0') {
                fVar18 = FUN_00408670((float)((float10)_DAT_00422084 * fVar18 *
                                              (float10)_DAT_00420610 +
                                             (float10)(float)(&DAT_0043be2c)[local_30 * 0x3c]));
                (&DAT_0043be18)[local_30 * 0x3c] = (float)fVar18;
              }
            }
            else if (iVar16 == 1) {
              if (((float10)_DAT_00420618 <= fVar18) &&
                 ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
                  ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c))) {
                iVar16 = (&DAT_0043bed4)[local_30 * 0x3c];
                (&DAT_0043bed4)[local_30 * 0x3c] = iVar16 + -1;
                if (iVar16 + -1 < 1) {
                  (&DAT_0043bed4)[local_30 * 0x3c] = 1;
                }
                (&DAT_0043be30)[local_30 * 0x3c] = 0x41800000;
              }
            }
            else if (((iVar16 == 2) && ((float10)_DAT_00420618 <= fVar18)) &&
                    ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
                     ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c))) {
              iVar16 = (&DAT_0043bed8)[local_30 * 0x3c];
              (&DAT_0043bed8)[local_30 * 0x3c] = iVar16 + -1;
              if (iVar16 + -1 < 1) {
                (&DAT_0043bed8)[local_30 * 0x3c] = 1;
              }
              (&DAT_0043be30)[local_30 * 0x3c] = 0x41800000;
            }
          }
          fVar18 = (float10)FUN_0040d4b0(local_30);
          piVar7 = DAT_004687f4;
          param_1 = (float)fVar18;
          if ((float)_DAT_00420608 < ABS((float)(&DAT_0043be48)[local_30 * 0x3c])) {
            if (DAT_0046096c != 0) {
              iVar16 = *DAT_004687f4;
              lVar22 = __ftol();
              (**(code **)(iVar16 + 0x40))(piVar7,(int)lVar22);
            }
            param_1 = param_1 + (float)_DAT_004205f8;
            fVar18 = FUN_00408670((float)(&DAT_0043be48)[local_30 * 0x3c] * _DAT_004205f0 *
                                  _DAT_00422084 + (float)(&DAT_0043be18)[local_30 * 0x3c]);
            (&DAT_0043be18)[local_30 * 0x3c] = (float)fVar18;
            lVar22 = __ftol();
            (&DAT_0043beb0)[local_30 * 0x3c] = (&DAT_0043beb0)[local_30 * 0x3c] + (int)lVar22;
          }
          if ((param_1 == _DAT_0042062c) || ((&DAT_0043beb4)[local_30 * 0x3c] == 0)) {
            (&DAT_0046871c)[local_30] = 0;
          }
          else {
            lVar22 = __ftol();
            bVar6 = DAT_0046096c;
            iVar16 = (&DAT_0046871c)[local_30];
            (&DAT_0043beb4)[local_30 * 0x3c] = (int)lVar22;
            (&DAT_0043bed0)[local_30 * 0x3c] = 0;
            if ((iVar16 == 0 & bVar6) != 0) {
              __ftol();
              FUN_00411dd0((int *)(&DAT_004687bc)[local_30]);
              (&DAT_0046871c)[local_30] = 1;
            }
            if (DAT_0046096c != 0) {
              piVar7 = (int *)(&DAT_004687bc)[local_30];
              iVar16 = *piVar7;
              lVar22 = __ftol();
              (**(code **)(iVar16 + 0x3c))(piVar7,(int)lVar22);
            }
            fVar18 = FUN_0040b330();
            fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
            (&DAT_0043be10)[local_30 * 0x3c] =
                 (float)(fVar18 * (float10)_DAT_00422084 * (float10)param_1 * (float10)_DAT_004205cc
                        + (float10)(float)(&DAT_0043be24)[local_30 * 0x3c]);
            fVar18 = FUN_0040b330();
            fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205d0);
            (&DAT_0043be14)[local_30 * 0x3c] =
                 (float)(fVar18 * (float10)_DAT_00422084 * (float10)param_1 * (float10)_DAT_004205cc
                        + (float10)(&DAT_0043be28)[local_30 * 0x3c]);
            uVar15 = (uint)(_DAT_0042062c < param_1);
            FUN_004086f0(0xff);
            lVar22 = __ftol();
            fVar1 = (float)(int)lVar22;
            if (fVar1 < param_1 * _DAT_004205c4) {
              uVar15 = uVar15 + 2;
            }
            if (fVar1 < param_1 * _DAT_004205c0) {
              uVar15 = uVar15 + 2;
            }
            if (fVar1 < param_1 * _DAT_004205bc) {
              uVar15 = uVar15 + 3;
            }
            for (; uVar15 != 0; uVar15 = uVar15 - 1) {
              lVar22 = __ftol();
              iVar16 = FUN_0040b580((uint)lVar22);
              fVar18 = (float10)fsin((float10)(float)(&DAT_0043be2c)[local_30 * 0x3c] *
                                     (float10)_DAT_004205d0);
              fVar1 = (float)(fVar18 * (float10)(-6 - iVar16));
              fVar18 = (float10)fcos((float10)(float)(&DAT_0043be2c)[local_30 * 0x3c] *
                                     (float10)_DAT_004205d0);
              fVar2 = (float)(fVar18 * (float10)(-6 - iVar16));
              uVar9 = FUN_004086f0(0xff);
              uVar10 = FUN_004086f0(0xff);
              fVar18 = FUN_0040b330();
              fVar24 = (float)((float10)(int)(uVar9 - uVar10) * (float10)_DAT_004205cc + fVar18 +
                              (float10)_DAT_00420604);
              fVar3 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              fVar4 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              lVar22 = __ftol();
              iVar26 = (int)lVar22 * DAT_0043b428;
              lVar22 = __ftol();
              iVar11 = DAT_004686f8;
              iVar16 = DAT_004686f4;
              cVar5 = *(char *)((int)lVar22 + DAT_0043bddc + iVar26);
              if (cVar5 == '\0') {
                if (DAT_004686f8 < 0x5dc) {
                  uVar9 = FUN_004086f0(0x3f);
                  fVar3 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
                  uVar25 = (&DAT_0043be28)[local_30 * 0x3c];
                  (&DAT_00430518)[iVar11 * 7] = uVar9 + 0xc0;
                  uVar27 = (&DAT_0043be24)[local_30 * 0x3c];
                  (&DAT_00430508)[iVar11 * 7] = fVar1 + fVar3;
                  (&DAT_0043050c)[iVar11 * 7] = fVar2 + (float)(&DAT_0043be20)[local_30 * 0x3c];
                  fVar18 = (float10)fVar24 * (float10)_DAT_004205b0;
                  (&DAT_00430510)[iVar11 * 7] = uVar27;
                  (&DAT_00430514)[iVar11 * 7] = uVar25;
                  fVar19 = (float10)fsin(fVar18);
                  DAT_004686f8 = DAT_004686f8 + 1;
                  (&DAT_00430510)[iVar11 * 7] =
                       (float)(fVar19 * (float10)_DAT_00420610 +
                              (float10)(float)(&DAT_00430510)[iVar11 * 7]);
                  fVar18 = (float10)fcos(fVar18);
                  (&DAT_00430514)[iVar11 * 7] =
                       (float)(fVar18 * (float10)_DAT_00420610 +
                              (float10)(float)(&DAT_00430514)[iVar11 * 7]);
                  (&DAT_0043051c)[iVar11 * 7] = 0;
                  (&DAT_00430520)[iVar11 * 7] = 0;
                }
              }
              else if ((cVar5 == '\x01') && (DAT_004686f4 < 0x5dc)) {
                fVar18 = (float10)fVar24 * (float10)_DAT_004205b0;
                fVar19 = (float10)fsin(fVar18);
                (&DAT_0043cf78)[DAT_004686f4 * 5] = fVar1 + fVar4;
                (&DAT_0043cf7c)[DAT_004686f4 * 5] = fVar2 + fVar3;
                (&DAT_0043cf80)[DAT_004686f4 * 5] = (&DAT_0043be24)[local_30 * 0x3c];
                (&DAT_0043cf84)[DAT_004686f4 * 5] = (&DAT_0043be28)[local_30 * 0x3c];
                iVar11 = DAT_004686f4 * 5;
                iVar26 = DAT_004686f4 * 5;
                DAT_004686f4 = DAT_004686f4 + 1;
                (&DAT_0043cf80)[iVar26] =
                     (float)(fVar19 * (float10)_DAT_00420610 +
                            (float10)(float)(&DAT_0043cf80)[iVar11]);
                fVar18 = (float10)fcos(fVar18);
                (&DAT_0043cf84)[iVar16 * 5] =
                     (float)(fVar18 * (float10)_DAT_00420610 +
                            (float10)(float)(&DAT_0043cf84)[iVar16 * 5]);
                (&DAT_0043cf80)[iVar16 * 5] = (float)(&DAT_0043cf80)[iVar16 * 5] * _DAT_004205a8;
                (&DAT_0043cf84)[iVar16 * 5] = (float)(&DAT_0043cf84)[iVar16 * 5] * _DAT_004205a8;
                (&DAT_0043cf88)[iVar16 * 5] = 0;
              }
            }
          }
          fVar18 = (float10)FUN_0040d5c0(local_30);
          if ((fVar18 != (float10)_DAT_0042062c) &&
             ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
              ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c) &&
              (&DAT_0043bec0)[local_30 * 0x3c] != 0)) {
            switch((&DAT_0043bed4)[local_30 * 0x3c]) {
            case 1:
              FUN_00411d80(DAT_004687c4);
              (&DAT_004609a0)[DAT_004686f0 * 5] = local_30;
              fVar18 = FUN_0040b330();
              fVar19 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar19 = fVar19 * (float10)_DAT_00420628;
              fVar18 = FUN_0040b330();
              fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205d0);
              fVar18 = fVar18 * (float10)_DAT_00420628;
              break;
            case 2:
              FUN_00411d80(DAT_004687c4);
              cVar5 = (&DAT_0043bee5)[iVar17];
              (&DAT_004609a0)[DAT_004686f0 * 5] = local_30;
              (&DAT_0043bee5)[iVar17] = cVar5 == '\0';
              fVar18 = FUN_0040b330();
              fVar19 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar19 = fVar19 * (float10)_DAT_004205a4;
              fVar18 = FUN_0040b330();
              fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205d0);
              fVar18 = fVar18 * (float10)_DAT_004205a4;
              break;
            case 3:
              FUN_00411d80(DAT_004687c4);
              (&DAT_004609a0)[DAT_004686f0 * 5] = local_30;
              fVar18 = FUN_0040b330();
              fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar18 = (float10)_DAT_004205a0;
              fVar19 = FUN_0040b330();
              fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
              fVar19 = (float10)_DAT_004205a0;
              fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              lVar22 = __ftol();
              iVar16 = (int)lVar22 * DAT_0043b428;
              lVar22 = __ftol();
              if (*(char *)((int)lVar22 + DAT_0043bddc + iVar16) == '\x01') {
                FUN_00409820((float)(fVar20 * fVar18) + fVar2,
                             (float)(fVar21 * fVar19 + (float10)fVar1),1,0x13);
              }
              iVar16 = DAT_004686f0;
              uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
              (&DAT_00460990)[DAT_004686f0 * 5] =
                   (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
              (&DAT_00460994)[iVar16 * 5] =
                   (float)(fVar21 * fVar19) + (float)(&DAT_0043be20)[local_30 * 0x3c];
              (&DAT_00460998)[iVar16 * 5] = uVar25;
              (&DAT_0046099c)[iVar16 * 5] = (&DAT_0043be28)[local_30 * 0x3c];
              fVar18 = FUN_0040b330();
              iVar11 = DAT_004686f0;
              fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205b0);
              (&DAT_00460998)[iVar16 * 5] =
                   (float)(fVar18 * (float10)_DAT_0042059c +
                          (float10)(float)(&DAT_00460998)[iVar16 * 5]);
              fVar18 = FUN_0040b330();
              iVar16 = DAT_004686f0;
              fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205b0);
              (&DAT_0046099c)[iVar11 * 5] =
                   (float)(fVar18 * (float10)_DAT_0042059c +
                          (float10)(float)(&DAT_0046099c)[iVar11 * 5]);
              if (iVar16 < 0x5dc) {
                iVar16 = iVar16 + 1;
                DAT_004686f0 = iVar16;
              }
              (&DAT_004609a0)[iVar16 * 5] = local_30;
              fVar18 = FUN_0040b330();
              fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar18 = (float10)_DAT_004205a4;
              fVar19 = FUN_0040b330();
              fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
              fVar19 = (float10)_DAT_004205a4;
              fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              lVar22 = __ftol();
              iVar16 = (int)lVar22 * DAT_0043b428;
              lVar22 = __ftol();
              if (*(char *)((int)lVar22 + DAT_0043bddc + iVar16) == '\x01') {
                FUN_00409820((float)(fVar20 * fVar18) + fVar2,
                             (float)(fVar21 * fVar19 + (float10)fVar1),1,0x13);
              }
              iVar16 = DAT_004686f0;
              uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
              (&DAT_00460990)[DAT_004686f0 * 5] =
                   (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
              (&DAT_00460994)[iVar16 * 5] =
                   (float)(fVar21 * fVar19) + (float)(&DAT_0043be20)[local_30 * 0x3c];
              (&DAT_00460998)[iVar16 * 5] = uVar25;
              (&DAT_0046099c)[iVar16 * 5] = (&DAT_0043be28)[local_30 * 0x3c];
              fVar18 = FUN_0040b330();
              iVar11 = DAT_004686f0;
              fVar18 = (float10)fsin((fVar18 - (float10)_DAT_00420610) * (float10)_DAT_004205b0);
              (&DAT_00460998)[iVar16 * 5] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_00460998)[iVar16 * 5]);
              fVar18 = FUN_0040b330();
              iVar16 = DAT_004686f0;
              fVar18 = (float10)fcos((fVar18 - (float10)_DAT_00420610) * (float10)_DAT_004205b0);
              (&DAT_0046099c)[iVar11 * 5] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_0046099c)[iVar11 * 5]);
              if (iVar16 < 0x5dc) {
                iVar16 = iVar16 + 1;
                DAT_004686f0 = iVar16;
              }
              (&DAT_004609a0)[iVar16 * 5] = local_30;
              fVar18 = FUN_0040b330();
              fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar18 = (float10)_DAT_004205a4;
              fVar19 = FUN_0040b330();
              fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
              fVar19 = (float10)_DAT_004205a4;
              fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              lVar22 = __ftol();
              iVar16 = (int)lVar22 * DAT_0043b428;
              lVar22 = __ftol();
              if (*(char *)((int)lVar22 + DAT_0043bddc + iVar16) == '\x01') {
                FUN_00409820((float)(fVar20 * fVar18) + fVar2,
                             (float)(fVar21 * fVar19 + (float10)fVar1),1,0x13);
              }
              iVar16 = DAT_004686f0;
              uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
              (&DAT_00460990)[DAT_004686f0 * 5] =
                   (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
              (&DAT_00460994)[iVar16 * 5] =
                   (float)(fVar21 * fVar19) + (float)(&DAT_0043be20)[local_30 * 0x3c];
              (&DAT_00460998)[iVar16 * 5] = uVar25;
              (&DAT_0046099c)[iVar16 * 5] = (&DAT_0043be28)[local_30 * 0x3c];
              fVar18 = FUN_0040b330();
              iVar11 = DAT_004686f0;
              fVar18 = (float10)fsin((fVar18 + (float10)_DAT_00420610) * (float10)_DAT_004205b0);
              (&DAT_00460998)[iVar16 * 5] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_00460998)[iVar16 * 5]);
              fVar18 = FUN_0040b330();
              iVar16 = DAT_004686f0;
              fVar18 = (float10)fcos((fVar18 + (float10)_DAT_00420610) * (float10)_DAT_004205b0);
              (&DAT_0046099c)[iVar11 * 5] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_0046099c)[iVar11 * 5]);
              if (iVar16 < 0x5dc) {
                DAT_004686f0 = iVar16 + 1;
              }
              (&DAT_0043be30)[local_30 * 0x3c] = 0x41400000;
              uVar15 = (&DAT_0043bec0)[local_30 * 0x3c] - 900 &
                       ((int)((&DAT_0043bec0)[local_30 * 0x3c] - 900) < 1) - 1;
              goto LAB_004026a1;
            case 4:
              FUN_00411d80(DAT_004687c4);
              (&DAT_004609a0)[DAT_004686f0 * 5] = local_30;
              fVar18 = FUN_0040b330();
              fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar18 = (float10)_DAT_00420628;
              fVar19 = FUN_0040b330();
              fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
              fVar19 = (float10)_DAT_00420628;
              fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              lVar22 = __ftol();
              iVar16 = (int)lVar22 * DAT_0043b428;
              lVar22 = __ftol();
              if (*(char *)((int)lVar22 + DAT_0043bddc + iVar16) == '\x01') {
                FUN_00409820((float)(fVar20 * fVar18) + fVar2,
                             (float)(fVar21 * fVar19 + (float10)fVar1),1,0x13);
              }
              iVar16 = DAT_004686f0;
              uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
              uVar27 = (&DAT_0043be28)[local_30 * 0x3c];
              (&DAT_00460990)[DAT_004686f0 * 5] =
                   (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
              (&DAT_00460994)[iVar16 * 5] =
                   (float)(fVar21 * fVar19) + (float)(&DAT_0043be20)[local_30 * 0x3c];
              (&DAT_00460998)[iVar16 * 5] = uVar25;
              (&DAT_0046099c)[iVar16 * 5] = uVar27;
              uVar15 = FUN_004086f0(0xff);
              uVar9 = FUN_004086f0(0xff);
              iVar16 = DAT_004686f0;
              fVar18 = (float10)(int)(uVar15 - uVar9) * (float10)_DAT_00420594 +
                       (float10)(float)(&DAT_0043be2c)[local_30 * 0x3c];
              if (fVar18 < (float10)_DAT_0042062c) {
                fVar18 = fVar18 + (float10)_DAT_00420590;
              }
              fVar19 = (float10)_DAT_004205b0;
              fVar20 = (float10)fsin(fVar18 * fVar19);
              (&DAT_00460998)[DAT_004686f0 * 5] =
                   (float)(fVar20 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_00460998)[DAT_004686f0 * 5]);
              fVar18 = (float10)fcos(fVar18 * fVar19);
              (&DAT_0046099c)[iVar16 * 5] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_0046099c)[iVar16 * 5]);
              if (iVar16 < 0x5dc) {
                DAT_004686f0 = iVar16 + 1;
              }
              uVar15 = (&DAT_0043bec0)[local_30 * 0x3c] - 300 &
                       ((int)((&DAT_0043bec0)[local_30 * 0x3c] - 300) < 1) - 1;
              goto LAB_00402697;
            default:
              goto switchD_00401e72_default;
            }
            local_38 = (float)fVar19;
            fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
            fVar2 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
            lVar22 = __ftol();
            iVar16 = (int)lVar22 * DAT_0043b428;
            lVar22 = __ftol();
            if (*(char *)((int)lVar22 + DAT_0043bddc + iVar16) == '\x01') {
              FUN_00409820(local_38 + fVar2,(float)(fVar18 + (float10)fVar1),1,0x13);
            }
            iVar16 = DAT_004686f0;
            uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
            (&DAT_00460990)[DAT_004686f0 * 5] = local_38 + (float)(&DAT_0043be1c)[local_30 * 0x3c];
            (&DAT_00460994)[iVar16 * 5] = (float)fVar18 + (float)(&DAT_0043be20)[local_30 * 0x3c];
            (&DAT_00460998)[iVar16 * 5] = uVar25;
            (&DAT_0046099c)[iVar16 * 5] = (&DAT_0043be28)[local_30 * 0x3c];
            fVar18 = FUN_0040b330();
            iVar11 = DAT_004686f0;
            fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205b0);
            (&DAT_00460998)[iVar16 * 5] =
                 (float)(fVar18 * (float10)_DAT_004205b8 +
                        (float10)(float)(&DAT_00460998)[iVar16 * 5]);
            fVar18 = FUN_0040b330();
            iVar16 = DAT_004686f0;
            fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205b0);
            (&DAT_0046099c)[iVar11 * 5] =
                 (float)(fVar18 * (float10)_DAT_004205b8 +
                        (float10)(float)(&DAT_0046099c)[iVar11 * 5]);
            if (iVar16 < 0x5dc) {
              DAT_004686f0 = iVar16 + 1;
            }
            uVar15 = (&DAT_0043bec0)[local_30 * 0x3c] - 300 &
                     ((int)((&DAT_0043bec0)[local_30 * 0x3c] - 300) < 1) - 1;
LAB_00402697:
            (&DAT_0043be30)[local_30 * 0x3c] = 0x40800000;
LAB_004026a1:
            (&DAT_0043bec0)[local_30 * 0x3c] = uVar15;
          }
switchD_00401e72_default:
          if ((&DAT_0043bee6)[iVar17] == '\0') {
            (&DAT_0043bed0)[local_30 * 0x3c] = 0;
          }
          fVar18 = (float10)FUN_0040d6b0(local_30);
          piVar7 = DAT_004687d0;
          if ((fVar18 == (float10)_DAT_0042062c) ||
             (param_1 = 1.4013e-45, (&DAT_0043bee4)[iVar17] != '\0')) {
            param_1 = 0.0;
          }
          if ((float)(int)param_1 == _DAT_0042062c) goto switchD_00402790_default;
          if ((float)(&DAT_0043be3c)[local_30 * 0x3c] != _DAT_0042062c) {
            (&DAT_0043be3c)[local_30 * 0x3c] = 0;
            goto LAB_00402b4a;
          }
          if ((&DAT_0043bee6)[iVar17] == '\x01') {
            if ((float)(&DAT_0043be30)[local_30 * 0x3c] < _DAT_0042062c !=
                ((float)(&DAT_0043be30)[local_30 * 0x3c] == _DAT_0042062c)) {
              FUN_00411d80(DAT_00468804);
              iVar17 = (&DAT_0043bed0)[local_30 * 0x3c];
              (&DAT_0043bed0)[local_30 * 0x3c] = iVar17 + 1;
              if (2 < iVar17 + 1) {
                (&DAT_0043bed0)[local_30 * 0x3c] = 0;
              }
              (&DAT_0043be30)[local_30 * 0x3c] = 0x41c00000;
            }
            goto switchD_00402790_default;
          }
          if ((float)(&DAT_0043be34)[local_30 * 0x3c] < _DAT_0042062c ==
              ((float)(&DAT_0043be34)[local_30 * 0x3c] == _DAT_0042062c))
          goto switchD_00402790_default;
          switch((&DAT_0043bed8)[local_30 * 0x3c]) {
          case 1:
            iVar16 = (&DAT_0043bec4)[local_30 * 0x3c];
            piVar7 = DAT_004687c8;
            goto joined_r0x0040292b;
          case 2:
            if ((int)(&DAT_0043bec4)[local_30 * 0x3c] < 0x3333) break;
            (&DAT_0043bee4)[iVar17] = 1;
            FUN_00411d80(piVar7);
            iVar17 = DAT_004686ec;
            (&DAT_00453d4c)[DAT_004686ec * 7] = 9;
            (&DAT_00453d48)[iVar17 * 7] = 0;
            (&DAT_00453d50)[iVar17 * 7] = local_30;
            fVar18 = FUN_0040b330();
            fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
            fVar18 = (float10)_DAT_00420628;
            fVar19 = FUN_0040b330();
            iVar17 = DAT_004686ec;
            uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
            fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
            fVar19 = (float10)_DAT_00420628;
            (&DAT_00453d38)[DAT_004686ec * 7] =
                 (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
            (&DAT_00453d3c)[iVar17 * 7] =
                 (float)(fVar21 * fVar19 + (float10)(float)(&DAT_0043be20)[local_30 * 0x3c]);
            (&DAT_00453d40)[iVar17 * 7] = uVar25;
            (&DAT_00453d44)[iVar17 * 7] = (&DAT_0043be28)[local_30 * 0x3c];
            fVar18 = FUN_0040b330();
            iVar16 = DAT_004686ec;
            fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205b0);
            (&DAT_00453d40)[iVar17 * 7] =
                 (float)(fVar18 * (float10)_DAT_00420610 +
                        (float10)(float)(&DAT_00453d40)[iVar17 * 7]);
            fVar18 = FUN_0040b330();
            iVar17 = DAT_004686ec;
            fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205b0);
            (&DAT_00453d44)[iVar16 * 7] =
                 (float)(fVar18 * (float10)_DAT_00420610 +
                        (float10)(float)(&DAT_00453d44)[iVar16 * 7]);
            if (iVar17 < 0x5dc) {
              DAT_004686ec = iVar17 + 1;
              (&DAT_0043bec4)[local_30 * 0x3c] =
                   (&DAT_0043bec4)[local_30 * 0x3c] - 0x3333 &
                   ((int)((&DAT_0043bec4)[local_30 * 0x3c] - 0x3333) < 1) - 1;
              goto LAB_00402b4a;
            }
            goto LAB_00402a6a;
          case 3:
            iVar16 = (&DAT_0043bec4)[local_30 * 0x3c];
            piVar7 = DAT_004687e0;
joined_r0x0040292b:
            if (0x3332 < iVar16) {
              FUN_00411d80(piVar7);
              iVar16 = DAT_004686ec;
              (&DAT_0043bee4)[iVar17] = 1;
              (&DAT_00453d4c)[iVar16 * 7] = 9;
              (&DAT_00453d48)[iVar16 * 7] = 0xff;
              (&DAT_00453d50)[iVar16 * 7] = local_30;
              fVar18 = FUN_0040b330();
              fVar20 = (float10)fsin(fVar18 * (float10)_DAT_004205d0);
              fVar18 = (float10)_DAT_00420628;
              fVar19 = FUN_0040b330();
              iVar17 = DAT_004686ec;
              uVar25 = (&DAT_0043be24)[local_30 * 0x3c];
              fVar21 = (float10)fcos(fVar19 * (float10)_DAT_004205d0);
              fVar19 = (float10)_DAT_00420628;
              (&DAT_00453d38)[DAT_004686ec * 7] =
                   (float)(fVar20 * fVar18) + (float)(&DAT_0043be1c)[local_30 * 0x3c];
              (&DAT_00453d3c)[iVar17 * 7] =
                   (float)(fVar21 * fVar19 + (float10)(float)(&DAT_0043be20)[local_30 * 0x3c]);
              (&DAT_00453d40)[iVar17 * 7] = uVar25;
              (&DAT_00453d44)[iVar17 * 7] = (&DAT_0043be28)[local_30 * 0x3c];
              fVar18 = FUN_0040b330();
              iVar16 = DAT_004686ec;
              fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205b0);
              (&DAT_00453d40)[iVar17 * 7] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_00453d40)[iVar17 * 7]);
              fVar18 = FUN_0040b330();
              iVar17 = DAT_004686ec;
              fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205b0);
              (&DAT_00453d44)[iVar16 * 7] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_00453d44)[iVar16 * 7]);
              if (iVar17 < 0x5dc) {
                DAT_004686ec = iVar17 + 1;
              }
LAB_00402a6a:
              (&DAT_0043bec4)[local_30 * 0x3c] =
                   (&DAT_0043bec4)[local_30 * 0x3c] - 0x3333 &
                   ((int)((&DAT_0043bec4)[local_30 * 0x3c] - 0x3333) < 1) - 1;
LAB_00402b4a:
              (&DAT_0043be34)[local_30 * 0x3c] = 0x43340000;
            }
            break;
          case 4:
            if (0x3332 < (int)(&DAT_0043bec4)[local_30 * 0x3c]) {
              FUN_00411d80(DAT_004687e8);
              (&DAT_0043bee4)[iVar17] = 1;
              fVar18 = FUN_0040b330();
              fVar18 = (float10)fsin(fVar18 * (float10)_DAT_004205b0);
              (&DAT_0043be10)[local_30 * 0x3c] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_0043be10)[local_30 * 0x3c]);
              fVar18 = FUN_0040b330();
              iVar16 = (&DAT_0043bec4)[local_30 * 0x3c];
              fVar18 = (float10)fcos(fVar18 * (float10)_DAT_004205b0);
              (&DAT_0043be34)[local_30 * 0x3c] = 0x43340000;
              (&DAT_0043bee4)[iVar17] = 0;
              (&DAT_0043bec4)[local_30 * 0x3c] =
                   iVar16 - 0x3333U & ((int)(iVar16 - 0x3333U) < 1) - 1;
              (&DAT_0043be14)[local_30 * 0x3c] =
                   (float)(fVar18 * (float10)_DAT_004205b8 +
                          (float10)(float)(&DAT_0043be14)[local_30 * 0x3c]);
              FUN_00410b80(100,0x42c80000,(&DAT_0043be2c)[local_30 * 0x3c],local_30);
            }
          }
switchD_00402790_default:
          if ((&DAT_0046871c)[local_30] == 0) {
            FUN_00411e20((int *)(&DAT_004687bc)[local_30]);
          }
          local_30 = local_30 + 1;
        } while (local_30 < DAT_0043b42c);
      }
      FUN_0040b820();
      FUN_004086b0();
      FUN_00405010();
      FUN_00411b70();
      iVar17 = 0;
      if (0 < DAT_0043b42c) {
        do {
          if ((float)(&DAT_0043be3c)[iVar17 * 0x3c] == _DAT_0042062c) {
            lVar22 = __ftol();
            iVar16 = (int)lVar22 - (&DAT_00429968)[iVar17 * 9] / 2;
            (&DAT_00429970)[iVar17 * 9] = iVar16;
            if (iVar16 < 0) {
              (&DAT_00429970)[iVar17 * 9] = 0;
            }
            if (DAT_0043b428 - (&DAT_00429968)[iVar17 * 9] <= (&DAT_00429970)[iVar17 * 9]) {
              (&DAT_00429970)[iVar17 * 9] = (DAT_0043b428 - (&DAT_00429968)[iVar17 * 9]) + -1;
            }
            lVar22 = __ftol();
            iVar16 = (int)lVar22 - (&DAT_0042996c)[iVar17 * 9] / 2;
            (&DAT_00429974)[iVar17 * 9] = iVar16;
            if (iVar16 < 0) {
              (&DAT_00429974)[iVar17 * 9] = 0;
            }
            if (DAT_0043b494 - (&DAT_0042996c)[iVar17 * 9] <= (&DAT_00429974)[iVar17 * 9]) {
              (&DAT_00429974)[iVar17 * 9] = (DAT_0043b494 - (&DAT_0042996c)[iVar17 * 9]) + -1;
            }
          }
          if (DAT_00468744 == '\0') {
            iVar16 = (&DAT_00429970)[iVar17 * 9];
            iVar11 = (&DAT_00429974)[iVar17 * 9];
            uVar25 = (&DAT_00429960)[iVar17 * 9];
            uVar27 = (&DAT_00429964)[iVar17 * 9];
            iVar26 = (&DAT_00429968)[iVar17 * 9];
            iVar28 = (&DAT_0042996c)[iVar17 * 9];
LAB_00402d02:
            FUN_00407420(iVar16,iVar11,uVar25,uVar27,iVar26,iVar28);
          }
          else {
            iVar16 = DAT_00429970;
            iVar11 = DAT_00429974;
            uVar25 = DAT_00429960;
            uVar27 = DAT_00429964;
            iVar26 = DAT_00429968;
            iVar28 = DAT_0042996c;
            if (iVar17 == 0) goto LAB_00402d02;
            FUN_00407510((&DAT_00429970)[iVar17 * 9],(&DAT_00429974)[iVar17 * 9],
                         (&DAT_00429960)[iVar17 * 9],(&DAT_00429964)[iVar17 * 9],
                         (&DAT_00429968)[iVar17 * 9],(&DAT_0042996c)[iVar17 * 9]);
          }
          iVar17 = iVar17 + 1;
        } while (iVar17 < DAT_0043b42c);
      }
      do {
        iVar17 = (**(code **)(*DAT_00468768 + 0x34))(DAT_00468768,2);
      } while (iVar17 == -0x7789fde4);
      FUN_004037a0();
      FUN_00405ab0();
      FUN_004060a0();
      FUN_00406400();
      FUN_0040b410();
      FUN_00411b70();
      FUN_004086b0();
      FUN_004046e0((int *)0x0);
      if (DAT_0043b42c == 2) {
        if (DAT_00468744 == '\0') {
          FUN_004046e0((int *)0x1);
        }
        else {
          FUN_00404b80((int *)0x1);
        }
      }
      FUN_00411b70();
      FUN_00409a10();
      if (DAT_00422047 == '\0' || DAT_0043b42c == 1) {
        iVar17 = DAT_0043b42c;
        if (DAT_004686c8 == '\0') {
LAB_00402dcc:
          iVar16 = FUN_0040b580(DAT_0043b428 - 0x32);
          iVar11 = FUN_0040b580(DAT_0043b494 - 0x32);
          iVar17 = DAT_0043b42c;
          iVar26 = 0;
          pcVar14 = (char *)(DAT_0043b428 * iVar11 + DAT_0043bddc + iVar16);
          do {
            iVar28 = 0;
            pcVar12 = pcVar14;
            do {
              if (*pcVar12 != '\0') goto LAB_00402dcc;
              iVar28 = iVar28 + 1;
              pcVar12 = pcVar12 + 1;
            } while (iVar28 < 0x30);
            iVar26 = iVar26 + 1;
            pcVar14 = pcVar14 + DAT_0043b428;
          } while (iVar26 < 0x30);
          DAT_004686c8 = '\x01';
          (&DAT_0043be1c)[DAT_0043b42c * 0x3c] = (float)iVar16 + _DAT_0042058c;
          (&DAT_0043be20)[iVar17 * 0x3c] = (float)iVar11 + _DAT_0042058c;
          (&DAT_0043be2c)[iVar17 * 0x3c] = 0;
          (&DAT_0043bec8)[iVar17 * 0x3c] = 4;
          (&DAT_0043beb8)[iVar17 * 0x3c] = 4;
          (&DAT_0043beb0)[iVar17 * 0x3c] = 0xffff;
        }
        lVar22 = __ftol();
        lVar23 = __ftol();
        iVar16 = 0;
        if (0 < iVar17) {
          piVar7 = &DAT_0043bebc;
          do {
            fVar18 = FUN_0040c4c0();
            if (fVar18 < (float10)_DAT_004205e8) {
              DAT_004686c8 = '\0';
              *piVar7 = *piVar7 + 100;
              FUN_00411d80(DAT_004687ec);
            }
            iVar16 = iVar16 + 1;
            piVar7 = piVar7 + 0x3c;
          } while (iVar16 < DAT_0043b42c);
        }
        FUN_00408f10((float)(int)lVar22,(float)(int)lVar23,1,0x10,0);
        fVar1 = _DAT_00422084 * _DAT_00420588 + (float)(&DAT_0043be2c)[DAT_0043b42c * 0x3c];
        iVar17 = DAT_0043b42c * 0x3c;
        (&DAT_0043be2c)[iVar17] = fVar1;
        if ((float)_DAT_00420580 < fVar1) {
          (&DAT_0043be2c)[iVar17] = 0.0;
        }
        lVar22 = __ftol();
        _DAT_004686cc = _DAT_004686cc - _DAT_00422084 * _DAT_00420578;
        if (_DAT_004686cc < _DAT_0042062c == (_DAT_004686cc == _DAT_0042062c)) {
          if (((int)lVar22 < 0xc) && (lVar23 = __ftol(), (int)lVar22 != (int)lVar23)) {
            FUN_00411d80(DAT_00468808);
          }
        }
        else {
          FUN_0040b7d0();
          DAT_00422090 = 5;
        }
      }
      FUN_00403e10(0);
      if (DAT_0043b42c == 2) {
        if (DAT_00468744 == '\0') {
          FUN_00403e10(1);
        }
        else {
          FUN_00404270(1);
        }
      }
      FUN_00403850();
      FUN_00411b70();
      iVar17 = 0;
      fVar18 = FUN_0040d260();
      if (fVar18 != (float10)_DAT_0042062c) {
        FUN_0040b7d0();
        FUN_004037a0();
        FUN_004079b0(s_gameData_Gfx_exitLevel_bear_004221c8,
                     DAT_004220a8 / 2 + -0x8e +
                     DAT_0042990c + (DAT_004220ac / 2 + -0x20) * DAT_00460988,DAT_00460988,0xc0);
        FUN_00403850();
        FUN_004038e0();
        FUN_00408490();
        DAT_00422048 = 1;
        while( true ) {
          FUN_00408400();
          fVar18 = (float10)FUN_0040d5c0(0);
          if (fVar18 != (float10)_DAT_0042062c) {
            iVar17 = 0x15;
          }
          fVar18 = (float10)FUN_0040d6b0(0);
          if (((((float10)_DAT_00420570 < fVar18) ||
               (fVar18 = (float10)FUN_0040d290(0), (float10)_DAT_00420570 < fVar18)) ||
              (fVar18 = (float10)FUN_0040d3a0(0), (float10)_DAT_00420570 < fVar18)) ||
             (fVar18 = (float10)FUN_0040d4b0(0), (float10)_DAT_00420570 < fVar18)) break;
          if ((iVar17 != 0) || (iVar17 = FUN_004085c0(), iVar17 != 0)) goto LAB_00403146;
        }
        iVar17 = 0x31;
LAB_00403146:
        DAT_00422048 = 0;
        FUN_00408490();
        if (iVar17 == 0x15) {
          FUN_0040b7d0();
          FUN_00411e40(DAT_00468824);
          DAT_00422090 = 3;
          DAT_0043be3c = 0;
          DAT_0043bf2c = 0;
          iVar17 = 10;
          if ((DAT_00422047 == '\0') || (DAT_0043b42c == 1)) {
            iVar17 = 0;
          }
          if (0 < DAT_0043b42c) {
            piVar7 = &DAT_0043bebc;
            iVar16 = DAT_0043b42c;
            do {
              if ((int)(&DAT_0045fcc4)[iVar17] < *piVar7) {
                DAT_00422090 = 7;
              }
              piVar7 = piVar7 + 0x3c;
              iVar16 = iVar16 + -1;
            } while (iVar16 != 0);
          }
        }
        (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
        _DAT_00422038 = 0.0;
        FUN_0040c4a0();
      }
      if ((float)_DAT_00420640 < ABS(DAT_0043be28)) {
        DAT_0043becc = 0;
      }
      if ((float)_DAT_00420640 < ABS(DAT_0043bf18)) {
        DAT_0043bfbc = 0;
      }
      break;
    case 5:
      FUN_004101a0();
      break;
    case 6:
      FUN_0040f390(DAT_00422090);
      break;
    case 7:
      FUN_0040eab0();
    }
    FUN_00411b70();
  } while( true );
}



/* 004032a0 FUN_004032a0 bool __stdcall FUN_004032a0(void) */

bool FUN_004032a0(void)

{
  int iVar1;
  DWORD *pDVar2;
  _OSVERSIONINFOA local_94;
  
  pDVar2 = &local_94.dwMajorVersion;
  for (iVar1 = 0x24; iVar1 != 0; iVar1 = iVar1 + -1) {
    *pDVar2 = 0;
    pDVar2 = pDVar2 + 1;
  }
  local_94.dwOSVersionInfoSize = 0x94;
  GetVersionExA(&local_94);
  return local_94.dwPlatformId == 2;
}



/* 004032e0 FUN_004032e0 bool __stdcall FUN_004032e0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

bool FUN_004032e0(void)

{
  bool bVar1;
  undefined3 extraout_var;
  HMODULE hModule;
  
  if (DAT_004686ac != 0) {
    return DAT_004686a0 != (FARPROC)0x0;
  }
  bVar1 = FUN_004032a0();
  _DAT_004686b0 = CONCAT31(extraout_var,bVar1);
  hModule = GetModuleHandleA(s_USER32_0042238c);
  if (hModule != (HMODULE)0x0) {
    _DAT_00468690 = GetProcAddress(hModule,s_GetSystemMetrics_00422378);
    if (_DAT_00468690 != (FARPROC)0x0) {
      _DAT_00468694 = GetProcAddress(hModule,s_MonitorFromWindow_00422364);
      if (_DAT_00468694 != (FARPROC)0x0) {
        _DAT_00468698 = GetProcAddress(hModule,s_MonitorFromRect_00422354);
        if (_DAT_00468698 != (FARPROC)0x0) {
          _DAT_0046869c = GetProcAddress(hModule,s_MonitorFromPoint_00422340);
          if (_DAT_0046869c != (FARPROC)0x0) {
            _DAT_004686a4 = GetProcAddress(hModule,s_EnumDisplayMonitors_0042232c);
            if (_DAT_004686a4 != (FARPROC)0x0) {
              DAT_004686a0 = GetProcAddress(hModule,s_GetMonitorInfoA_0042231c);
              if (DAT_004686a0 != (FARPROC)0x0) {
                _DAT_004686a8 = GetProcAddress(hModule,s_EnumDisplayDevicesA_00422308);
                if (_DAT_004686a8 != (FARPROC)0x0) {
                  DAT_004686ac = 1;
                  return true;
                }
              }
            }
          }
        }
      }
    }
  }
  _DAT_00468690 = (FARPROC)0x0;
  _DAT_00468694 = (FARPROC)0x0;
  _DAT_00468698 = (FARPROC)0x0;
  _DAT_0046869c = (FARPROC)0x0;
  DAT_004686a0 = (FARPROC)0x0;
  _DAT_004686a4 = (FARPROC)0x0;
  _DAT_004686a8 = (FARPROC)0x0;
  DAT_004686ac = 1;
  return false;
}



/* 004033f0 FUN_004033f0 undefined4 __stdcall FUN_004033f0(undefined4 param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_004033f0(undefined4 param_1)

{
  bool bVar1;
  undefined3 extraout_var;
  undefined4 uVar2;
  
  bVar1 = FUN_004032e0();
  if (CONCAT31(extraout_var,bVar1) == 0) {
    switch(param_1) {
    case 0x4c:
    case 0x4d:
      return 0;
    case 0x4e:
      break;
    case 0x4f:
      break;
    case 0x50:
    case 0x51:
      return 1;
    }
                    /* WARNING: Could not recover jumptable at 0x0040342c. Too many branches */
                    /* WARNING: Treating indirect jump as call */
    uVar2 = GetSystemMetrics();
    return uVar2;
  }
                    /* WARNING: Could not recover jumptable at 0x004033f9. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  uVar2 = (*_DAT_00468690)();
  return uVar2;
}



/* 00403450 FUN_00403450 undefined __stdcall FUN_00403450(void) */

void FUN_00403450(void)

{
  WINDOWPLACEMENT *pWVar1;
  int iVar2;
  WINDOWPLACEMENT local_2c;
  
  FUN_00411ec0(DAT_00468824);
  FUN_004126c0();
  FUN_00412380();
  FUN_00408d10();
  FUN_00408720();
  FUN_00408e40();
  FUN_00408d70();
  FUN_0041445b(DAT_0043bdd4);
  FUN_0041445b(DAT_0043bddc);
  if (DAT_004688c4 != '\0') {
    pWVar1 = &local_2c;
    for (iVar2 = 0xb; iVar2 != 0; iVar2 = iVar2 + -1) {
      pWVar1->length = 0;
      pWVar1 = (WINDOWPLACEMENT *)((int)pWVar1 + 4);
    }
    local_2c.flags = 0;
    local_2c.length = 0x2c;
    local_2c.showCmd = 6;
    SetWindowPlacement(DAT_0043bcc4,&local_2c);
    MessageBoxExA(DAT_0043bcc4,&DAT_00429fb8,s_HEAD_ON_is_closing_because__00422394,0x10000,0);
  }
  return;
}



/* 00403500 FUN_00403500 undefined __stdcall FUN_00403500(void) */

void FUN_00403500(void)

{
  int *piVar1;
  int iVar2;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____RestoreAll_____004224a0);
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468760 + 0x6c))(DAT_00468760);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s_lpDDSPrimary_>Restore____s_00422484);
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468768 + 0x6c))(DAT_00468768);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s_lpDDSBack_>Restore____s_00422468);
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468770 + 0x6c))(DAT_00468770);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s_lpDDSField_>Restore____s_0042244c);
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468778 + 0x6c))(DAT_00468778);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s_lpDDSSprites_>Restore____s_00422430);
  }
  iVar2 = 0;
  if (0 < DAT_004686d8) {
    do {
      piVar1 = (int *)(&DAT_00468780)[iVar2];
      if ((piVar1 != (int *)0x0) &&
         (DAT_0043bdd0 = (**(code **)(*piVar1 + 0x6c))(piVar1), DAT_004686e4 != (int *)0x0)) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s_lpDDSFields__d__>Restore____s_00422410);
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 < DAT_004686d8);
  }
  if (DAT_00468764 != (int *)0x0) {
    DAT_0043bdd0 = (**(code **)(*DAT_00468764 + 0x6c))(DAT_00468764);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s_lpDDSPrimary2_>Restore____s_004223f0);
    }
    DAT_0043bdd0 = (**(code **)(*DAT_0046876c + 0x6c))(DAT_0046876c);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s_lpDDSBack2_>Restore____s_004223d4);
    }
  }
  FUN_00403880();
  FUN_004079b0(s_gameData_Gfx_mainMenu2_bear_004223b8,DAT_0043cf74,DAT_0043bc9c,0);
  FUN_004038c0();
  switch(DAT_00422090) {
  case 1:
    DAT_00422040 = 1;
    break;
  case 2:
    DAT_00422041 = 1;
    return;
  case 3:
    DAT_00422042 = 1;
    return;
  case 4:
    FUN_00407170();
    FUN_004081e0();
    return;
  case 5:
    DAT_00422046 = 1;
    return;
  case 6:
    DAT_00422044 = 1;
    return;
  case 7:
    FUN_00412dd0();
    return;
  }
  return;
}



/* 00403740 FUN_00403740 undefined __stdcall FUN_00403740(void) */

void FUN_00403740(void)

{
  undefined4 local_6c [4];
  undefined4 uStack_5c;
  
  local_6c[0] = 0x6c;
  (**(code **)(*DAT_00468768 + 100))(DAT_00468768,0,local_6c,1);
  DAT_00460988 = 0;
  DAT_0042990c = uStack_5c;
  return;
}



/* 00403780 FUN_00403780 undefined __stdcall FUN_00403780(void) */

void FUN_00403780(void)

{
  (**(code **)(*DAT_00468768 + 0x80))(DAT_00468768,0);
  return;
}



/* 004037a0 FUN_004037a0 undefined __stdcall FUN_004037a0(void) */

void FUN_004037a0(void)

{
  int *piStack_80;
  undefined4 uStack_7c;
  undefined1 *puStack_78;
  undefined4 uStack_74;
  undefined4 uStack_70;
  undefined4 local_6c [4];
  undefined4 uStack_5c;
  
  puStack_78 = (undefined1 *)local_6c;
  uStack_70 = 0;
  uStack_74 = 1;
  local_6c[0] = 0x6c;
  uStack_7c = 0;
  piStack_80 = DAT_00468768;
  (**(code **)(*DAT_00468768 + 100))();
  DAT_00460988 = uStack_70;
  DAT_0042997c = uStack_70;
  DAT_004299a0 = uStack_70;
  DAT_0042990c = uStack_5c;
  DAT_00429980 = uStack_5c;
  DAT_00429978 = 8;
  DAT_004299a4 = uStack_5c;
  DAT_0042999c = 8;
  if (DAT_00468744 != '\0') {
    (**(code **)(*DAT_0046876c + 100))(DAT_0046876c,0,&piStack_80,1);
    DAT_00429950 = uStack_70;
    DAT_004299a4 = uStack_70;
    DAT_004299a0 = 0;
    DAT_0042999c = 0x20;
    DAT_00444c78 = DAT_004299a0;
  }
  return;
}



/* 00403850 FUN_00403850 undefined __stdcall FUN_00403850(void) */

void FUN_00403850(void)

{
  (**(code **)(*DAT_00468768 + 0x80))(DAT_00468768,0);
  if (DAT_00468744 != '\0') {
    (**(code **)(*DAT_0046876c + 0x80))(DAT_0046876c,0);
  }
  return;
}



/* 00403880 FUN_00403880 undefined __stdcall FUN_00403880(void) */

void FUN_00403880(void)

{
  undefined4 local_6c [4];
  undefined4 uStack_5c;
  
  local_6c[0] = 0x6c;
  (**(code **)(*DAT_00468778 + 100))(DAT_00468778,0,local_6c,0x21);
  DAT_0043bc9c = 0;
  DAT_0043cf74 = uStack_5c;
  return;
}



/* 004038c0 FUN_004038c0 undefined __stdcall FUN_004038c0(void) */

void FUN_004038c0(void)

{
  (**(code **)(*DAT_00468778 + 0x80))(DAT_00468778,0);
  return;
}



/* 004038e0 FUN_004038e0 undefined __stdcall FUN_004038e0(void) */

void FUN_004038e0(void)

{
  DAT_00422094 = DAT_00422094 + 1;
  if (DAT_004686d0 != '\0') {
    DAT_0043bdd0 = (**(code **)(*DAT_00468750 + 0x58))(DAT_00468750,1,0);
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468760 + 0x2c))(DAT_00468760,0,1);
  if (DAT_0043bdd0 == -0x7789fe3e) {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(-0x7789fe3e);
      FUN_004142de(DAT_004686e4,(byte *)s_lpDDSPrimary_>Flip____s_004224b8);
    }
    FUN_00403500();
    return;
  }
  return;
}



/* 00403960 FUN_00403960 undefined __stdcall FUN_00403960(void) */

void FUN_00403960(void)

{
  DAT_0043bdd0 = (**(code **)(*DAT_00468764 + 0x2c))(DAT_00468764,0,0);
  if ((DAT_0043bdd0 == -0x7789fe3e) && (DAT_004686e4 != (int *)0x0)) {
    FUN_0040abc0(-0x7789fe3e);
    FUN_004142de(DAT_004686e4,(byte *)s_lpDDSPrimary_>Flip2____s_004224d4);
  }
  return;
}



/* 004039b0 FUN_004039b0 undefined __cdecl FUN_004039b0(int * param_1, undefined4 param_2) */

void __cdecl FUN_004039b0(int *param_1,undefined4 param_2)

{
  undefined4 local_64 [20];
  undefined4 local_14;
  
  local_14 = param_2;
  local_64[0] = 100;
  (**(code **)(*param_1 + 0x14))(param_1,0,0,0,0x1000400,local_64);
  return;
}



/* 00403e10 FUN_00403e10 undefined __cdecl FUN_00403e10(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00403e10(int param_1)

{
  char cVar1;
  int iVar2;
  char cVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  longlong lVar9;
  int local_24;
  int local_20;
  int local_1c;
  int local_18;
  char *local_14;
  int local_10;
  
  cVar1 = DAT_00444cf0;
  DAT_00429ab0 = DAT_0043b42c;
  if (DAT_004686c8 == '\x01') {
    DAT_00429ab0 = DAT_0043b42c + 1;
  }
  local_10 = 0;
  if (0 < DAT_00429ab0) {
    iVar4 = 0;
    do {
      if (((((float)DAT_0043b428 < *(float *)((int)&DAT_0043be1c + iVar4)) ||
           ((float)DAT_0043b494 < *(float *)((int)&DAT_0043be20 + iVar4))) ||
          (*(float *)((int)&DAT_0043be1c + iVar4) < _DAT_0042062c)) ||
         (*(float *)((int)&DAT_0043be20 + iVar4) < _DAT_0042062c)) {
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_Skip_d__f__f__f__f_00422584);
        }
        *(undefined4 *)((int)&DAT_0043be24 + iVar4) = 0;
        *(undefined4 *)((int)&DAT_0043be1c + iVar4) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be20 + iVar4) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be28 + iVar4) = 0;
        *(undefined4 *)((int)&DAT_0043be08 + iVar4) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be0c + iVar4) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be10 + iVar4) = 0;
        *(undefined4 *)((int)&DAT_0043be14 + iVar4) = 0;
      }
      if ((*(int *)((int)&DAT_0043beb8 + iVar4) != 0) &&
         (*(float *)((int)&DAT_0043be3c + iVar4) <= _DAT_0042062c)) {
        local_14 = (char *)0x0;
        local_20 = 0x18;
        local_24 = 0x18;
        local_18 = 0;
        lVar9 = __ftol();
        iVar5 = (int)lVar9 + -0xc;
        lVar9 = __ftol();
        iVar7 = (int)lVar9 + -0xc;
        iVar8 = iVar7 - (&DAT_00429974)[param_1 * 9];
        iVar6 = iVar5 - (&DAT_00429970)[param_1 * 9];
        if (iVar6 < 0) {
          local_20 = iVar6 + 0x18;
          local_14 = (char *)-iVar6;
          iVar6 = 0;
        }
        if (iVar8 < 0) {
          local_24 = iVar8 + 0x18;
          local_18 = -iVar8;
          iVar8 = 0;
        }
        if ((&DAT_00429968)[param_1 * 9] + -0x18 < iVar6) {
          local_20 = (&DAT_00429968)[param_1 * 9] - iVar6;
          local_14 = (char *)0x0;
        }
        if ((&DAT_0042996c)[param_1 * 9] + -0x19 < iVar8) {
          local_18 = 0;
          local_24 = ((&DAT_0042996c)[param_1 * 9] - iVar8) + -1;
        }
        iVar6 = iVar6 + (&DAT_00429960)[param_1 * 9];
        iVar8 = iVar8 + (&DAT_00429964)[param_1 * 9];
        lVar9 = __ftol();
        iVar2 = ((int)(uint)lVar9 >> 3) * 0x18;
        if (*(int *)((int)&DAT_0043bec8 + iVar4) == 4) {
          iVar2 = iVar2 + 0xea;
        }
        if (0 < local_24) {
          local_14 = &DAT_00444cf0 +
                     (int)local_14 + (iVar2 + local_18) * 0xc0 + ((uint)lVar9 & 7) * 0x18;
          local_18 = local_24;
          local_1c = iVar8;
          do {
            iVar2 = 0;
            if (0 < local_20) {
              do {
                cVar3 = local_14[iVar2];
                if ((cVar3 != cVar1) &&
                   (*(char *)(((iVar7 - iVar8) + local_1c) * DAT_0043b428 + DAT_0043bddc + iVar2 +
                             iVar5) < '@')) {
                  if (cVar3 == -0x3f) {
                    cVar3 = *(char *)((int)&DAT_0043bedc + iVar4);
                  }
                  if (cVar3 == -0x3e) {
                    cVar3 = *(char *)((int)&DAT_0043bee0 + iVar4);
                  }
                  *(char *)(local_1c * DAT_00460988 + DAT_0042990c + iVar2 + iVar6) = cVar3;
                }
                iVar2 = iVar2 + 1;
              } while (iVar2 < local_20);
            }
            local_14 = local_14 + 0xc0;
            local_1c = local_1c + 1;
            local_18 = local_18 + -1;
          } while (local_18 != 0);
        }
        if ((((iVar6 <= (&DAT_00429960)[param_1 * 9] + -0x23 + (&DAT_00429968)[param_1 * 9]) &&
             ((&DAT_00429960)[param_1 * 9] + 0xc <= iVar6)) &&
            ((&DAT_00429964)[param_1 * 9] + 0xc <= iVar8)) &&
           (iVar8 <= (&DAT_00429964)[param_1 * 9] + -0x19 + (&DAT_0042996c)[param_1 * 9])) {
          iVar5 = *(int *)((int)&DAT_0043bed0 + iVar4);
          if (iVar5 == 0) {
            if ((*(uint *)((int)&DAT_0043becc + iVar4) & 0x2000) != 0) {
              if (local_10 <= DAT_0043b42c + -1) {
                wsprintfA(&DAT_0043ba98,s_Player_d_0042255c);
                iVar6 = iVar6 + -3;
                goto LAB_0040421f;
              }
              wsprintfA(&DAT_0043ba98,s_GET_ME__00422568);
              FUN_0040a540(iVar6 + -6,iVar8 + -10,1,1,200,0xc0,0,0,0);
            }
          }
          else {
            if (iVar5 == 1) {
              *(undefined4 *)((int)&DAT_0043becc + iVar4) = 0;
              wsprintfA(&DAT_0043ba98,s_Gun_d_00422570);
              iVar6 = iVar6 + 3;
            }
            else {
              if (iVar5 != 2) goto LAB_00404242;
              *(undefined4 *)((int)&DAT_0043becc + iVar4) = 0;
              wsprintfA(&DAT_0043ba98,s_Special_d_00422578);
              iVar6 = iVar6 + -5;
            }
LAB_0040421f:
            FUN_0040a540(iVar6,iVar8 + -10,1,1,200,0xc0,0,0,0);
          }
        }
      }
LAB_00404242:
      local_10 = local_10 + 1;
      iVar4 = iVar4 + 0xf0;
    } while (local_10 < DAT_00429ab0);
  }
  return;
}



/* 00404270 FUN_00404270 undefined __cdecl FUN_00404270(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00404270(int param_1)

{
  byte bVar1;
  int iVar2;
  byte bVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  longlong lVar10;
  int local_24;
  uint local_20;
  int local_1c;
  byte *local_18;
  int local_14;
  
  bVar1 = DAT_00444cf0;
  DAT_00429ab0 = DAT_0043b42c;
  if (DAT_004686c8 == '\x01') {
    DAT_00429ab0 = DAT_0043b42c + 1;
  }
  local_14 = 0;
  if (0 < DAT_00429ab0) {
    iVar5 = 0;
    do {
      iVar4 = 0;
      if (((((float)DAT_0043b428 < *(float *)((int)&DAT_0043be1c + iVar5)) ||
           ((float)DAT_0043b494 < *(float *)((int)&DAT_0043be20 + iVar5))) ||
          (*(float *)((int)&DAT_0043be1c + iVar5) < _DAT_0042062c)) ||
         (*(float *)((int)&DAT_0043be20 + iVar5) < _DAT_0042062c)) {
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_Skip_d__f__f__f__f_00422584);
        }
        *(undefined4 *)((int)&DAT_0043be24 + iVar5) = 0;
        *(undefined4 *)((int)&DAT_0043be1c + iVar5) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be20 + iVar5) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be28 + iVar5) = 0;
        *(undefined4 *)((int)&DAT_0043be08 + iVar5) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be0c + iVar5) = 0x42c80000;
        *(undefined4 *)((int)&DAT_0043be10 + iVar5) = 0;
        *(undefined4 *)((int)&DAT_0043be14 + iVar5) = 0;
      }
      if ((*(int *)((int)&DAT_0043beb8 + iVar5) != 0) &&
         (*(float *)((int)&DAT_0043be3c + iVar5) <= _DAT_0042062c)) {
        local_18 = (byte *)0x0;
        local_1c = 0x18;
        local_24 = 0x18;
        lVar10 = __ftol();
        iVar6 = (int)lVar10 + -0xc;
        lVar10 = __ftol();
        iVar8 = (int)lVar10 + -0xc;
        iVar7 = iVar6 - (&DAT_00429970)[param_1 * 9];
        iVar9 = iVar8 - (&DAT_00429974)[param_1 * 9];
        if (iVar7 < 0) {
          local_1c = iVar7 + 0x18;
          local_18 = (byte *)-iVar7;
          iVar7 = 0;
        }
        if (iVar9 < 0) {
          local_24 = iVar9 + 0x18;
          iVar4 = -iVar9;
          iVar9 = 0;
        }
        if ((&DAT_00429968)[param_1 * 9] + -0x18 < iVar7) {
          local_1c = (&DAT_00429968)[param_1 * 9] - iVar7;
          local_18 = (byte *)0x0;
        }
        if ((&DAT_0042996c)[param_1 * 9] + -0x19 < iVar9) {
          local_24 = ((&DAT_0042996c)[param_1 * 9] - iVar9) + -1;
          iVar4 = 0;
        }
        iVar7 = iVar7 + (&DAT_00429960)[param_1 * 9];
        iVar9 = iVar9 + (&DAT_00429964)[param_1 * 9];
        lVar10 = __ftol();
        iVar2 = ((int)(uint)lVar10 >> 3) * 0x18;
        if (*(int *)((int)&DAT_0043bec8 + iVar5) == 4) {
          iVar2 = iVar2 + 0xea;
        }
        if (0 < local_24) {
          local_18 = &DAT_00444cf0 +
                     (int)local_18 + (iVar2 + iVar4) * 0xc0 + ((uint)lVar10 & 7) * 0x18;
          iVar4 = iVar9;
          do {
            iVar2 = 0;
            if (0 < local_1c) {
              do {
                bVar3 = local_18[iVar2];
                if ((bVar3 != bVar1) &&
                   (*(char *)(((iVar8 - iVar9) + iVar4) * DAT_0043b428 + DAT_0043bddc + iVar2 +
                             iVar6) < '@')) {
                  if (bVar3 == 0xc1) {
                    bVar3 = *(byte *)((int)&DAT_0043bedc + iVar5);
                  }
                  if (bVar3 == 0xc2) {
                    bVar3 = *(byte *)((int)&DAT_0043bee0 + iVar5);
                  }
                  local_20 = (uint)bVar3;
                  *(undefined4 *)(DAT_00429950 + (iVar4 * DAT_00444c78 + iVar2 + iVar7) * 4) =
                       (&DAT_0043b698)[local_20];
                }
                iVar2 = iVar2 + 1;
              } while (iVar2 < local_1c);
            }
            local_18 = local_18 + 0xc0;
            iVar4 = iVar4 + 1;
            local_24 = local_24 + -1;
          } while (local_24 != 0);
        }
        if ((((iVar7 <= (&DAT_00429960)[param_1 * 9] + -0x23 + (&DAT_00429968)[param_1 * 9]) &&
             ((&DAT_00429960)[param_1 * 9] + 0xc <= iVar7)) &&
            ((&DAT_00429964)[param_1 * 9] + 0xc <= iVar9)) &&
           (iVar9 <= (&DAT_00429964)[param_1 * 9] + -0x19 + (&DAT_0042996c)[param_1 * 9])) {
          iVar4 = *(int *)((int)&DAT_0043bed0 + iVar5);
          if (iVar4 == 0) {
            if ((*(uint *)((int)&DAT_0043becc + iVar5) & 0x2000) != 0) {
              if (local_14 <= DAT_0043b42c + -1) {
                wsprintfA(&DAT_0043ba98,s_Player_d_0042255c);
                iVar7 = iVar7 + -3;
                goto LAB_0040469b;
              }
              wsprintfA(&DAT_0043ba98,s_GET_ME__00422568);
              FUN_0040a540(iVar7 + -6,iVar9 + -10,1,1,200,0xc0,0,0,1);
            }
          }
          else {
            if (iVar4 == 1) {
              *(undefined4 *)((int)&DAT_0043becc + iVar5) = 0;
              wsprintfA(&DAT_0043ba98,s_Gun_d_00422570);
              iVar7 = iVar7 + 3;
            }
            else {
              if (iVar4 != 2) goto LAB_004046bc;
              *(undefined4 *)((int)&DAT_0043becc + iVar5) = 0;
              wsprintfA(&DAT_0043ba98,s_Special_d_00422578);
              iVar7 = iVar7 + -5;
            }
LAB_0040469b:
            FUN_0040a540(iVar7,iVar9 + -10,1,1,200,0xc0,0,0,1);
          }
        }
      }
LAB_004046bc:
      local_14 = local_14 + 1;
      iVar5 = iVar5 + 0xf0;
    } while (local_14 < DAT_00429ab0);
  }
  return;
}



/* 004046e0 FUN_004046e0 undefined __cdecl FUN_004046e0(int * param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_004046e0(int *param_1)

{
  undefined1 uVar1;
  undefined1 uVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int *piVar6;
  int iVar7;
  int iVar8;
  undefined1 *puVar9;
  int iVar10;
  int iVar11;
  int iVar12;
  undefined4 *puVar13;
  int iVar14;
  unkbyte10 extraout_ST0;
  longlong lVar15;
  longlong lVar16;
  longlong lVar17;
  int local_1c;
  int local_10;
  
  piVar6 = param_1;
  iVar3 = (&DAT_00429980)[(int)param_1 * 9];
  iVar4 = (&DAT_0042997c)[(int)param_1 * 9];
  local_10 = 0;
  if (0 < DAT_004686ec) {
    param_1 = &DAT_00453d50;
    do {
      lVar15 = __ftol();
      iVar11 = (int)lVar15 - (&DAT_00429970)[(int)piVar6 * 9];
      lVar15 = __ftol();
      iVar7 = (int)lVar15 - (&DAT_00429974)[(int)piVar6 * 9];
      if ((((0 < iVar11) && (0 < iVar7)) &&
          (iVar5 = (&DAT_00429968)[(int)piVar6 * 9], iVar11 < iVar5 + -1)) &&
         (iVar8 = (&DAT_0042996c)[(int)piVar6 * 9], iVar7 < iVar8 + -1)) {
        iVar14 = (&DAT_00429960)[(int)piVar6 * 9] + iVar11;
        iVar12 = (&DAT_00429964)[(int)piVar6 * 9] + iVar7;
        switch(param_1[-1]) {
        case 9:
          if ((&DAT_0043bed8)[*param_1 * 0x3c] == 2) {
            if ((iVar11 < iVar5 + -3) && (iVar7 < iVar8 + -3)) {
              puVar9 = (undefined1 *)((iVar12 + 1) * iVar4 + iVar14 + iVar3);
              puVar9[1] = 0xcb;
              *(undefined1 *)(iVar12 * iVar4 + iVar14 + 1 + iVar3) = 0xf0;
              *puVar9 = 0xf0;
              puVar9[2] = 0xf0;
              *(undefined1 *)((iVar12 + 2) * iVar4 + iVar14 + 1 + iVar3) = 0xf0;
            }
            iVar5 = param_1[-2];
            if (0x1fe < iVar5) {
              lVar15 = __ftol();
              local_1c = 0;
              do {
                fsin((float10)local_1c * (float10)_DAT_00420658);
                lVar16 = __ftol();
                fcos(extraout_ST0);
                lVar17 = __ftol();
                iVar8 = (int)lVar16 + iVar11;
                if ((((0 < iVar8) && (iVar10 = iVar7 + (int)lVar17, 0 < iVar10)) &&
                    (iVar8 < (&DAT_00429968)[(int)piVar6 * 9] + -1)) &&
                   (iVar10 < (&DAT_0042996c)[(int)piVar6 * 9] + -1)) {
                  *(char *)(((int)lVar17 + iVar12) * iVar4 + (int)lVar16 + iVar14 + iVar3) =
                       (char)(((iVar5 >> 3 & 0x1fU) + 1) / 2) + -0x21;
                }
                local_1c = local_1c + (int)lVar15;
              } while (local_1c < 0x188b);
            }
          }
          else if ((iVar11 <= iVar5 + -3) && (iVar7 <= iVar8 + -3)) {
            puVar9 = (undefined1 *)((iVar12 + 1) * iVar4 + iVar14 + iVar3);
            puVar9[1] = 0xf0;
            *(undefined1 *)(iVar12 * iVar4 + iVar14 + 1 + iVar3) = 0xcb;
            *puVar9 = 0xcb;
            puVar9[2] = 0xcb;
            *(undefined1 *)((iVar12 + 2) * iVar4 + iVar14 + 1 + iVar3) = 0xcb;
          }
          break;
        default:
          puVar9 = (undefined1 *)((iVar12 + 1) * iVar4 + iVar14 + iVar3);
          puVar9[1] = 0xcb;
          *(undefined1 *)(iVar12 * iVar4 + iVar14 + 1 + iVar3) = 0xf0;
          *puVar9 = 0xf0;
          puVar9[2] = 0xf0;
          *(undefined1 *)((iVar12 + 2) * iVar4 + iVar14 + 1 + iVar3) = 0xf0;
          break;
        case 0x12:
          *(undefined1 *)(iVar12 * iVar4 + iVar14 + iVar3) = 0xd0;
          break;
        case 0x14:
          *(char *)(iVar12 * iVar4 + iVar14 + iVar3) =
               -0x11 - (char)((int)(param_1[-2] + (param_1[-2] >> 0x1f & 0xfU)) >> 4);
          break;
        case 0x15:
          if ((iVar11 <= iVar5 + -5) && (iVar7 <= iVar8 + -5)) {
            uVar1 = *(undefined1 *)(&DAT_0043bedc + *param_1 * 0x3c);
            uVar2 = *(undefined1 *)(&DAT_0043bee0 + *param_1 * 0x3c);
            switch(param_1[-2]) {
            case 0:
            case 1:
            case 2:
            case 3:
              puVar9 = (undefined1 *)(iVar12 * iVar4 + iVar14 + iVar3);
              *puVar9 = uVar1;
              puVar9[1] = uVar1;
              puVar9 = (undefined1 *)((iVar12 + 1) * iVar4 + iVar14 + iVar3);
              *puVar9 = uVar1;
              puVar9[1] = uVar1;
              break;
            case 4:
              iVar12 = iVar12 * iVar4;
              puVar9 = (undefined1 *)(iVar12 + iVar14 + iVar3);
              *puVar9 = uVar1;
              *(undefined1 *)((iVar12 - DAT_00460988) + iVar14 + iVar3) = uVar1;
              puVar9[-1] = uVar1;
              puVar9[1] = uVar1;
              *(undefined1 *)(iVar12 + DAT_00460988 + iVar14 + iVar3) = uVar1;
              break;
            case 5:
              iVar12 = iVar12 * iVar4;
              puVar9 = (undefined1 *)(iVar12 + iVar14 + iVar3);
              *puVar9 = uVar2;
              *(undefined1 *)((iVar12 - DAT_00460988) + iVar14 + iVar3) = uVar2;
              puVar9[-1] = uVar2;
              puVar9[1] = uVar2;
              *(undefined1 *)(iVar12 + DAT_00460988 + iVar14 + iVar3) = uVar2;
              break;
            case 6:
              puVar9 = (undefined1 *)(iVar12 * iVar4 + iVar14 + iVar3);
              *puVar9 = uVar2;
              puVar9[1] = uVar1;
              puVar9[2] = uVar2;
              *(undefined1 *)((iVar12 + 1) * iVar4 + iVar14 + iVar3) = uVar2;
              *(undefined1 *)(DAT_00460988 * iVar12 + iVar14 + iVar3) = uVar1;
              *(undefined1 *)((iVar12 + 1) * DAT_00460988 + iVar14 + iVar3) = uVar2;
              puVar9[3] = uVar2;
              puVar9[4] = uVar2;
              *(undefined1 *)((iVar12 + 2) * iVar4 + iVar14 + iVar3) = uVar1;
              break;
            case 7:
              iVar7 = 4;
              puVar13 = (undefined4 *)(iVar12 * iVar4 + iVar14 + iVar3);
              do {
                *puVar13 = CONCAT22(CONCAT11(uVar1,uVar1),CONCAT11(uVar1,uVar1));
                puVar13 = (undefined4 *)((int)puVar13 + iVar4);
                iVar7 = iVar7 + -1;
              } while (iVar7 != 0);
            }
          }
        }
      }
      local_10 = local_10 + 1;
      param_1 = param_1 + 7;
    } while (local_10 < DAT_004686ec);
  }
  return;
}



/* 00404b80 FUN_00404b80 undefined __cdecl FUN_00404b80(int * param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00404b80(int *param_1)

{
  int iVar1;
  int iVar2;
  undefined4 uVar3;
  undefined4 uVar4;
  int *piVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  undefined4 *puVar9;
  int iVar10;
  int iVar11;
  int iVar12;
  int iVar13;
  unkbyte10 extraout_ST0;
  longlong lVar14;
  longlong lVar15;
  longlong lVar16;
  int local_1c;
  int local_10;
  
  piVar5 = param_1;
  iVar1 = (&DAT_00429980)[(int)param_1 * 9];
  iVar2 = (&DAT_0042997c)[(int)param_1 * 9];
  local_10 = 0;
  if (0 < DAT_004686ec) {
    param_1 = &DAT_00453d50;
    do {
      lVar14 = __ftol();
      iVar12 = (int)lVar14 - (&DAT_00429970)[(int)piVar5 * 9];
      lVar14 = __ftol();
      iVar6 = (int)lVar14 - (&DAT_00429974)[(int)piVar5 * 9];
      if ((((0 < iVar12) && (0 < iVar6)) &&
          (iVar7 = (&DAT_00429968)[(int)piVar5 * 9], iVar12 < iVar7 + -1)) &&
         (iVar8 = (&DAT_0042996c)[(int)piVar5 * 9], iVar6 < iVar8 + -1)) {
        iVar11 = (&DAT_00429960)[(int)piVar5 * 9] + iVar12;
        iVar13 = (&DAT_00429964)[(int)piVar5 * 9] + iVar6;
        switch(param_1[-1]) {
        case 9:
          if ((&DAT_0043bed8)[*param_1 * 0x3c] == 2) {
            if ((iVar12 < iVar7 + -3) && (iVar6 < iVar8 + -3)) {
              iVar7 = (iVar13 + 1) * iVar2 + iVar11;
              *(undefined4 *)(iVar1 + 4 + iVar7 * 4) = DAT_0043b9c4;
              *(undefined4 *)(iVar1 + 4 + (iVar13 * iVar2 + iVar11) * 4) = DAT_0043ba58;
              *(undefined4 *)(iVar1 + iVar7 * 4) = DAT_0043ba58;
              *(undefined4 *)(iVar1 + 8 + iVar7 * 4) = DAT_0043ba58;
              *(undefined4 *)(iVar1 + 4 + ((iVar13 + 2) * iVar2 + iVar11) * 4) = DAT_0043ba58;
            }
            iVar7 = param_1[-2];
            if (0x1fe < iVar7) {
              lVar14 = __ftol();
              local_1c = 0;
              do {
                fsin((float10)local_1c * (float10)_DAT_00420658);
                lVar15 = __ftol();
                fcos(extraout_ST0);
                lVar16 = __ftol();
                iVar8 = (int)lVar15 + iVar12;
                if ((((0 < iVar8) && (iVar10 = iVar6 + (int)lVar16, 0 < iVar10)) &&
                    (iVar8 < (&DAT_00429968)[(int)piVar5 * 9] + -1)) &&
                   (iVar10 < (&DAT_0042996c)[(int)piVar5 * 9] + -1)) {
                  *(undefined4 *)
                   (iVar1 + (((int)lVar16 + iVar13) * iVar2 + (int)lVar15 + iVar11) * 4) =
                       *(undefined4 *)(&DAT_0043ba14 + (((iVar7 >> 3 & 0x1fU) + 1) / 2) * 4);
                }
                local_1c = local_1c + (int)lVar14;
              } while (local_1c < 0x188b);
            }
          }
          else if ((iVar12 <= iVar7 + -3) && (iVar6 <= iVar8 + -3)) {
            iVar6 = (iVar13 + 1) * iVar2 + iVar11;
            *(undefined4 *)(iVar1 + 4 + iVar6 * 4) = DAT_0043ba58;
            *(undefined4 *)(iVar1 + 4 + (iVar13 * iVar2 + iVar11) * 4) = DAT_0043b9c4;
            *(undefined4 *)(iVar1 + iVar6 * 4) = DAT_0043b9c4;
            *(undefined4 *)(iVar1 + 8 + iVar6 * 4) = DAT_0043b9c4;
            *(undefined4 *)(iVar1 + 4 + ((iVar13 + 2) * iVar2 + iVar11) * 4) = DAT_0043b9c4;
          }
          break;
        case 0x12:
          *(undefined4 *)(iVar1 + (iVar13 * iVar2 + iVar11) * 4) = DAT_0043b9d8;
          break;
        case 0x14:
          *(undefined4 *)(iVar1 + (iVar13 * iVar2 + iVar11) * 4) =
               *(undefined4 *)
                (&DAT_0043ba54 + ((int)(param_1[-2] + (param_1[-2] >> 0x1f & 0xfU)) >> 4) * -4);
          break;
        case 0x15:
          if ((iVar12 <= iVar7 + -5) && (iVar6 <= iVar8 + -5)) {
            uVar3 = (&DAT_0043b698)[(&DAT_0043bedc)[*param_1 * 0x3c]];
            uVar4 = (&DAT_0043b698)[(&DAT_0043bee0)[*param_1 * 0x3c]];
            switch(param_1[-2]) {
            case 0:
            case 1:
            case 2:
            case 3:
              iVar6 = iVar13 * iVar2 + iVar11;
              iVar11 = iVar11 + (iVar13 + 1) * iVar2;
              *(undefined4 *)(iVar1 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + 4 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + iVar11 * 4) = uVar3;
              *(undefined4 *)(iVar1 + 4 + iVar11 * 4) = uVar3;
              break;
            case 4:
              iVar6 = iVar13 * iVar2 + iVar11;
              *(undefined4 *)(iVar1 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + ((iVar13 + -1) * iVar2 + iVar11) * 4) = uVar3;
              *(undefined4 *)(iVar1 + -4 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + 4 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + ((iVar13 + 1) * iVar2 + iVar11) * 4) = uVar3;
              break;
            case 5:
              iVar6 = iVar13 * iVar2 + iVar11;
              *(undefined4 *)(iVar1 + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + ((iVar13 + -1) * iVar2 + iVar11) * 4) = uVar4;
              *(undefined4 *)(iVar1 + -4 + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + 4 + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + ((iVar13 + 1) * iVar2 + iVar11) * 4) = uVar4;
              break;
            case 6:
              iVar6 = iVar13 * iVar2 + iVar11;
              *(undefined4 *)(iVar1 + 4 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + 8 + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + iVar6 * 4) = uVar3;
              *(undefined4 *)(iVar1 + ((iVar13 + 1) * iVar2 + iVar11) * 4) = uVar4;
              *(undefined4 *)(iVar1 + 0xc + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + 0x10 + iVar6 * 4) = uVar4;
              *(undefined4 *)(iVar1 + ((iVar13 + 2) * iVar2 + iVar11) * 4) = uVar3;
              break;
            case 7:
              puVar9 = (undefined4 *)(iVar1 + (iVar13 * iVar2 + iVar11) * 4);
              iVar6 = 4;
              do {
                *puVar9 = uVar3;
                puVar9[1] = uVar3;
                puVar9[2] = uVar3;
                puVar9[3] = uVar3;
                puVar9 = puVar9 + iVar2;
                iVar6 = iVar6 + -1;
              } while (iVar6 != 0);
            }
          }
        }
      }
      local_10 = local_10 + 1;
      param_1 = param_1 + 7;
    } while (local_10 < DAT_004686ec);
  }
  return;
}



/* 00405010 FUN_00405010 undefined __stdcall FUN_00405010(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00405010(void)

{
  float fVar1;
  float fVar2;
  float fVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  uint uVar7;
  uint uVar8;
  undefined4 uVar9;
  float fVar10;
  float fVar11;
  int iVar12;
  int iVar13;
  float *pfVar14;
  float10 fVar15;
  float10 extraout_ST1;
  float10 extraout_ST1_00;
  longlong lVar16;
  int local_10;
  float local_8;
  
  iVar4 = DAT_004686ec;
  local_10 = 0;
  if (0 < DAT_004686ec) {
    pfVar14 = (float *)&DAT_00453d38;
    while( true ) {
      fVar1 = *pfVar14;
      fVar10 = pfVar14[6];
      fVar2 = pfVar14[1];
      fVar11 = _DAT_00422084 * pfVar14[2] + *pfVar14;
      *pfVar14 = fVar11;
      fVar3 = _DAT_00422084 * pfVar14[3] + pfVar14[1];
      pfVar14[1] = fVar3;
      if (3 < (int)fVar10) {
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_Bad_Bird_Owner__d_004225bc);
        }
        (&DAT_00453d4c)[local_10 * 7] = 0;
        return;
      }
      if (((((float)DAT_0043b428 < fVar11 != ((float)DAT_0043b428 == fVar11)) ||
           (fVar11 < _DAT_0042062c)) ||
          ((float)DAT_0043b494 < fVar3 != ((float)DAT_0043b494 == fVar3))) ||
         (fVar3 < _DAT_0042062c)) break;
      switch(pfVar14[5]) {
      case 1.26117e-44:
        iVar13 = (&DAT_0043bed8)[(int)fVar10 * 0x3c];
        if (iVar13 == 1) {
          lVar16 = __ftol();
          fVar11 = (float)((int)pfVar14[4] + (int)lVar16);
          pfVar14[4] = fVar11;
          if ((int)fVar11 < 0) {
            fVar11 = pfVar14[3] * _DAT_0042069c;
            pfVar14[5] = 0.0;
            FUN_00409360(fVar1,fVar2,pfVar14[2] * _DAT_0042069c,fVar11,(int)fVar10);
LAB_004053ef:
            (&DAT_0043bee4)[(int)pfVar14[6] * 0xf0] = 0;
          }
        }
        else if (iVar13 == 2) {
          lVar16 = __ftol();
          fVar10 = (float)((int)pfVar14[4] + (int)lVar16);
          pfVar14[4] = fVar10;
          if (0x1ff < (int)fVar10) {
            if (DAT_0043be00 == 0) {
              FUN_00411dd0(DAT_004687dc);
              DAT_0043be00 = DAT_0043be00 + 1;
            }
            FUN_00414740();
            fVar15 = (float10)FUN_00414740();
            local_8 = (float)SQRT(fVar15 + extraout_ST1);
            fVar15 = (float10)_DAT_0042068c;
            if (DAT_0043b42c == 2) {
              FUN_00414740();
              fVar15 = (float10)FUN_00414740();
              fVar15 = SQRT(fVar15 + extraout_ST1_00);
            }
            if (_DAT_0042062c < DAT_0043be3c) {
              local_8 = 99999.0;
            }
            if (_DAT_0042062c < DAT_0043bf2c) {
              fVar15 = (float10)_DAT_0042068c;
            }
            uVar7 = (uint)(fVar15 < (float10)local_8);
            if ((float)(&DAT_0043be1c)[uVar7 * 0x3c] < fVar1) {
              *pfVar14 = fVar1 - _DAT_00422084 * _DAT_00420688;
            }
            if (fVar1 < (float)(&DAT_0043be1c)[uVar7 * 0x3c]) {
              *pfVar14 = _DAT_00422084 * _DAT_00420688 + fVar1;
            }
            if ((float)(&DAT_0043be20)[uVar7 * 0x3c] < fVar2) {
              pfVar14[1] = fVar2 - _DAT_00422084 * _DAT_00420688;
            }
            if (fVar2 < (float)(&DAT_0043be20)[uVar7 * 0x3c]) {
              pfVar14[1] = _DAT_00422084 * _DAT_00420688 + fVar2;
            }
          }
        }
        else if (iVar13 == 3) {
          lVar16 = __ftol();
          fVar10 = (float)((int)pfVar14[4] + (int)lVar16);
          pfVar14[4] = fVar10;
          if ((int)fVar10 < 0) {
            fVar10 = pfVar14[3] * _DAT_0042069c;
            pfVar14[5] = 0.0;
            FUN_004096f0(fVar1,fVar2,pfVar14[2] * _DAT_0042069c,fVar10);
            goto LAB_004053ef;
          }
        }
        break;
      case 2.52234e-44:
        pfVar14[2] = _DAT_0042208c * pfVar14[2];
        pfVar14[3] = _DAT_0042208c * pfVar14[3] + _DAT_00422088;
        uVar7 = FUN_004086f0(0xf);
        uVar8 = FUN_004086f0(0xf);
        *pfVar14 = (float)(int)(uVar7 - uVar8) * _DAT_004205cc + *pfVar14;
        break;
      case 2.8026e-44:
        pfVar14[2] = _DAT_0042208c * pfVar14[2];
        pfVar14[3] = _DAT_0042208c * pfVar14[3] + _DAT_00422088;
        lVar16 = __ftol();
        fVar10 = (float)((int)pfVar14[4] + (int)lVar16);
        pfVar14[4] = fVar10;
        if ((int)fVar10 < 0) {
          pfVar14[5] = 0.0;
        }
        break;
      case 2.94273e-44:
        pfVar14[3] = _DAT_00422088 + _DAT_00422088 + pfVar14[3];
      }
      lVar16 = __ftol();
      iVar13 = (int)lVar16 * DAT_0043b428;
      lVar16 = __ftol();
      uVar7 = (uint)*(byte *)((int)lVar16 + DAT_0043bddc + iVar13);
      switch(pfVar14[5]) {
      case 1.26117e-44:
        if (uVar7 == 1) {
          FUN_00409820(fVar1,fVar2,1,0x13);
        }
        iVar13 = (&DAT_0043bed8)[(int)pfVar14[6] * 0x3c];
        if (iVar13 == 1) {
          if (0x7f < uVar7) {
            FUN_00411d80(DAT_004687e4);
            FUN_00408f10(fVar1,fVar2,0x32,0x10,pfVar14[6]);
            if (uVar7 == 0xf0) {
              lVar16 = __ftol();
              DAT_0043beb0 = -5000 - (int)lVar16;
              DAT_0043be24 = pfVar14[2] * _DAT_00420670 + DAT_0043be24;
              DAT_0043be28 = pfVar14[3] * _DAT_00420670 + DAT_0043be28;
            }
            else if (uVar7 == 0xf1) {
              lVar16 = __ftol();
              DAT_0043bfa0 = -5000 - (int)lVar16;
              DAT_0043bf14 = pfVar14[2] * _DAT_00420670 + DAT_0043bf14;
              DAT_0043bf18 = pfVar14[3] * _DAT_00420670 + DAT_0043bf18;
            }
LAB_0040596b:
            (&DAT_0043bee4)[(int)pfVar14[6] * 0xf0] = 0;
            goto LAB_0040597e;
          }
        }
        else if (iVar13 == 2) {
          if (0x7f < uVar7) {
            DAT_0043be00 = DAT_0043be00 + -1;
            if (DAT_0043be00 == 0) {
              FUN_00411e20(DAT_004687dc);
            }
            if (DAT_0043be00 < 0) {
              DAT_0043be00 = 0;
            }
            if (400 < (int)pfVar14[4]) {
              FUN_00408f10(fVar1,fVar2,100,8,pfVar14[6]);
              FUN_00411d80(DAT_004687d8);
            }
            FUN_00411d80(DAT_004687e4);
            FUN_00408f10(fVar1,fVar2,0x32,0x10,pfVar14[6]);
            (&DAT_0043bee4)[(int)pfVar14[6] * 0xf0] = 0;
            goto LAB_0040597e;
          }
        }
        else if ((iVar13 == 3) && (0x7f < uVar7)) {
          FUN_004096f0(fVar1,fVar2,0.0,0.0);
          goto LAB_0040596b;
        }
        break;
      case 2.52234e-44:
        if ((uVar7 != 0) && (uVar7 < 0xf0)) {
LAB_0040597e:
          pfVar14[5] = 0.0;
        }
        break;
      case 2.8026e-44:
        if (0x7f < uVar7) {
          pfVar14[5] = 0.0;
        }
        if (uVar7 == 1) {
          FUN_00409820(*pfVar14,pfVar14[1],1,0x13);
          goto LAB_0040597e;
        }
        break;
      case 2.94273e-44:
        if (uVar7 < 0xf0) {
          if (0x7f < uVar7) {
            FUN_00408f10(fVar1,fVar2,0x32,0x14,0);
            if (pfVar14[4] == 9.80909e-45) {
              FUN_00411d80(DAT_004687fc);
              iVar12 = 4;
              iVar13 = DAT_004686ec;
              do {
                if (iVar13 < 0x5dc) {
                  (&DAT_00453d4c)[iVar13 * 7] = 0x15;
                  (&DAT_00453d38)[iVar13 * 7] = fVar1;
                  (&DAT_00453d3c)[iVar13 * 7] = fVar2;
                  (&DAT_00453d40)[iVar13 * 7] = pfVar14[2] * _DAT_00420680;
                  (&DAT_00453d44)[iVar13 * 7] = pfVar14[3] * _DAT_00420680;
                  uVar7 = FUN_004086f0(0xff);
                  uVar8 = FUN_004086f0(0xff);
                  iVar5 = DAT_004686ec;
                  (&DAT_00453d40)[iVar13 * 7] =
                       (float)(int)(uVar7 - uVar8) * _DAT_0042067c +
                       (float)(&DAT_00453d40)[iVar13 * 7];
                  uVar7 = FUN_004086f0(0xff);
                  uVar8 = FUN_004086f0(0xff);
                  iVar6 = DAT_004686ec;
                  (&DAT_00453d44)[iVar5 * 7] =
                       (float)(int)(uVar7 - uVar8) * _DAT_0042067c +
                       (float)(&DAT_00453d44)[iVar5 * 7];
                  uVar9 = FUN_0040b580(6);
                  (&DAT_00453d48)[iVar6 * 7] = uVar9;
                  iVar13 = DAT_004686ec + 1;
                  (&DAT_00453d50)[iVar6 * 7] = pfVar14[6];
                  DAT_004686ec = iVar13;
                }
                iVar12 = iVar12 + -1;
              } while (iVar12 != 0);
            }
            goto LAB_0040597e;
          }
          uVar7 = FUN_004086f0(3);
          iVar13 = DAT_004686f8;
          if ((uVar7 == 0) && (DAT_004686f8 < 0x5dc)) {
            fVar1 = pfVar14[1];
            (&DAT_00430508)[DAT_004686f8 * 7] = *pfVar14;
            (&DAT_0043050c)[iVar13 * 7] = fVar1;
            uVar7 = FUN_004086f0(0xff);
            uVar8 = FUN_004086f0(0xff);
            iVar13 = DAT_004686f8;
            (&DAT_00430510)[DAT_004686f8 * 7] = (float)(int)(uVar7 - uVar8) * _DAT_00420678;
            uVar7 = FUN_004086f0(0xff);
            uVar8 = FUN_004086f0(0xff);
            fVar1 = pfVar14[6];
            DAT_004686f8 = DAT_004686f8 + 1;
            (&DAT_00430514)[iVar13 * 7] = (float)(int)(uVar7 - uVar8) * _DAT_00420678;
            (&DAT_00430518)[iVar13 * 7] = 0xff;
            (&DAT_0043051c)[iVar13 * 7] = 0;
            (&DAT_00430520)[iVar13 * 7] = fVar1;
          }
        }
        else {
          FUN_00411d80(DAT_004687fc);
          iVar13 = uVar7 * 3 + -0x2d0;
          lVar16 = __ftol();
          uVar7 = (&DAT_0043beb0)[iVar13 * 0x14] - (int)lVar16;
          (&DAT_0043be24)[iVar13 * 0x14] =
               pfVar14[2] * _DAT_0042069c + (&DAT_0043be24)[iVar13 * 0x14];
          fVar10 = pfVar14[3] * _DAT_0042069c;
          (&DAT_0043beb0)[iVar13 * 0x14] = ((int)uVar7 < 1) - 1 & uVar7;
          (&DAT_0043be28)[iVar13 * 0x14] = fVar10 + (&DAT_0043be28)[iVar13 * 0x14];
          FUN_00408f10(fVar1,fVar2,0x96,0x14,0);
          lVar16 = __ftol();
          iVar13 = (int)lVar16 * DAT_0043b428;
          lVar16 = __ftol();
          if (*(char *)((int)lVar16 + DAT_0043bddc + iVar13) == '\x01') {
            FUN_00409820(fVar1,fVar2,5,0x13);
          }
          pfVar14[5] = 0.0;
        }
      }
      local_10 = local_10 + 1;
      pfVar14 = pfVar14 + 7;
      if (iVar4 <= local_10) {
        return;
      }
    }
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_Runaway_update_Birdie__f__f__d_0042259c);
    }
    (&DAT_00453d38)[local_10 * 7] = 0x42c80000;
    (&DAT_00453d3c)[local_10 * 7] = 0x42c80000;
    (&DAT_00453d40)[local_10 * 7] = 0;
    (&DAT_00453d44)[local_10 * 7] = 0;
    (&DAT_00453d4c)[local_10 * 7] = 0;
  }
  return;
}



/* 00405ab0 FUN_00405ab0 undefined __stdcall FUN_00405ab0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00405ab0(void)

{
  float fVar1;
  float fVar2;
  float fVar3;
  float fVar4;
  bool bVar5;
  undefined4 uVar6;
  int *piVar7;
  int iVar8;
  uint uVar9;
  int iVar10;
  int *piVar11;
  int iVar12;
  int iVar13;
  int *piVar14;
  float *pfVar15;
  int *piVar16;
  int iVar17;
  longlong lVar18;
  int local_24;
  int local_14;
  int local_10;
  
  local_14 = 0;
  bVar5 = false;
  local_24 = 0;
  if (0 < DAT_004686f0) {
    pfVar15 = (float *)&DAT_00460994;
    do {
      if (pfVar15[3] != -NAN) {
        fVar2 = pfVar15[-1];
        fVar3 = *pfVar15;
        fVar1 = _DAT_00422084 * pfVar15[1] + pfVar15[-1];
        pfVar15[-1] = fVar1;
        fVar4 = _DAT_00422084 * pfVar15[2] + *pfVar15;
        *pfVar15 = fVar4;
        if (3 < (int)pfVar15[3]) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_Bad_Bird_Owner__d_004225bc);
          }
          (&DAT_004609a0)[local_24 * 5] = 0xffffffff;
          return;
        }
        if (((((float)DAT_0043b428 < fVar1 != ((float)DAT_0043b428 == fVar1)) ||
             (fVar1 < _DAT_0042062c)) ||
            ((float)DAT_0043b494 < fVar4 != ((float)DAT_0043b494 == fVar4))) ||
           (fVar4 < _DAT_0042062c)) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_Runaway_Bullet__f__f_004225d0);
          }
          pfVar15[-1] = 100.0;
          *pfVar15 = 100.0;
          pfVar15[1] = 0.0;
          pfVar15[2] = 0.0;
          pfVar15[3] = -NAN;
        }
        else {
          pfVar15[2] = _DAT_00422088 + _DAT_00422088 + pfVar15[2];
          lVar18 = __ftol();
          iVar12 = (int)lVar18 * DAT_0043b428;
          lVar18 = __ftol();
          uVar9 = (uint)*(byte *)((int)lVar18 + DAT_0043bddc + iVar12);
          if (uVar9 == 0x84) {
            pfVar15[3] = -NAN;
            FUN_00408f10(fVar2,fVar3,0x1e,0x14,2);
            DAT_00468700 = DAT_00468700 + 1;
            if (0x32 < DAT_00468700) {
              FUN_004096f0(fVar2,fVar3,0.0,0.0);
              FUN_004095c0(fVar2,fVar3,0.0,0.0,2);
              FUN_00411d80(DAT_004687f0);
              DAT_00468700 = 0;
            }
            pfVar15[3] = -NAN;
          }
          else if (uVar9 < 0xf0) {
            if (0x7f < uVar9) {
              iVar12 = 0;
              if (0 < DAT_0043b42c) {
                piVar7 = &DAT_00429974;
                do {
                  if (!bVar5) {
                    lVar18 = __ftol();
                    iVar13 = (int)lVar18 - piVar7[-1];
                    lVar18 = __ftol();
                    iVar10 = (int)lVar18 - *piVar7;
                    if (((0 < iVar13) && (0 < iVar10)) &&
                       ((iVar13 < piVar7[-3] + -1 && (iVar10 < piVar7[-2] + -1)))) {
                      uVar9 = FUN_004086f0(0x7f);
                      if ((int)uVar9 < 0x76) {
                        FUN_004086f0(0xf);
                        FUN_00411d80(DAT_004687fc);
                      }
                      else {
                        iVar10 = FUN_0040b580(2);
                        if (iVar10 == 0) {
                          FUN_00411d80(DAT_00468818);
                        }
                        else if (iVar10 == 1) {
                          FUN_00411d80(DAT_0046881c);
                        }
                        else if (iVar10 == 2) {
                          FUN_00411d80(DAT_00468820);
                        }
                      }
                      bVar5 = true;
                    }
                  }
                  iVar12 = iVar12 + 1;
                  piVar7 = piVar7 + 9;
                } while (iVar12 < DAT_0043b42c);
              }
              if (bVar5) {
                FUN_00408f10(fVar2,fVar3,0x32,0x14,0);
              }
              pfVar15[3] = -NAN;
            }
          }
          else {
            FUN_00411d80(DAT_004687f8);
            fVar4 = pfVar15[3];
            fVar1 = (float)(uVar9 - 0xf0);
            if ((fVar4 != fVar1) && (DAT_00422047 != '\0')) {
              (&DAT_0043bebc)[(int)fVar4 * 0x3c] = (&DAT_0043bebc)[(int)fVar4 * 0x3c] + 1;
            }
            lVar18 = __ftol();
            uVar9 = (&DAT_0043beb0)[(int)fVar1 * 0x3c] - (int)lVar18;
            (&DAT_0043be24)[(int)fVar1 * 0x3c] =
                 pfVar15[1] * _DAT_004205a8 + (float)(&DAT_0043be24)[(int)fVar1 * 0x3c];
            fVar4 = pfVar15[2] * _DAT_004205a8;
            (&DAT_0043beb0)[(int)fVar1 * 0x3c] = ((int)uVar9 < 1) - 1 & uVar9;
            (&DAT_0043be28)[(int)fVar1 * 0x3c] = fVar4 + (float)(&DAT_0043be28)[(int)fVar1 * 0x3c];
            FUN_00408f10(fVar2,fVar3,0x96,0x14,0);
            lVar18 = __ftol();
            iVar12 = (int)lVar18 * DAT_0043b428;
            lVar18 = __ftol();
            if (*(char *)((int)lVar18 + DAT_0043bddc + iVar12) == '\x01') {
              FUN_00409820(fVar2,fVar3,5,0x13);
            }
            pfVar15[3] = -NAN;
          }
        }
      }
      local_24 = local_24 + 1;
      pfVar15 = pfVar15 + 5;
    } while (local_24 < DAT_004686f0);
  }
  iVar12 = 0;
  if (0 < DAT_004686f0) {
    piVar7 = &DAT_004609a0;
    piVar11 = &DAT_00460990;
    do {
      if (iVar12 != local_14) {
        piVar14 = piVar7 + -4;
        piVar16 = piVar11;
        for (iVar10 = 5; iVar10 != 0; iVar10 = iVar10 + -1) {
          *piVar16 = *piVar14;
          piVar14 = piVar14 + 1;
          piVar16 = piVar16 + 1;
        }
      }
      if (*piVar7 != -1) {
        local_14 = local_14 + 1;
        piVar11 = piVar11 + 5;
      }
      iVar12 = iVar12 + 1;
      piVar7 = piVar7 + 5;
    } while (iVar12 < DAT_004686f0);
  }
  iVar12 = 0;
  DAT_004686f0 = local_14;
  local_10 = 0;
  if (0 < DAT_0043b42c) {
    do {
      uVar6 = DAT_0043ba18;
      iVar10 = *(int *)((int)&DAT_0042997c + iVar12);
      iVar13 = *(int *)((int)&DAT_00429980 + iVar12);
      local_24 = 0;
      if (*(int *)((int)&DAT_00429978 + iVar12) == 8) {
        if (0 < DAT_004686f0) {
          do {
            lVar18 = __ftol();
            iVar17 = (int)lVar18 - *(int *)((int)&DAT_00429970 + iVar12);
            lVar18 = __ftol();
            iVar8 = (int)lVar18 - *(int *)((int)&DAT_00429974 + iVar12);
            if (((0 < iVar17) && (0 < iVar8)) &&
               ((iVar17 < *(int *)((int)&DAT_00429968 + iVar12) + -1 &&
                (iVar8 < *(int *)((int)&DAT_0042996c + iVar12) + -1)))) {
              *(undefined1 *)
               ((*(int *)((int)&DAT_00429964 + iVar12) + iVar8) * iVar10 +
                *(int *)((int)&DAT_00429960 + iVar12) + iVar17 + iVar13) = 0xe0;
            }
            local_24 = local_24 + 1;
          } while (local_24 < DAT_004686f0);
        }
      }
      else if (0 < DAT_004686f0) {
        do {
          lVar18 = __ftol();
          iVar17 = (int)lVar18 - *(int *)((int)&DAT_00429970 + iVar12);
          lVar18 = __ftol();
          iVar8 = (int)lVar18 - *(int *)((int)&DAT_00429974 + iVar12);
          if ((((0 < iVar17) && (0 < iVar8)) &&
              (iVar17 < *(int *)((int)&DAT_00429968 + iVar12) + -1)) &&
             (iVar8 < *(int *)((int)&DAT_0042996c + iVar12) + -1)) {
            *(undefined4 *)
             (iVar13 + ((*(int *)((int)&DAT_00429964 + iVar12) + iVar8) * iVar10 +
                        *(int *)((int)&DAT_00429960 + iVar12) + iVar17) * 4) = uVar6;
          }
          local_24 = local_24 + 1;
        } while (local_24 < DAT_004686f0);
      }
      local_10 = local_10 + 1;
      iVar12 = iVar12 + 0x24;
    } while (local_10 < DAT_0043b42c);
  }
  return;
}



/* 004060a0 FUN_004060a0 undefined __stdcall FUN_004060a0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004060a0(void)

{
  float fVar1;
  float fVar2;
  undefined4 uVar3;
  uint uVar4;
  uint uVar5;
  int *piVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  int *piVar10;
  float *pfVar11;
  int *piVar12;
  int iVar13;
  int *piVar14;
  int iVar15;
  longlong lVar16;
  int local_18;
  int local_14;
  
  iVar13 = 0;
  if (0 < DAT_004686f4) {
    pfVar11 = (float *)&DAT_0043cf78;
    do {
      if (pfVar11[4] != -NAN) {
        fVar1 = _DAT_00422084 * pfVar11[2] + *pfVar11;
        *pfVar11 = fVar1;
        fVar2 = _DAT_00422084 * pfVar11[3] + pfVar11[1];
        pfVar11[1] = fVar2;
        if (((((float)DAT_0043b428 < fVar1 != ((float)DAT_0043b428 == fVar1)) ||
             (fVar1 < _DAT_0042062c)) ||
            ((float)DAT_0043b494 < fVar2 != ((float)DAT_0043b494 == fVar2))) ||
           (fVar2 < _DAT_0042062c)) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_Runaway_Bubble__f__f_004225e8);
          }
          *pfVar11 = 100.0;
          pfVar11[1] = 100.0;
          pfVar11[2] = 0.0;
          pfVar11[3] = 0.0;
          pfVar11[4] = -NAN;
        }
        else {
          pfVar11[2] = _DAT_0042208c * pfVar11[2];
          pfVar11[3] = _DAT_0042208c * pfVar11[3] - _DAT_00422088;
          uVar4 = FUN_004086f0(1);
          uVar5 = FUN_004086f0(1);
          *pfVar11 = ((float)(int)uVar4 - (float)(int)uVar5) + *pfVar11;
          uVar4 = FUN_004086f0(0xf);
          uVar5 = FUN_004086f0(0xf);
          pfVar11[3] = (float)(int)(uVar4 - uVar5) * _DAT_004206ac + pfVar11[3];
          lVar16 = __ftol();
          iVar9 = (int)lVar16 * DAT_0043b428;
          lVar16 = __ftol();
          if (*(char *)((int)lVar16 + DAT_0043bddc + iVar9) != '\x01') {
            FUN_00409820(*pfVar11,pfVar11[1],2,0x12);
            pfVar11[4] = -NAN;
          }
        }
      }
      iVar13 = iVar13 + 1;
      pfVar11 = pfVar11 + 5;
    } while (iVar13 < DAT_004686f4);
  }
  iVar9 = 0;
  iVar13 = 0;
  if (0 < DAT_004686f4) {
    piVar6 = &DAT_0043cf88;
    piVar10 = &DAT_0043cf78;
    do {
      if (iVar13 != iVar9) {
        piVar12 = piVar6 + -4;
        piVar14 = piVar10;
        for (iVar8 = 5; iVar8 != 0; iVar8 = iVar8 + -1) {
          *piVar14 = *piVar12;
          piVar12 = piVar12 + 1;
          piVar14 = piVar14 + 1;
        }
      }
      if (*piVar6 != -1) {
        iVar9 = iVar9 + 1;
        piVar10 = piVar10 + 5;
      }
      iVar13 = iVar13 + 1;
      piVar6 = piVar6 + 5;
    } while (iVar13 < DAT_004686f4);
  }
  iVar13 = 0;
  local_14 = 0;
  DAT_004686f4 = iVar9;
  if (0 < DAT_0043b42c) {
    do {
      uVar3 = DAT_0043ba18;
      iVar9 = *(int *)((int)&DAT_0042997c + iVar13);
      iVar8 = *(int *)((int)&DAT_00429980 + iVar13);
      local_18 = 0;
      if (*(int *)((int)&DAT_00429978 + iVar13) == 8) {
        if (0 < DAT_004686f4) {
          do {
            lVar16 = __ftol();
            iVar15 = (int)lVar16 - *(int *)((int)&DAT_00429970 + iVar13);
            lVar16 = __ftol();
            iVar7 = (int)lVar16 - *(int *)((int)&DAT_00429974 + iVar13);
            if (((0 < iVar15) && (0 < iVar7)) &&
               ((iVar15 < *(int *)((int)&DAT_00429968 + iVar13) + -1 &&
                (iVar7 < *(int *)((int)&DAT_0042996c + iVar13) + -1)))) {
              *(undefined1 *)
               ((*(int *)((int)&DAT_00429964 + iVar13) + iVar7) * iVar9 +
                *(int *)((int)&DAT_00429960 + iVar13) + iVar15 + iVar8) = 0xe0;
            }
            local_18 = local_18 + 1;
          } while (local_18 < DAT_004686f4);
        }
      }
      else if (0 < DAT_004686f4) {
        do {
          lVar16 = __ftol();
          iVar15 = (int)lVar16 - *(int *)((int)&DAT_00429970 + iVar13);
          lVar16 = __ftol();
          iVar7 = (int)lVar16 - *(int *)((int)&DAT_00429974 + iVar13);
          if (((0 < iVar15) && (0 < iVar7)) &&
             ((iVar15 < *(int *)((int)&DAT_00429968 + iVar13) + -1 &&
              (iVar7 < *(int *)((int)&DAT_0042996c + iVar13) + -1)))) {
            *(undefined4 *)
             (iVar8 + ((*(int *)((int)&DAT_00429964 + iVar13) + iVar7) * iVar9 +
                       *(int *)((int)&DAT_00429960 + iVar13) + iVar15) * 4) = uVar3;
          }
          local_18 = local_18 + 1;
        } while (local_18 < DAT_004686f4);
      }
      local_14 = local_14 + 1;
      iVar13 = iVar13 + 0x24;
    } while (local_14 < DAT_0043b42c);
  }
  return;
}



/* 00406400 FUN_00406400 undefined __stdcall FUN_00406400(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00406400(void)

{
  float fVar1;
  float fVar2;
  uint uVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int *piVar8;
  undefined4 *puVar9;
  int *piVar10;
  int *piVar11;
  int *piVar12;
  int iVar13;
  longlong lVar14;
  int local_18;
  int local_10;
  
  iVar7 = 0;
  if (0 < DAT_004686f8) {
    piVar10 = &DAT_00430518;
    do {
      if (piVar10[2] != -1) {
        iVar6 = piVar10[-4];
        iVar5 = piVar10[-3];
        fVar1 = _DAT_00422084 * (float)piVar10[-2] + (float)piVar10[-4];
        piVar10[-4] = (int)fVar1;
        fVar2 = _DAT_00422084 * (float)piVar10[-1] + (float)piVar10[-3];
        piVar10[-3] = (int)fVar2;
        if (((((float)DAT_0043b428 < fVar1 != ((float)DAT_0043b428 == fVar1)) ||
             (fVar1 < _DAT_0042062c)) ||
            ((float)DAT_0043b494 < fVar2 != ((float)DAT_0043b494 == fVar2))) ||
           (fVar2 < _DAT_0042062c)) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_Runaway_Thrust__f__f_00422600);
          }
          piVar10[-2] = 0;
          piVar10[-4] = 0x42c80000;
          piVar10[-3] = 0x42c80000;
          piVar10[-1] = 0;
LAB_00406669:
          piVar10[2] = -1;
        }
        else {
          lVar14 = __ftol();
          iVar4 = *piVar10 + (int)lVar14;
          *piVar10 = iVar4;
          if (iVar4 < 1) {
            *piVar10 = 0;
            uVar3 = FUN_004086f0(0xff);
            if ((int)uVar3 < 5) {
              *piVar10 = 0xff;
            }
            else {
              piVar10[2] = -1;
            }
          }
          lVar14 = __ftol();
          iVar4 = (int)lVar14 * DAT_0043b428;
          lVar14 = __ftol();
          uVar3 = (uint)*(byte *)((int)lVar14 + DAT_0043bddc + iVar4);
          if (uVar3 < 0xf0) {
            if (uVar3 == 1) {
              FUN_00409820(piVar10[-4],piVar10[-3],2,0x13);
              piVar10[2] = -1;
            }
            else if ((uVar3 == 0x80) || (uVar3 == 0x84)) {
              if (0xff < *piVar10) {
                piVar10[2] = -1;
              }
              piVar10[-4] = iVar6;
              piVar10[-3] = iVar5;
              piVar10[-1] = 0;
              piVar10[-2] = 0;
              *piVar10 = *piVar10 + 0x40;
              goto LAB_00406670;
            }
            if ((uVar3 == 0x83 || uVar3 == 0x82) || uVar3 == 0x81) {
              if (0xff < *piVar10) {
                piVar10[2] = -1;
              }
              fVar1 = (float)piVar10[-1] * _DAT_00420680;
              piVar10[-4] = iVar6;
              *piVar10 = *piVar10 + 0x40;
              piVar10[-3] = iVar5;
              piVar10[-1] = (int)fVar1;
              fVar2 = (float)_DAT_004206b0;
              piVar10[1] = 0xff;
              if (ABS(fVar1) < fVar2) goto LAB_00406669;
            }
          }
          else if (piVar10[1] != 0xff) {
            iVar6 = uVar3 * 3 + -0x2d0;
            (&DAT_0043be24)[iVar6 * 0x14] =
                 (float)piVar10[-2] * _DAT_004206b8 + (float)(&DAT_0043be24)[iVar6 * 0x14];
            (&DAT_0043be28)[iVar6 * 0x14] =
                 (float)piVar10[-1] * _DAT_004206b8 + (float)(&DAT_0043be28)[iVar6 * 0x14];
            goto LAB_00406669;
          }
        }
      }
LAB_00406670:
      iVar7 = iVar7 + 1;
      piVar10 = piVar10 + 7;
    } while (iVar7 < DAT_004686f8);
  }
  iVar6 = 0;
  iVar7 = 0;
  if (0 < DAT_004686f8) {
    piVar10 = &DAT_00430520;
    piVar8 = &DAT_00430508;
    do {
      if (iVar7 != iVar6) {
        piVar11 = piVar10 + -6;
        piVar12 = piVar8;
        for (iVar5 = 7; iVar5 != 0; iVar5 = iVar5 + -1) {
          *piVar12 = *piVar11;
          piVar11 = piVar11 + 1;
          piVar12 = piVar12 + 1;
        }
      }
      if (*piVar10 != -1) {
        iVar6 = iVar6 + 1;
        piVar8 = piVar8 + 7;
      }
      iVar7 = iVar7 + 1;
      piVar10 = piVar10 + 7;
    } while (iVar7 < DAT_004686f8);
  }
  local_10 = 0;
  DAT_004686f8 = iVar6;
  if (0 < DAT_0043b42c) {
    iVar7 = 0;
    do {
      iVar6 = *(int *)((int)&DAT_00429980 + iVar7);
      iVar5 = *(int *)((int)&DAT_0042997c + iVar7);
      local_18 = 0;
      if (*(int *)((int)&DAT_00429978 + iVar7) == 8) {
        if (0 < DAT_004686f8) {
          puVar9 = &DAT_0043050c;
          do {
            lVar14 = __ftol();
            iVar13 = (int)lVar14 - *(int *)((int)&DAT_00429970 + iVar7);
            lVar14 = __ftol();
            iVar4 = (int)lVar14 - *(int *)((int)&DAT_00429974 + iVar7);
            if ((((0 < iVar13) && (0 < iVar4)) &&
                (iVar13 < *(int *)((int)&DAT_00429968 + iVar7) + -1)) &&
               (iVar4 < *(int *)((int)&DAT_0042996c + iVar7) + -1)) {
              *(char *)((*(int *)((int)&DAT_00429964 + iVar7) + iVar4) * iVar5 +
                        *(int *)((int)&DAT_00429960 + iVar7) + iVar13 + iVar6) =
                   -1 - (char)((int)(puVar9[3] + ((int)puVar9[3] >> 0x1f & 0xfU)) >> 4);
            }
            local_18 = local_18 + 1;
            puVar9 = puVar9 + 7;
          } while (local_18 < DAT_004686f8);
        }
      }
      else if (0 < DAT_004686f8) {
        puVar9 = &DAT_0043050c;
        do {
          lVar14 = __ftol();
          iVar13 = (int)lVar14 - *(int *)((int)&DAT_00429970 + iVar7);
          lVar14 = __ftol();
          iVar4 = (int)lVar14 - *(int *)((int)&DAT_00429974 + iVar7);
          if (((0 < iVar13) && (0 < iVar4)) &&
             ((iVar13 < *(int *)((int)&DAT_00429968 + iVar7) + -1 &&
              (iVar4 < *(int *)((int)&DAT_0042996c + iVar7) + -1)))) {
            *(undefined4 *)
             (iVar6 + ((*(int *)((int)&DAT_00429964 + iVar7) + iVar4) * iVar5 +
                       *(int *)((int)&DAT_00429960 + iVar7) + iVar13) * 4) =
                 *(undefined4 *)
                  (&DAT_0043ba94 + ((int)(puVar9[3] + ((int)puVar9[3] >> 0x1f & 0xfU)) >> 4) * -4);
          }
          local_18 = local_18 + 1;
          puVar9 = puVar9 + 7;
        } while (local_18 < DAT_004686f8);
      }
      local_10 = local_10 + 1;
      iVar7 = iVar7 + 0x24;
    } while (local_10 < DAT_0043b42c);
  }
  return;
}



/* 00406860 FUN_00406860 undefined __stdcall FUN_00406860(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00406860(void)

{
  ATOM AVar1;
  int nHeight;
  int nWidth;
  HWND hWndParent;
  HMENU hMenu;
  HINSTANCE hInstance;
  LPVOID lpParam;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____setupWindow_____00422634);
  }
  _DAT_0043b464 = 0x30;
  _DAT_0043b468 = 0;
  _DAT_0043b46c = &LAB_004039f0;
  _DAT_0043b470 = 0;
  _DAT_0043b474 = 0;
  _DAT_0043b478 = DAT_00460984;
  _DAT_0043b47c = LoadIconA(DAT_00460984,s_mainIcon_00422628);
  _DAT_0043b490 = LoadIconA(DAT_00460984,s_mainIconSmall_00422618);
  _DAT_0043b480 = 0;
  _DAT_0043b484 = 0;
  _DAT_0043b488 = s_HEAD_ON_00422300;
  _DAT_0043b48c = s_HEAD_ON_00422300;
  AVar1 = RegisterClassExA((WNDCLASSEXA *)&DAT_0043b464);
  if (AVar1 != 0) {
    lpParam = (LPVOID)0x0;
    hMenu = (HMENU)0x0;
    hWndParent = (HWND)0x0;
    hInstance = DAT_00460984;
    nHeight = FUN_004033f0(1);
    nWidth = FUN_004033f0(0);
    DAT_0043bcc4 = CreateWindowExA(0,s_HEAD_ON_00422300,s_HEAD_ON_00422300,0x80880000,0,0,nWidth,
                                   nHeight,hWndParent,hMenu,hInstance,lpParam);
    if (DAT_0043bcc4 != (HWND)0x0) {
      ShowWindow(DAT_0043bcc4,DAT_00460960);
      SetCursor((HCURSOR)0x0);
      ShowCursor(1);
      ShowCursor(0);
    }
  }
  return;
}



/* 00406960 FUN_00406960 undefined __cdecl FUN_00406960(undefined4 param_1, undefined4 param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00406960(undefined4 param_1,undefined4 param_2)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____setupDDraw___d__d______0042281c);
  }
  DAT_0043bc98 = DirectDrawCreate(&DAT_0043b4a8,&DAT_00468750,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_find_DirectDraw_004227e0);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x50))(DAT_00468750,DAT_0043bcc4,0x11);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_setup_DirectDraw_004227ac);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x54))(DAT_00468750,param_1,param_2,8);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_setup_DirectDraw_Displ_00422774);
  }
  _DAT_00444c80 = 0x6c;
  _DAT_00444c84 = 0x40021;
  _DAT_00444ce8 = 0x218;
  _DAT_00444c94 = 1;
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x18))(DAT_00468750,&DAT_00444c80,&DAT_00468760,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Prim_00422734);
  }
  _DAT_00460370 = 4;
  DAT_0043bc98 = (**(code **)(*DAT_00468760 + 0x30))(DAT_00468760,&DAT_00460370,&DAT_00468768);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Back_004226f4);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x14))
                           (DAT_00468750,0x44,&DAT_00460378,&DAT_00468758,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Pale_004226bc);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468760 + 0x7c))(DAT_00468760,DAT_00468758);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  _DAT_00444c84 = 7;
  _DAT_00444ce8 = 0x840;
  _DAT_00444c8c = param_1;
  _DAT_00444c88 = param_2;
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x18))(DAT_00468750,&DAT_00444c80,&DAT_00468770,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Surf_0042267c);
  }
  _DAT_00444c84 = 7;
  _DAT_00444ce8 = 0x840;
  _DAT_00444c8c = 0xc0;
  _DAT_00444c88 = 0x100;
  DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x18))(DAT_00468750,&DAT_00444c80,&DAT_00468778,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Surf_0042264c);
    return;
  }
  return;
}



/* 00406d60 FUN_00406d60 undefined __cdecl FUN_00406d60(undefined4 param_1, undefined4 param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00406d60(undefined4 param_1,undefined4 param_2)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____setupDDraw2___d__d______0042283c);
  }
  DAT_0043bc98 = DirectDrawCreate(&DAT_0043b4b8,&DAT_00468754,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_find_DirectDraw_004227e0);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468754 + 0x50))(DAT_00468754,DAT_0043bcc4,0x291);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_setup_DirectDraw_004227ac);
  }
  DAT_0043bc98 = (**(code **)(*DAT_00468754 + 0x54))(DAT_00468754,param_1,param_2,0x20);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_setup_DirectDraw_Displ_00422774);
  }
  _DAT_00444c80 = 0x6c;
  _DAT_00444c84 = 0x40021;
  _DAT_00444ce8 = 0x218;
  _DAT_00444c94 = 2;
  DAT_0043bc98 = (**(code **)(*DAT_00468754 + 0x18))(DAT_00468754,&DAT_00444c80,&DAT_00468764,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Prim_00422734);
  }
  _DAT_00460370 = 4;
  DAT_0043bc98 = (**(code **)(*DAT_00468764 + 0x30))(DAT_00468764,&DAT_00460370,&DAT_0046876c);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bc98 < 0) {
    FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Back_004226f4);
    return;
  }
  return;
}



/* 00406fb0 FUN_00406fb0 undefined __stdcall FUN_00406fb0(void) */

void FUN_00406fb0(void)

{
  int iVar1;
  undefined4 local_6c;
  undefined4 local_68;
  undefined4 local_64;
  int local_60;
  undefined4 local_4;
  
  iVar1 = DAT_0043b428;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____SetupFields_____0042288c);
    iVar1 = DAT_0043b428;
  }
  do {
    local_60 = DAT_004220a8;
    local_64 = DAT_0043b494;
    local_6c = 0x6c;
    local_68 = 7;
    local_4 = 0x40;
    DAT_0043bc98 = (**(code **)(*DAT_00468750 + 0x18))
                             (DAT_00468750,&local_6c,&DAT_00468780 + DAT_004686d8,0);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bc98);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
    if (DAT_0043bc98 < 0) {
      FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Surf_0042285c);
    }
    DAT_004686d8 = DAT_004686d8 + 1;
    iVar1 = iVar1 - DAT_004220a8;
  } while (0 < iVar1);
  return;
}



/* 00407090 FUN_00407090 undefined __stdcall FUN_00407090(void) */

void FUN_00407090(void)

{
  int iVar1;
  undefined4 local_6c;
  undefined4 local_68;
  undefined4 local_64;
  int local_60;
  undefined4 local_4;
  
  iVar1 = DAT_0043b428;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____SetupFields2_____004228a4);
    iVar1 = DAT_0043b428;
  }
  do {
    local_60 = DAT_004220a8;
    local_64 = DAT_0043b494;
    local_6c = 0x6c;
    local_68 = 7;
    local_4 = 0x40;
    DAT_0043bc98 = (**(code **)(*DAT_00468754 + 0x18))
                             (DAT_00468754,&local_6c,&DAT_0046879c + DAT_004686dc,0);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bc98);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
    if (DAT_0043bc98 < 0) {
      FUN_00411b80(DAT_0043bc98,s_Could_not_create_DirectDraw_Surf_0042285c);
    }
    DAT_004686dc = DAT_004686dc + 1;
    iVar1 = iVar1 - DAT_004220a8;
  } while (0 < iVar1);
  return;
}



/* 00407170 FUN_00407170 undefined __stdcall FUN_00407170(void) */

void FUN_00407170(void)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iStack_70;
  undefined4 local_6c [4];
  int iStack_5c;
  
  iVar7 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____transferLevelGfx_____004228f4);
  }
  iVar6 = 0;
  if (0 < DAT_004686d8) {
    do {
      local_6c[0] = 0x6c;
      iVar1 = (**(code **)(*(int *)(&DAT_00468780)[iVar6] + 100))
                        ((int *)(&DAT_00468780)[iVar6],0,local_6c,0x21);
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(iVar1);
        FUN_004142de(DAT_004686e4,(byte *)s_Lock__d_of__d____s_004228e0);
      }
      if (DAT_0043bc98 < 0) {
        FUN_00411b80(DAT_0043bc98,s_Could_not_Lock_DirectDraw_Surfac_004228bc);
      }
      iVar5 = 0;
      iVar1 = iStack_5c;
      iVar4 = DAT_004220a8;
      if (0 < DAT_0043b494) {
        do {
          iVar2 = 0;
          while( true ) {
            iVar3 = 0;
            if (iVar4 < 0) {
              iVar3 = iVar4;
            }
            if (iVar3 <= iVar2) break;
            iVar4 = DAT_0043b428 * iVar5 + DAT_0043bdd4 + iVar2;
            iVar2 = iVar2 + 1;
            *(undefined1 *)(iVar1 + -1 + iVar2) = *(undefined1 *)(iVar4 + iVar7);
            iVar4 = DAT_004220a8;
          }
          iVar5 = iVar5 + 1;
          iVar1 = iVar1 + iStack_70;
        } while (iVar5 < DAT_0043b494);
      }
      (**(code **)(*(int *)(&DAT_00468780)[iVar6] + 0x80))((int *)(&DAT_00468780)[iVar6],0);
      iVar7 = iVar7 + DAT_004220a8;
      iVar6 = iVar6 + 1;
    } while (iVar6 < DAT_004686d8);
  }
  return;
}



/* 004072b0 FUN_004072b0 undefined __stdcall FUN_004072b0(void) */

void FUN_004072b0(void)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int unaff_EBP;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iStack_70;
  undefined4 local_6c [4];
  int iStack_5c;
  
  iVar4 = DAT_0043b428;
  iVar3 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____transferLevelGfx2_____00422910);
  }
  FUN_00412b70();
  iVar5 = 0;
  if (0 < DAT_004686dc) {
    do {
      iVar7 = 0;
      local_6c[0] = 0x6c;
      iVar1 = (**(code **)(*(int *)(&DAT_0046879c)[iVar5] + 100))
                        ((int *)(&DAT_0046879c)[iVar5],0,local_6c,0x21);
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(iVar1);
        FUN_004142de(DAT_004686e4,(byte *)s_Lock__d_of__d____s_004228e0);
      }
      if (DAT_0043bc98 < 0) {
        FUN_00411b80(DAT_0043bc98,s_Could_not_Lock_DirectDraw_Surfac_004228bc);
      }
      iVar1 = 0;
      if (0 < DAT_0043b494) {
        iVar6 = 0;
        iVar2 = DAT_004220a8;
        do {
          iVar5 = 0;
          while( true ) {
            if (iVar2 < iVar4) {
              iVar4 = iVar2;
            }
            if (iVar4 <= iVar5) break;
            iVar2 = DAT_0043b428 * iVar1 + DAT_0043bdd4 + iVar5;
            iVar4 = iVar6 + iVar5;
            iVar5 = iVar5 + 1;
            *(undefined4 *)(iStack_5c + iVar4 * 4) = (&DAT_0043b698)[*(byte *)(iVar2 + iVar3)];
            iVar2 = DAT_004220a8;
            iVar4 = iVar7;
          }
          iVar1 = iVar1 + 1;
          iVar6 = iVar6 + ((int)(iStack_70 + (iStack_70 >> 0x1f & 3U)) >> 2);
          iVar4 = iVar7;
          iVar5 = unaff_EBP;
        } while (iVar1 < DAT_0043b494);
      }
      (**(code **)(*(int *)(&DAT_0046879c)[iVar5] + 0x80))((int *)(&DAT_0046879c)[iVar5],0);
      iVar3 = iVar3 + DAT_004220a8;
      iVar4 = iVar4 - DAT_004220a8;
      iVar5 = iVar5 + 1;
    } while (iVar5 < DAT_004686dc);
  }
  return;
}



/* 00407420 FUN_00407420 undefined __cdecl FUN_00407420(int param_1, int param_2, undefined4 param_3, undefined4 param_4, int param_5, int param_6) */

void __cdecl
FUN_00407420(int param_1,int param_2,undefined4 param_3,undefined4 param_4,int param_5,int param_6)

{
  int iVar1;
  int iVar2;
  longlong lVar3;
  int local_20;
  int local_1c;
  int local_18;
  int local_14;
  int iStack_c;
  undefined4 uStack_8;
  
  FUN_0041495d((double)(param_1 / DAT_004220a8));
  lVar3 = __ftol();
  local_20 = param_1 - DAT_004220a8 * (int)lVar3;
  iVar2 = (DAT_004220a8 - local_20) + -1;
  if (iVar2 < param_5) {
    iVar1 = param_5 - iVar2;
    param_5 = iVar2;
  }
  else {
    iVar1 = 0;
  }
  local_18 = param_5 + 1 + local_20;
  iVar2 = param_6 + -1 + param_2;
  local_1c = param_2;
  local_14 = iVar2;
  (**(code **)(*DAT_00468768 + 0x1c))
            (DAT_00468768,param_3,param_4,(&DAT_00468780)[(int)lVar3],&local_20,0x10);
  if (iVar1 != 0) {
    local_20 = iVar1;
    local_1c = iVar2;
    (**(code **)(*DAT_00468768 + 0x1c))
              (DAT_00468768,param_5 + 1 + iStack_c,uStack_8,(&DAT_00468784)[local_14],
               &stack0xffffffd8,0x10);
  }
  return;
}



/* 00407510 FUN_00407510 undefined __cdecl FUN_00407510(int param_1, int param_2, undefined4 param_3, undefined4 param_4, int param_5, int param_6) */

void __cdecl
FUN_00407510(int param_1,int param_2,undefined4 param_3,undefined4 param_4,int param_5,int param_6)

{
  int iVar1;
  int iVar2;
  longlong lVar3;
  int local_20;
  int local_1c;
  int local_18;
  int local_14;
  int iStack_c;
  undefined4 uStack_8;
  
  FUN_0041495d((double)(param_1 / DAT_004220a8));
  lVar3 = __ftol();
  local_20 = param_1 - DAT_004220a8 * (int)lVar3;
  iVar2 = (DAT_004220a8 - local_20) + -1;
  if (iVar2 < param_5) {
    iVar1 = param_5 - iVar2;
    param_5 = iVar2;
  }
  else {
    iVar1 = 0;
  }
  local_18 = param_5 + local_20;
  iVar2 = param_6 + -1 + param_2;
  local_1c = param_2;
  local_14 = iVar2;
  (**(code **)(*DAT_0046876c + 0x1c))
            (DAT_0046876c,param_3,param_4,(&DAT_0046879c)[(int)lVar3],&local_20,0x10);
  if (iVar1 != 0) {
    local_20 = iVar1;
    local_1c = iVar2;
    (**(code **)(*DAT_0046876c + 0x1c))
              (DAT_0046876c,param_5 + iStack_c,uStack_8,(&DAT_004687a0)[local_14],&stack0xffffffd8,
               0x10);
  }
  return;
}



/* 00407600 FUN_00407600 undefined4 __stdcall FUN_00407600(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_00407600(void)

{
  bool bVar1;
  int iVar2;
  undefined4 uVar3;
  uint uVar4;
  uint uVar5;
  uint uVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  int iVar10;
  longlong lVar11;
  int local_14;
  int local_10;
  int local_c;
  float local_8;
  
  iVar9 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____readLevel_____004229cc);
  }
  wsprintfA(&DAT_0043ba98,s_Why_are_you_reading_this__All_th_00422988);
  wsprintfA(&DAT_0043ba98,s_Move_on__nothing_to_see_here__00422968);
  wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02d_bear_0042294c,DAT_00422050);
  uVar3 = FUN_004079b0(&DAT_0043ba98,DAT_0043bdd4,0,0);
  if ((char)uVar3 != '\0') {
    DAT_0043b428 = DAT_00460964;
    DAT_0043b494 = DAT_00460980;
    wsprintfA(&DAT_0043ba98,s_gameData_gfx_levelm_002d_bear_0042292c,DAT_00422050);
    uVar3 = FUN_004079b0(&DAT_0043ba98,DAT_0043bddc,0,0);
    if ((char)uVar3 != '\0') {
      local_8 = 208.0;
      iVar7 = DAT_0043b428;
      if (0 < DAT_0043b494) {
        do {
          bVar1 = false;
          lVar11 = __ftol();
          iVar8 = 0;
          if (0 < iVar7) {
            do {
              if (*(char *)(iVar7 * iVar9 + DAT_0043bddc + iVar8) == '\x01') {
                bVar1 = true;
                uVar4 = FUN_004086f0(0xff);
                *(char *)(DAT_0043b428 * iVar9 + DAT_0043bdd4 + iVar8) =
                     (char)(uVar4 + (int)lVar11 >> 8);
                iVar7 = DAT_0043b428;
              }
              iVar8 = iVar8 + 1;
            } while (iVar8 < iVar7);
          }
          local_8 = local_8 + _DAT_004206c4;
          if (_DAT_004206c0 <= local_8) {
            local_8 = 223.0;
          }
          if (!bVar1) {
            local_8 = 208.0;
          }
          iVar9 = iVar9 + 1;
        } while (iVar9 < DAT_0043b494);
      }
      local_8 = 0.0;
      iVar9 = DAT_0043b494;
      if (0 < iVar7) {
        do {
          uVar4 = FUN_004086f0(0x1f);
          iVar9 = DAT_0043b428;
          if (uVar4 == 0) {
            local_14 = 0;
            local_10 = 0;
            local_c = 0;
            bVar1 = false;
            iVar7 = 0;
            iVar8 = 0;
            iVar10 = 0;
            uVar4 = FUN_004086f0(1);
            iVar9 = DAT_0043b428;
            iVar2 = DAT_0043b494;
            while (iVar2 = iVar2 + -1, 0 < iVar2) {
              if (*(char *)(iVar9 * iVar2 + DAT_0043bddc + (int)local_8) == '\x01') {
                if (!bVar1) {
                  uVar5 = FUN_004086f0(0xf);
                  iVar7 = uVar5 + 8;
                  uVar5 = FUN_004086f0(0x1f);
                  iVar8 = uVar5 + 8;
                  uVar5 = FUN_004086f0(0xf);
                  iVar10 = uVar5 + 8;
                  local_14 = 0;
                  local_10 = 0;
                  local_c = 0;
                  iVar9 = DAT_0043b428;
                }
                if (1 < iVar7) {
                  *(undefined1 *)(iVar9 * iVar2 + DAT_0043bdd4 + local_14 + (int)local_8) = 0xc3;
                  if (uVar4 == 1) {
                    *(undefined1 *)(DAT_0043b428 * iVar2 + DAT_0043bddc + local_14 + (int)local_8) =
                         0x41;
                  }
                  iVar7 = iVar7 + -1;
                  uVar5 = FUN_004086f0(1);
                  uVar6 = FUN_004086f0(1);
                  local_14 = (local_14 + uVar5) - uVar6;
                  iVar9 = DAT_0043b428;
                }
                if (1 < iVar8) {
                  *(undefined1 *)(iVar9 * iVar2 + DAT_0043bdd4 + local_10 + (int)local_8) = 0xc3;
                  if (uVar4 == 1) {
                    *(undefined1 *)(DAT_0043b428 * iVar2 + DAT_0043bddc + local_10 + (int)local_8) =
                         0x41;
                  }
                  iVar8 = iVar8 + -1;
                  uVar5 = FUN_004086f0(1);
                  uVar6 = FUN_004086f0(1);
                  local_10 = (local_10 + uVar5) - uVar6;
                  iVar9 = DAT_0043b428;
                }
                if (1 < iVar10) {
                  *(undefined1 *)(iVar9 * iVar2 + DAT_0043bdd4 + local_c + (int)local_8) = 0xc3;
                  if (uVar4 == 1) {
                    *(undefined1 *)(DAT_0043b428 * iVar2 + DAT_0043bddc + local_c + (int)local_8) =
                         0x41;
                  }
                  iVar10 = iVar10 + -1;
                  uVar5 = FUN_004086f0(1);
                  uVar6 = FUN_004086f0(1);
                  local_c = (local_c + uVar5) - uVar6;
                  iVar9 = DAT_0043b428;
                }
                bVar1 = true;
              }
              else {
                bVar1 = false;
              }
            }
          }
          local_8 = (float)((int)local_8 + 1);
        } while ((int)local_8 < iVar9);
      }
      return CONCAT31((int3)((uint)iVar9 >> 8),1);
    }
    return uVar3;
  }
  return uVar3;
}



/* 004079b0 FUN_004079b0 undefined4 __cdecl FUN_004079b0(LPCSTR param_1, int param_2, int param_3, int param_4) */

undefined4 __cdecl FUN_004079b0(LPCSTR param_1,int param_2,int param_3,int param_4)

{
  char cVar1;
  FILE *pFVar2;
  int iVar3;
  uint uVar4;
  uint uVar5;
  int iVar6;
  undefined4 uVar7;
  uint uVar8;
  int iVar9;
  char *pcVar10;
  int iVar11;
  
  pFVar2 = (FILE *)FUN_004143d1(param_1,&DAT_00422514);
  if (pFVar2 == (FILE *)0x0) {
    wsprintfA((LPSTR)&DAT_0043b598,s_Missing_file___s___004229e0,param_1);
    uVar8 = FUN_00411b80(0,(char *)&DAT_0043b598);
    return uVar8 & 0xffffff00;
  }
  iVar9 = 9;
  do {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      FUN_00414a2c((undefined4 *)pFVar2);
    }
    else {
      pFVar2->_ptr = pFVar2->_ptr + 1;
    }
    iVar9 = iVar9 + -1;
  } while (iVar9 != 0);
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar8 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar8 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar5 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar5 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  DAT_00460964 = uVar4 * 0x100 + uVar5;
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar5 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar5 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  DAT_00460980 = uVar4 * 0x100 + uVar5;
  if (DAT_00422030 <= DAT_00460980 * DAT_00460964) {
    wsprintfA((LPSTR)&DAT_0043b598,s_The_Level___s__is_to_large_to_lo_00422a70,param_1);
    FUN_00411b80(0,(char *)&DAT_0043b598);
  }
  if (param_3 == 0) {
    param_3 = DAT_00460964;
  }
  iVar9 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar9;
  if (iVar9 < 0) {
    uVar5 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar5 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar9 = uVar5 + 1;
  if ((DAT_004686e4 != (int *)0x0) &&
     (FUN_004142de(DAT_004686e4,(byte *)s_ReadBEAR3_____s__X_d_Y_d_Z_d_T_d_00422a40),
     DAT_004686e4 != (int *)0x0)) {
    FUN_004142de(DAT_004686e4,(byte *)s_readclut_00422a34);
  }
  if (uVar8 == 1) {
    iVar3 = 0;
    if (0 < iVar9) {
      pcVar10 = &DAT_00460379 + param_4 * 4;
      do {
        if (0xff < iVar3 + param_4) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_To_many_colours_in_file______s__X_004229f4);
          }
          break;
        }
        iVar6 = pFVar2->_cnt + -1;
        pFVar2->_cnt = iVar6;
        if (iVar6 < 0) {
          uVar8 = FUN_00414a2c((undefined4 *)pFVar2);
          cVar1 = (char)uVar8;
        }
        else {
          cVar1 = *pFVar2->_ptr;
          pFVar2->_ptr = pFVar2->_ptr + 1;
        }
        pcVar10[-1] = cVar1;
        iVar6 = pFVar2->_cnt + -1;
        pFVar2->_cnt = iVar6;
        if (iVar6 < 0) {
          uVar8 = FUN_00414a2c((undefined4 *)pFVar2);
          cVar1 = (char)uVar8;
        }
        else {
          cVar1 = *pFVar2->_ptr;
          pFVar2->_ptr = pFVar2->_ptr + 1;
        }
        *pcVar10 = cVar1;
        iVar6 = pFVar2->_cnt + -1;
        pFVar2->_cnt = iVar6;
        if (iVar6 < 0) {
          uVar8 = FUN_00414a2c((undefined4 *)pFVar2);
          cVar1 = (char)uVar8;
        }
        else {
          cVar1 = *pFVar2->_ptr;
          pFVar2->_ptr = pFVar2->_ptr + 1;
        }
        pcVar10[1] = cVar1;
        iVar3 = iVar3 + 1;
        pcVar10 = pcVar10 + 4;
      } while (iVar3 < iVar9);
    }
    if (param_4 == 0) {
      DAT_0046067c = 0;
      DAT_0046067d = 0xc0;
      DAT_0046067e = 0xa0;
      DAT_00460680 = 0;
      DAT_00460681 = 0x60;
      DAT_00460682 = 0x50;
      DAT_004606a4 = 0xff;
      DAT_004606a5 = 0;
      DAT_004606a6 = 0;
      DAT_0046076c = 0x80;
      DAT_0046076d = 0x22;
      DAT_0046076e = 0;
    }
  }
  uVar8 = 0;
  iVar6 = -1;
  param_1 = (LPCSTR)0x0;
  iVar3 = DAT_00460964;
  if (0 < DAT_00460980) {
    do {
      iVar11 = 0;
      uVar5 = uVar8;
      if (0 < iVar3) {
        do {
          uVar8 = uVar5;
          if (iVar6 < 0) {
            iVar3 = pFVar2->_cnt + -1;
            pFVar2->_cnt = iVar3;
            if (iVar3 < 0) {
              uVar8 = FUN_00414a2c((undefined4 *)pFVar2);
            }
            else {
              uVar8 = (uint)(byte)*pFVar2->_ptr;
              pFVar2->_ptr = pFVar2->_ptr + 1;
            }
            uVar8 = uVar8 & 0xff;
            if ((int)uVar8 < iVar9) {
              iVar6 = 0;
            }
            else {
              iVar6 = uVar8 - iVar9;
              uVar8 = uVar5;
            }
          }
          iVar6 = iVar6 + -1;
          *(char *)(iVar11 + param_2) = (char)param_4 + (char)uVar8;
          iVar11 = iVar11 + 1;
          iVar3 = DAT_00460964;
          uVar5 = uVar8;
        } while (iVar11 < DAT_00460964);
      }
      param_2 = param_2 + param_3;
      param_1 = param_1 + 1;
    } while ((int)param_1 < DAT_00460980);
  }
  uVar7 = FUN_004146e3(pFVar2);
  return CONCAT31((int3)((uint)uVar7 >> 8),1);
}



/* 00407d80 FUN_00407d80 undefined __stdcall FUN_00407d80(void) */

void FUN_00407d80(void)

{
  int *piVar1;
  int iVar2;
  
  if ((DAT_00468750 != 0) && (iVar2 = 0, 0 < DAT_004686d8)) {
    do {
      piVar1 = (int *)(&DAT_00468780)[iVar2];
      if (piVar1 != (int *)0x0) {
        DAT_0043bdd0 = (**(code **)(*piVar1 + 8))(piVar1);
        if (DAT_004686e4 != (int *)0x0) {
          FUN_0040abc0(DAT_0043bdd0);
          FUN_004142de(DAT_004686e4,(byte *)s_killFields_Release__d_of__d____s_00422a94);
        }
        (&DAT_00468780)[iVar2] = 0;
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 < DAT_004686d8);
  }
  DAT_004686d8 = 0;
  return;
}



/* 00407e00 FUN_00407e00 undefined __stdcall FUN_00407e00(void) */

void FUN_00407e00(void)

{
  int *piVar1;
  int iVar2;
  
  if ((DAT_00468754 != 0) && (iVar2 = 0, 0 < DAT_004686dc)) {
    do {
      piVar1 = (int *)(&DAT_0046879c)[iVar2];
      if (piVar1 != (int *)0x0) {
        DAT_0043bdd0 = (**(code **)(*piVar1 + 8))(piVar1);
        if (DAT_004686e4 != (int *)0x0) {
          FUN_0040abc0(DAT_0043bdd0);
          FUN_004142de(DAT_004686e4,(byte *)s_killFields2_Release__d_of__d_____00422ab8);
        }
        (&DAT_0046879c)[iVar2] = 0;
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 < DAT_004686dc);
  }
  DAT_004686dc = 0;
  return;
}



/* 00407e80 FUN_00407e80 undefined __stdcall FUN_00407e80(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00407e80(void)

{
  undefined4 uVar1;
  uint uVar2;
  uint uVar3;
  int *piVar4;
  undefined1 *puVar5;
  int iVar6;
  undefined4 *puVar7;
  int local_4;
  
  uVar1 = FUN_00415b1d((int *)0x0);
  FUN_004142b6(uVar1);
  uVar2 = FUN_004142c0();
  uVar3 = FUN_004142c0();
  DAT_00422098 = uVar2 << 0x10 | uVar3;
  DAT_0046870c = FUN_004142c0();
  FUN_00415b1d(&local_4);
  FUN_00411a10();
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004155d3();
    piVar4 = FUN_0041545e(&local_4);
    FUN_00414bb7(&DAT_0043ba98,0x80,(byte *)s___H__M__S____d__m__Y__00422b88,piVar4);
    FUN_004142de(DAT_004686e4,(byte *)s_Time__HH_MM_SS___DD_MM_YYYY____s_00422b64);
  }
  DAT_0043bdd4 = _malloc(DAT_00422030);
  DAT_0043bddc = _malloc(DAT_00422030);
  if ((DAT_0043bdd4 == (void *)0x0) || (DAT_0043bddc == (void *)0x0)) {
    FUN_00411b80(0,s_Out_of_Memory_levelGfx_levelMap__00422adc);
  }
  else {
    puVar5 = &DAT_00460379;
    do {
      puVar5[-1] = 0;
      *puVar5 = 0;
      puVar5[1] = 0;
      puVar5 = puVar5 + 4;
    } while ((int)puVar5 < 0x460779);
    puVar7 = &DAT_00429910;
    for (iVar6 = 0x10; iVar6 != 0; iVar6 = iVar6 + -1) {
      *puVar7 = 0;
      puVar7 = puVar7 + 1;
    }
    DAT_00460798 = 0x40;
    DAT_0046079c = 0x40;
    DAT_004607a0 = 0x40;
    DAT_004607a4 = 0x40;
    _DAT_004607a8 = 0x40;
    _DAT_0046096c = CONCAT31(DAT_0046096c_1,1);
    DAT_0043bca0 = 0;
    DAT_00460780 = 0xe3;
    DAT_00460870 = 0x97;
    _DAT_00460784 = 0xcb;
    _DAT_00460874 = 0xba;
    _DAT_00460788 = 0xea;
    _DAT_00460878 = 0xdd;
    _DAT_0046078c = 0xfd;
    _DAT_0046087c = 0xff;
    _DAT_00460790 = 0xd0;
    _DAT_00460880 = 0x147;
    _DAT_00460794 = 0x10a;
    _DAT_00460884 = 0x169;
    DAT_00460888 = 0xd1;
    DAT_0046088c = 0xe7;
    DAT_00460890 = 0xfd;
    DAT_00460894 = 0x113;
    DAT_00460898 = 0x129;
    _DAT_004607ac = 0xf1;
    _DAT_0046089c = 0x145;
    _DAT_004607b0 = 0xc9;
    _DAT_004608a0 = 0x15a;
    _DAT_004607b4 = 0xb6;
    _DAT_004608a4 = 0x16f;
    _DAT_004607b8 = 0xf1;
    _DAT_004608a8 = 0x19a;
    DAT_0042a0b8 = 3;
    FUN_0040b660();
    FUN_00406860();
    FUN_00406960(DAT_004220a8,DAT_004220ac);
    FUN_004088b0();
    if (DAT_0046096c != '\0') {
      FUN_00412080();
      FUN_004121a0();
    }
    FUN_0040c7d0();
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_soundEnabled__d_00422b50);
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_musicEnabled__d_00422b3c);
      }
    }
    DAT_00460778 = 1;
    FUN_00403880();
    uVar1 = FUN_004079b0(s_gameData_Gfx_mainMenu2_bear_004223b8,DAT_0043cf74,DAT_0043bc9c,0);
    if ((char)uVar1 != '\0') {
      FUN_004038c0();
      iVar6 = FUN_00408790();
      if (iVar6 == 0) {
        DAT_00460778 = 0;
        FUN_00408720();
      }
      FUN_0040d9b0();
      FUN_0040cd80();
      DAT_004686e0 = 1;
      uVar1 = FUN_004079b0(s_gameData_gfx_sprites_bear_00422b20,0x444cf0,0,0xc0);
      if ((char)uVar1 != '\0') {
        QueryPerformanceFrequency((LARGE_INTEGER *)&DAT_00429958);
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_QueryPerformanceFrequency__d_00422b00);
        }
        QueryPerformanceCounter((LARGE_INTEGER *)&DAT_004299a8);
        return;
      }
    }
  }
  return;
}



/* 004081e0 FUN_004081e0 undefined __stdcall FUN_004081e0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004081e0(void)

{
  char *pcVar1;
  
  if ((DAT_004686e4 != (int *)0x0) &&
     (FUN_004142de(DAT_004686e4,(byte *)s_____changeConfig_____00422c14), DAT_004686e4 != (int *)0x0
     )) {
    FUN_004142de(DAT_004686e4,(byte *)s_Players__d__VerticalSplit__d_00422bf4);
  }
  DAT_004686c8 = 0;
  if (DAT_0043b42c == 1) {
    DAT_00429964 = 8;
    DAT_00429968 = DAT_004220a8 + -0x10;
    DAT_0042996c = DAT_004220ac + -0x28;
    DAT_00429970 = 0x14;
    DAT_00429974 = 0x14;
  }
  else {
    if (DAT_00468744 == '\0') {
      if (DAT_0043b460 != '\0') {
        DAT_0042996c = DAT_004220ac + -0x3d;
        DAT_00429964 = 8;
        DAT_00429968 = DAT_004220a8 / 2 + -0xc;
        DAT_00429984 = DAT_004220a8 / 2 + 4;
        DAT_00429988 = 8;
        DAT_0042998c = DAT_00429968;
        DAT_00429990 = DAT_0042996c;
        goto LAB_00408368;
      }
      DAT_00429964 = 4;
      DAT_00429988 = 0xf2;
      DAT_0042998c = 0x270;
      DAT_00429990 = 0xd8;
    }
    else {
      DAT_00429964 = 8;
      DAT_00429970 = 0x14;
      DAT_0042998c = DAT_004220a8 + -0x10;
      DAT_00429990 = DAT_004220ac + -0x28;
      DAT_00429974 = 0x14;
      DAT_00429988 = 8;
      DAT_00429994 = 0x14;
      DAT_00429998 = 0x14;
    }
    DAT_00429984 = 8;
    DAT_00429968 = DAT_0042998c;
    DAT_0042996c = DAT_00429990;
  }
LAB_00408368:
  DAT_00429960 = 8;
  FUN_00403740();
  if ((DAT_0043b42c == 1) || (DAT_00468744 != '\0')) {
    pcVar1 = s_gameData_gfx_frames_d_bear_00422ba0;
  }
  else if (DAT_0043b460 == '\0') {
    pcVar1 = s_gameData_gfx_frameh_d_bear_00422bbc;
  }
  else {
    pcVar1 = s_gameData_gfx_framev_d_bear_00422bd8;
  }
  wsprintfA(&DAT_0043ba98,pcVar1,DAT_004220a8);
  FUN_004079b0(&DAT_0043ba98,DAT_0042990c,DAT_00460988,0xc0);
  FUN_00403780();
  FUN_00411f00();
  (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
  FUN_00412aa0();
  return;
}



/* 00408400 FUN_00408400 undefined __stdcall FUN_00408400(void) */

void FUN_00408400(void)

{
  int iVar1;
  
  if (DAT_004686e0 != '\0') {
    FUN_0040e0c0();
  }
  if (DAT_00460778 != 0) {
    DAT_0043bdd0 = (**(code **)(*DAT_0046874c + 0x24))(DAT_0046874c,0x100,&DAT_0043bb98);
    if (DAT_0043bdd0 < 0) {
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s_readControls_keyboard_____s_00422c2c);
      }
      if ((DAT_0043bdd0 == -0x7ff8ffe2) && (DAT_0046874c != (int *)0x0)) {
        iVar1 = (**(code **)(*DAT_0046874c + 0x1c))(DAT_0046874c);
        if (iVar1 < 0) {
          DAT_00460778 = 0;
        }
      }
    }
  }
  return;
}



/* 00408490 FUN_00408490 undefined __stdcall FUN_00408490(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00408490(void)

{
  byte *pbVar1;
  float fVar2;
  int iVar3;
  int iVar4;
  float10 fVar5;
  float10 fVar6;
  float10 fVar7;
  float10 fVar8;
  float10 fVar9;
  
  _DAT_00422038 = 0x42dc0000;
  iVar4 = 0;
  while( true ) {
    FUN_00408400();
    iVar3 = 0;
    fVar2 = _DAT_0042062c;
    do {
      pbVar1 = &DAT_0043bb98 + iVar3;
      iVar3 = iVar3 + 1;
      fVar2 = fVar2 + (float)(*pbVar1 & 0x80);
    } while (iVar3 < 0x100);
    fVar5 = (float10)FUN_0040d5c0(0);
    fVar6 = (float10)FUN_0040d6b0(0);
    fVar7 = (float10)FUN_0040d290(0);
    fVar8 = (float10)FUN_0040d3a0(0);
    fVar9 = (float10)FUN_0040d4b0(0);
    iVar4 = iVar4 + 1;
    if (100 < iVar4) break;
    Sleep(10);
    if ((float)(fVar9 + (float10)(float)(fVar8 + (float10)(float)(fVar7 + (float10)(float)(fVar6 + (
                                                  float10)(float)(fVar5 + (float10)fVar2))))) ==
        _DAT_0042062c) {
      return;
    }
  }
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_waitKeyUp___stuck_key_00422c4c);
  }
  return;
}



/* 00408570 FUN_00408570 uint __stdcall FUN_00408570(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint FUN_00408570(void)

{
  uint uVar1;
  uint uVar2;
  undefined8 uVar3;
  
  uVar2 = 0;
  if (_DAT_004206cc <= _DAT_00422038) {
    uVar1 = 0;
    do {
      if ((char)(&DAT_0043bb98)[uVar1] < '\0') {
        uVar2 = uVar1;
      }
      uVar1 = uVar1 + 1;
    } while ((int)uVar1 < 0x100);
    if (uVar2 != 0) {
      return uVar2;
    }
    uVar3 = FUN_0040df80();
    if ((uint)uVar3 != 0xffffffff) {
      return ((uint)uVar3 | 0x80) << 8 | (uint)((ulonglong)uVar3 >> 0x20);
    }
  }
  return 0;
}



/* 004085c0 FUN_004085c0 int __stdcall FUN_004085c0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int FUN_004085c0(void)

{
  int iVar1;
  
  if (_DAT_004206cc <= _DAT_00422038) {
    iVar1 = 0;
    do {
      if (((&DAT_0043bb98)[iVar1] & 0x80) != 0) {
        return iVar1;
      }
      iVar1 = iVar1 + 1;
    } while (iVar1 < 0x100);
  }
  return 0;
}



/* 004085f0 FUN_004085f0 uint __stdcall FUN_004085f0(void) */

uint FUN_004085f0(void)

{
  uint uVar1;
  uint uVar2;
  undefined8 uVar3;
  
  uVar1 = 0;
  uVar2 = 0;
  do {
    if ((char)(&DAT_0043bb98)[uVar2] < '\0') {
      uVar1 = uVar2;
    }
    if (uVar1 == 0) {
LAB_0040860e:
      if ((uVar1 == 0x2a) || (uVar1 == 0x36)) goto LAB_00408618;
    }
    else {
      if (uVar1 != 0x2a) {
        if (uVar1 != 0x36) {
          return uVar1;
        }
        goto LAB_0040860e;
      }
LAB_00408618:
      uVar1 = 0;
    }
    uVar2 = uVar2 + 1;
    if (0xff < (int)uVar2) {
      if (uVar1 == 0) {
        uVar3 = FUN_0040df80();
        if ((uint)uVar3 != 0xffffffff) {
          return ((uint)uVar3 | 0x80) << 8 | (uint)((ulonglong)uVar3 >> 0x20);
        }
        uVar1 = 0;
      }
      return uVar1;
    }
  } while( true );
}



/* 00408640 FUN_00408640 ushort __stdcall FUN_00408640(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

ushort FUN_00408640(void)

{
  ushort uVar1;
  
  uVar1 = (ushort)(_DAT_00422038 < _DAT_004206cc) << 8 |
          (ushort)(NAN(_DAT_00422038) || NAN(_DAT_004206cc)) << 10 |
          (ushort)(_DAT_00422038 == _DAT_004206cc) << 0xe;
  if (_DAT_00422038 < _DAT_004206cc) {
    return uVar1;
  }
  return CONCAT11((char)(uVar1 >> 8),DAT_0043bbd1 | DAT_0043bbb4 | DAT_0043bc34) & 0xff80;
}



/* 00408670 FUN_00408670 float10 __cdecl FUN_00408670(float param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_00408670(float param_1)

{
  float10 fVar1;
  
  fVar1 = (float10)param_1;
  if ((float)_DAT_004206d0 <= param_1) {
    fVar1 = (float10)param_1 - (float10)_DAT_00420590;
  }
  if (fVar1 < (float10)_DAT_00420620) {
    fVar1 = fVar1 + (float10)_DAT_00420590;
  }
  return fVar1;
}



/* 004086b0 FUN_004086b0 undefined __stdcall FUN_004086b0(void) */

void FUN_004086b0(void)

{
  undefined4 *puVar1;
  int iVar2;
  undefined4 *puVar3;
  int iVar4;
  undefined4 *puVar5;
  undefined4 *puVar6;
  
  iVar4 = 0;
  if (0 < DAT_004686ec) {
    puVar3 = &DAT_00453d38;
    puVar1 = &DAT_00453d38;
    do {
      if (puVar1[5] != 0) {
        iVar4 = iVar4 + 1;
        puVar5 = puVar1;
        puVar6 = puVar3;
        for (iVar2 = 7; iVar2 != 0; iVar2 = iVar2 + -1) {
          *puVar6 = *puVar5;
          puVar5 = puVar5 + 1;
          puVar6 = puVar6 + 1;
        }
        puVar3 = puVar3 + 7;
      }
      puVar1 = puVar1 + 7;
      DAT_004686ec = DAT_004686ec + -1;
    } while (DAT_004686ec != 0);
  }
  DAT_004686ec = iVar4;
  return;
}



/* 004086f0 FUN_004086f0 uint __cdecl FUN_004086f0(uint param_1) */

uint __cdecl FUN_004086f0(uint param_1)

{
  DAT_00422098 = DAT_00422098 - (DAT_00422098 >> 7 | DAT_00422098 << 0x19);
  return DAT_00422098 & param_1;
}



/* 00408720 FUN_00408720 undefined __stdcall FUN_00408720(void) */

void FUN_00408720(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____shutdownDInput_____00422c64);
  }
  FUN_0040dd60();
  if (DAT_00468748 != (int *)0x0) {
    if (DAT_0046874c != (int *)0x0) {
      (**(code **)(*DAT_0046874c + 0x20))(DAT_0046874c);
      (**(code **)(*DAT_0046874c + 8))(DAT_0046874c);
      DAT_0046874c = (int *)0x0;
    }
    (**(code **)(*DAT_00468748 + 8))(DAT_00468748);
    DAT_00468748 = (int *)0x0;
  }
  return;
}



/* 00408790 FUN_00408790 undefined4 __stdcall FUN_00408790(void) */

undefined4 FUN_00408790(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____setupDInput_____00422ca8);
  }
  DAT_0043bdd0 = DirectInputCreateA(DAT_00460984,0x500,&DAT_00468748,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bdd0 < 0) {
    return 0;
  }
  DAT_0043bdd0 = (**(code **)(*DAT_00468748 + 0xc))(DAT_00468748,&DAT_00420860,&DAT_0046874c,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (DAT_0043bdd0 < 0) {
    return 0;
  }
  DAT_0043bdd0 = (**(code **)(*DAT_0046874c + 0x2c))(DAT_0046874c,&DAT_00420910);
  if (DAT_0043bdd0 < 0) {
    return 0;
  }
  DAT_0043bdd0 = (**(code **)(*DAT_0046874c + 0x34))(DAT_0046874c,DAT_0043bcc4,6);
  if (DAT_0043bdd0 < 0) {
    return 0;
  }
  if (DAT_0046874c != (int *)0x0) {
    (**(code **)(*DAT_0046874c + 0x1c))(DAT_0046874c);
  }
  return 1;
}



/* 004088b0 FUN_004088b0 undefined4 __stdcall FUN_004088b0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_004088b0(void)

{
  undefined4 uVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  undefined4 unaff_EDI;
  undefined4 *puVar5;
  undefined4 *puVar6;
  undefined4 **ppuVar7;
  undefined4 *puStack_428;
  undefined *puStack_420;
  undefined4 uStack_41c;
  undefined4 *puStack_418;
  undefined4 uStack_414;
  undefined4 local_408;
  undefined4 local_404;
  
  if (DAT_0046096c != '\0') {
    uStack_414 = 0;
    puStack_418 = &DAT_004687b8;
    uStack_41c = 0;
    local_408 = 0;
    local_404 = 0;
    DAT_0046096c = '\0';
    puStack_420 = (undefined *)0x4088e8;
    DAT_0043bdd0 = Ordinal_1();
    if (DAT_004686e4 != (int *)0x0) {
      puStack_420 = &DAT_00422818;
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
    if (DAT_0043bdd0 == 0) {
      puStack_420 = (undefined *)0x1;
      DAT_0043bdd0 = (**(code **)(*DAT_004687b8 + 0x18))();
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
      }
      if (DAT_0043bdd0 == 0) {
        DAT_0046096c = '\x01';
        puStack_428 = &DAT_004687bc;
        do {
          FUN_00408c10(DAT_004687b8,puStack_428,0xac44);
          ppuVar7 = &puStack_418;
          puVar6 = &uStack_41c;
          puVar5 = (undefined4 *)&stack0xfffffbdc;
          (**(code **)(*(int *)*puStack_428 + 0x2c))((int *)*puStack_428,0,0,&puStack_420);
          iVar4 = 0;
          do {
            uVar1 = FUN_0040b580(0xff);
            *(undefined4 *)(&stack0xfffffbcc + iVar4 * 4) = uVar1;
            iVar4 = iVar4 + 1;
          } while (iVar4 < 4);
          iVar4 = 0;
          if (0 < (int)puVar6 / 2) {
            do {
              puStack_428 = puVar5;
              iVar2 = 0;
              iVar3 = 0;
              do {
                iVar2 = iVar2 + *(int *)(&stack0xfffffbcc + iVar3 * 4);
                iVar3 = iVar3 + 1;
              } while (iVar3 < 4);
              *(short *)((int)ppuVar7 + iVar4 * 2) =
                   (short)((int)(iVar2 * 0x78 + (iVar2 * 0x78 >> 0x1f & 3U)) >> 2);
              FUN_0040b580(0xff);
              iVar4 = iVar4 + 1;
              puVar5 = puStack_428;
            } while (iVar4 < (int)puVar6 / 2);
          }
          (**(code **)(*(int *)*puStack_428 + 0x4c))((int *)*puStack_428,0,puVar6,0,unaff_EDI);
          puStack_428 = puStack_428 + 1;
        } while ((int)puStack_428 < 0x4687c4);
        DAT_004687c4 = FUN_00411bf0((int *)s_gameData_snd_gun1Sound1_bear_00422f24);
        DAT_004687f8 = FUN_00411bf0((int *)s_gameData_snd_shipHit1_bear_00422f08);
        DAT_004687fc = FUN_00411bf0((int *)s_gameData_snd_shipHit2_bear_00422eec);
        DAT_00468800 = FUN_00411bf0((int *)s_gameData_snd_shipHitPlatform_bea_00422ec8);
        DAT_004687c8 = FUN_00411bf0((int *)s_gameData_snd_S1_1_bear_00422eb0);
        DAT_004687cc = FUN_00411bf0((int *)s_gameData_snd_S1_2_bear_00422e98);
        DAT_004687d0 = FUN_00411bf0((int *)s_gameData_snd_S2_1_bear_00422e80);
        _DAT_004687d4 = FUN_00411bf0((int *)s_gameData_snd_S2_2_bear_00422e68);
        DAT_004687d8 = FUN_00411bf0((int *)s_gameData_snd_S2_3_bear_00422e50);
        DAT_004687dc = FUN_00411bf0((int *)s_gameData_snd_S2_4_bear_00422e38);
        DAT_004687e0 = FUN_00411bf0((int *)s_gameData_snd_S3_1_bear_00422e20);
        DAT_004687e4 = FUN_00411bf0((int *)s_gameData_snd_S3_2_bear_00422e08);
        DAT_004687e8 = FUN_00411bf0((int *)s_gameData_snd_S4_1_bear_00422df0);
        DAT_004687ec = FUN_00411bf0((int *)s_gameData_snd_getIt_bear_00422dd8);
        DAT_004687f0 = FUN_00411bf0((int *)s_gameData_snd_shipExp_bear_00422dbc);
        DAT_004687f4 = FUN_00411bf0((int *)s_gameData_snd_outOfControl_bear_00422d9c);
        DAT_0046880c = FUN_00411bf0((int *)s_gameData_snd_outOfWater_bear_00422d7c);
        DAT_00468810 = FUN_00411bf0((int *)s_gameData_snd_inToWater_bear_00422d60);
        DAT_00468808 = FUN_00411bf0((int *)s_gameData_snd_tick_bear_00422d48);
        DAT_00468804 = FUN_00411bf0((int *)s_gameData_snd_changeWeapon_bear_00422d28);
        DAT_00468814 = FUN_00411bf0((int *)s_gameData_snd_fuelFilling_bear_00422d08);
        DAT_00468818 = FUN_00411bf0((int *)s_gameData_snd_ric1_bear_00422cf0);
        DAT_0046881c = FUN_00411bf0((int *)s_gameData_snd_ric2_bear_00422cd8);
        DAT_00468820 = FUN_00411bf0((int *)s_gameData_snd_ric3_bear_00422cc0);
      }
    }
  }
  return 0;
}



/* 00408c10 FUN_00408c10 undefined4 __cdecl FUN_00408c10(int * param_1, undefined4 * param_2, undefined4 param_3) */

undefined4 __cdecl FUN_00408c10(int *param_1,undefined4 *param_2,undefined4 param_3)

{
  undefined4 local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined2 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  undefined1 *local_4;
  
  local_4 = (undefined1 *)&local_28;
  local_18 = 0;
  local_8 = 0;
  local_c = param_3;
  local_28 = 0x10001;
  local_24 = 0x5622;
  local_20 = 0xac44;
  local_1c = 0x100002;
  local_14 = 0x14;
  local_10 = 0xc2;
  DAT_0043bdd0 = (**(code **)(*param_1 + 0xc))(param_1,&local_14,param_2,0);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(DAT_0043bdd0);
    FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
  }
  if (-1 < DAT_0043bdd0) {
    return 1;
  }
  DAT_0046096c = 0;
  *param_2 = 0;
  return 0;
}



/* 00408d10 FUN_00408d10 undefined4 __stdcall FUN_00408d10(void) */

undefined4 FUN_00408d10(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____shutdownDSound_____00422f80);
  }
  if (DAT_004687b8 != (int *)0x0) {
    DAT_0043bdd0 = (**(code **)(*DAT_004687b8 + 8))(DAT_004687b8);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
  }
  return 0;
}



/* 00408d70 FUN_00408d70 undefined __stdcall FUN_00408d70(void) */

void FUN_00408d70(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____shutdownDDraw_____00422f9c);
  }
  if (DAT_00468750 != (int *)0x0) {
    FUN_00407d80();
    if (DAT_00468778 != (int *)0x0) {
      (**(code **)(*DAT_00468778 + 8))(DAT_00468778);
      DAT_00468778 = (int *)0x0;
    }
    if (DAT_00468770 != (int *)0x0) {
      (**(code **)(*DAT_00468770 + 8))(DAT_00468770);
      DAT_00468770 = (int *)0x0;
    }
    if (DAT_00468758 != (int *)0x0) {
      (**(code **)(*DAT_00468758 + 8))(DAT_00468758);
      DAT_00468758 = (int *)0x0;
    }
    if (DAT_00468760 != (int *)0x0) {
      (**(code **)(*DAT_00468760 + 8))(DAT_00468760);
      DAT_00468760 = (int *)0x0;
    }
    DAT_0043bdd0 = (**(code **)(*DAT_00468750 + 8))(DAT_00468750);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
    DAT_00468750 = (int *)0x0;
  }
  return;
}



/* 00408e40 FUN_00408e40 undefined __stdcall FUN_00408e40(void) */

void FUN_00408e40(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____shutdownDDraw2_____00422fb4);
  }
  if (DAT_00468754 != (int *)0x0) {
    FUN_00407e00();
    if (DAT_0046877c != (int *)0x0) {
      (**(code **)(*DAT_0046877c + 8))(DAT_0046877c);
      DAT_0046877c = (int *)0x0;
    }
    if (DAT_00468774 != (int *)0x0) {
      (**(code **)(*DAT_00468774 + 8))(DAT_00468774);
      DAT_00468774 = (int *)0x0;
    }
    if (DAT_0046875c != (int *)0x0) {
      (**(code **)(*DAT_0046875c + 8))(DAT_0046875c);
      DAT_0046875c = (int *)0x0;
    }
    if (DAT_00468764 != (int *)0x0) {
      (**(code **)(*DAT_00468764 + 8))(DAT_00468764);
      DAT_00468764 = (int *)0x0;
    }
    DAT_0043bdd0 = (**(code **)(*DAT_00468754 + 8))(DAT_00468754);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
    }
    DAT_00468754 = (int *)0x0;
  }
  return;
}



/* 00408f10 FUN_00408f10 undefined4 __cdecl FUN_00408f10(float param_1, float param_2, int param_3, int param_4, undefined4 param_5) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl
FUN_00408f10(float param_1,float param_2,int param_3,int param_4,undefined4 param_5)

{
  uint uVar1;
  uint uVar2;
  int iVar3;
  undefined4 extraout_EDX;
  int extraout_EDX_00;
  undefined4 extraout_EDX_01;
  int iVar4;
  longlong lVar5;
  int local_8;
  int local_4;
  
  iVar4 = 0;
  local_8 = 0;
  local_4 = 0;
  lVar5 = __ftol();
  iVar3 = (int)lVar5;
  if (param_4 == 8) {
    while( true ) {
      lVar5 = __ftol();
      if (*(char *)((int)lVar5 * DAT_0043b428 + iVar3 + DAT_0043bddc + local_4) != -0x80) break;
      uVar1 = FUN_004086f0(2);
      local_4 = uVar1 - 1;
      uVar1 = FUN_004086f0(2);
      local_8 = uVar1 - 1;
      iVar4 = iVar4 + 1;
      if (0xe < iVar4) {
        return 0;
      }
    }
    if (0 < param_3) {
      iVar3 = DAT_004686f0;
      do {
        if (iVar3 < 0x5dc) {
          (&DAT_00460990)[iVar3 * 5] = (float)local_4 + param_1;
          (&DAT_00460994)[iVar3 * 5] = (float)local_8 + param_2;
          (&DAT_004609a0)[iVar3 * 5] = param_5;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          (&DAT_00460998)[DAT_004686f0 * 5] =
               ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          iVar3 = DAT_004686f0 + 1;
          iVar4 = DAT_004686f0 * 5;
          DAT_004686f0 = iVar3;
          (&DAT_0046099c)[iVar4] = ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          param_5 = extraout_EDX_01;
        }
        param_3 = param_3 + -1;
      } while (param_3 != 0);
    }
  }
  else if (param_4 == 0x10) {
    while( true ) {
      lVar5 = __ftol();
      if (*(char *)((int)lVar5 * DAT_0043b428 + iVar3 + DAT_0043bddc + local_4) != -0x80) break;
      uVar1 = FUN_004086f0(2);
      local_4 = uVar1 - 1;
      uVar1 = FUN_004086f0(2);
      local_8 = uVar1 - 1;
      iVar4 = iVar4 + 1;
      if (0xe < iVar4) {
        return 0;
      }
    }
    if (0 < param_3) {
      iVar3 = DAT_004686f8;
      do {
        if (iVar3 < 0x5dc) {
          (&DAT_00430508)[iVar3 * 7] = (float)local_4 + param_1;
          (&DAT_0043050c)[iVar3 * 7] = (float)local_8 + param_2;
          (&DAT_00430520)[iVar3 * 7] = param_5;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          (&DAT_00430510)[DAT_004686f8 * 7] =
               ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          iVar3 = DAT_004686f8 + 1;
          DAT_004686f8 = iVar3;
          *(float *)((int)&DAT_00430514 + extraout_EDX_00) =
               ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          *(undefined4 *)((int)&DAT_00430518 + extraout_EDX_00) = 0xff;
        }
        param_3 = param_3 + -1;
      } while (param_3 != 0);
      return 0;
    }
  }
  else {
    while( true ) {
      lVar5 = __ftol();
      if (*(char *)((int)lVar5 * DAT_0043b428 + iVar3 + DAT_0043bddc + local_4) != -0x80) break;
      uVar1 = FUN_004086f0(2);
      local_4 = uVar1 - 1;
      uVar1 = FUN_004086f0(2);
      local_8 = uVar1 - 1;
      iVar4 = iVar4 + 1;
      if (0xe < iVar4) {
        return 0;
      }
    }
    if (0 < param_3) {
      iVar3 = DAT_004686ec;
      do {
        if (iVar3 < 0x5dc) {
          (&DAT_00453d4c)[iVar3 * 7] = param_4;
          (&DAT_00453d38)[iVar3 * 7] = (float)local_4 + param_1;
          (&DAT_00453d3c)[iVar3 * 7] = (float)local_8 + param_2;
          (&DAT_00453d50)[iVar3 * 7] = param_5;
          uVar1 = FUN_004086f0(0xff);
          (&DAT_00453d48)[DAT_004686ec * 7] = uVar1;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          (&DAT_00453d40)[DAT_004686ec * 7] =
               ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          uVar1 = FUN_004086f0(0xff);
          uVar2 = FUN_004086f0(0xff);
          iVar3 = DAT_004686ec + 1;
          iVar4 = DAT_004686ec * 7;
          DAT_004686ec = iVar3;
          (&DAT_00453d44)[iVar4] = ((float)(int)uVar1 - (float)(int)uVar2) * _DAT_004206d8;
          param_5 = extraout_EDX;
        }
        param_3 = param_3 + -1;
      } while (param_3 != 0);
      return 0;
    }
  }
  return 0;
}



/* 00409360 FUN_00409360 undefined __cdecl FUN_00409360(undefined4 param_1, undefined4 param_2, float param_3, float param_4, int param_5) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl
FUN_00409360(undefined4 param_1,undefined4 param_2,float param_3,float param_4,int param_5)

{
  float fVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  uint uVar5;
  undefined4 *puVar6;
  undefined4 *puVar7;
  int extraout_EDX;
  int extraout_EDX_00;
  int iVar8;
  int iVar9;
  float10 fVar10;
  float10 fVar11;
  longlong lVar12;
  
  iVar4 = param_5;
  lVar12 = __ftol();
  iVar9 = (int)lVar12 * DAT_0043b428;
  lVar12 = __ftol();
  if (*(char *)((int)lVar12 + DAT_0043bddc + iVar9) != -0x80) {
    FUN_00411d80(DAT_004687cc);
    iVar8 = 0xfa;
    iVar9 = DAT_004686f8;
    do {
      if (iVar9 < 0x5dc) {
        (&DAT_00430508)[iVar9 * 7] = param_1;
        (&DAT_0043050c)[iVar9 * 7] = param_2;
        uVar5 = FUN_004086f0(0x1ff);
        *(uint *)((int)&DAT_00430518 + extraout_EDX) = uVar5;
        *(int *)((int)&DAT_00430520 + extraout_EDX) = param_5;
        *(undefined4 *)((int)&DAT_0043051c + extraout_EDX) = 0;
        uVar5 = FUN_004086f0(0x7ff);
        fVar1 = (float)(int)uVar5 * _DAT_004206f0;
        uVar5 = FUN_004086f0(0x7ff);
        iVar3 = DAT_004686f8;
        fVar11 = (float10)_DAT_004206ec;
        fVar10 = (float10)fsin((float10)fVar1);
        iVar9 = DAT_004686f8 + 1;
        iVar2 = DAT_004686f8 * 7;
        DAT_004686f8 = iVar9;
        (&DAT_00430510)[iVar2] =
             (float)(fVar10 * (float10)(int)uVar5 * fVar11 * (float10)_DAT_004205d0 +
                    (float10)param_3);
        fVar10 = (float10)fcos((float10)fVar1);
        (&DAT_00430514)[iVar3 * 7] =
             (float)(fVar10 * (float10)(int)uVar5 * fVar11 * (float10)_DAT_004205d0 +
                    (float10)param_4);
      }
      iVar8 = iVar8 + -1;
    } while (iVar8 != 0);
    iVar8 = 0x96;
    iVar9 = DAT_004686f0;
    do {
      if (iVar9 < 0x5dc) {
        (&DAT_00460990)[iVar9 * 5] = param_1;
        (&DAT_00460994)[iVar9 * 5] = param_2;
        (&DAT_004609a0)[iVar9 * 5] = param_5;
        uVar5 = FUN_004086f0(0x7ff);
        fVar1 = (float)(int)uVar5 * _DAT_004206f0;
        uVar5 = FUN_004086f0(0xff);
        iVar2 = DAT_004686f0;
        iVar9 = DAT_004686f0 + 1;
        fVar11 = ((float10)(int)uVar5 + (float10)_DAT_004206e8) * (float10)_DAT_004206e4;
        fVar10 = (float10)fsin((float10)fVar1);
        iVar8 = DAT_004686f0 * 5;
        DAT_004686f0 = iVar9;
        (&DAT_00460998)[iVar8] =
             (float)(fVar10 * fVar11 * (float10)_DAT_004205d0 + (float10)param_3);
        fVar10 = (float10)fcos((float10)fVar1);
        (&DAT_0046099c)[iVar2 * 5] =
             (float)(fVar10 * fVar11 * (float10)_DAT_004205d0 + (float10)param_4);
        iVar8 = extraout_EDX_00;
      }
      iVar8 = iVar8 + -1;
    } while (iVar8 != 0);
    param_5 = 0;
    puVar6 = &DAT_00460994 + iVar9 * 5;
    do {
      puVar7 = puVar6;
      if ((int)puVar6 < 0x467ec4) {
        iVar9 = iVar9 + 1;
        puVar6[-1] = param_1;
        fVar11 = (float10)_DAT_004206e0;
        *puVar6 = param_2;
        puVar6[3] = iVar4;
        puVar7 = puVar6 + 5;
        fVar10 = (float10)fsin((float10)param_5 * fVar11);
        puVar6[1] = (float)(fVar10 * (float10)_DAT_004206dc + (float10)param_3);
        fVar11 = (float10)fcos((float10)param_5 * fVar11);
        puVar6[2] = (float)(fVar11 * (float10)_DAT_004206dc + (float10)param_4);
      }
      param_5 = param_5 + 1;
      puVar6 = puVar7;
      DAT_004686f0 = iVar9;
    } while (param_5 < 100);
  }
  return;
}



/* 004095c0 FUN_004095c0 undefined __cdecl FUN_004095c0(undefined4 param_1, undefined4 param_2, float param_3, float param_4, undefined4 param_5) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl
FUN_004095c0(undefined4 param_1,undefined4 param_2,float param_3,float param_4,undefined4 param_5)

{
  float fVar1;
  int iVar2;
  int iVar3;
  uint uVar4;
  int iVar5;
  int iVar6;
  float10 fVar7;
  
  iVar6 = 100;
  iVar5 = DAT_004686ec;
  do {
    if (iVar5 < 0x6a4) {
      (&DAT_00453d4c)[iVar5 * 7] = 0x15;
      (&DAT_00453d38)[iVar5 * 7] = param_1;
      (&DAT_00453d3c)[iVar5 * 7] = param_2;
      (&DAT_00453d50)[iVar5 * 7] = param_5;
      uVar4 = FUN_004086f0(7);
      (&DAT_00453d48)[DAT_004686ec * 7] = uVar4;
      uVar4 = FUN_004086f0(0x7f);
      fVar1 = (float)(int)uVar4 * _DAT_004206f4;
      uVar4 = FUN_004086f0(0xff);
      iVar3 = DAT_004686ec;
      fVar7 = (float10)fsin((float10)fVar1);
      iVar5 = DAT_004686ec + 1;
      iVar2 = DAT_004686ec * 7;
      DAT_004686ec = iVar5;
      (&DAT_00453d40)[iVar2] =
           (float)((float10)param_3 * (float10)_DAT_004205a8 +
                  fVar7 * (float10)(int)(uVar4 + 0x32) * (float10)_DAT_004205d0);
      fVar7 = (float10)fcos((float10)fVar1);
      (&DAT_00453d44)[iVar3 * 7] =
           (float)((float10)param_4 * (float10)_DAT_004205a8 +
                  fVar7 * (float10)(int)(uVar4 + 0x32) * (float10)_DAT_004205d0);
    }
    else if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_Explode_ship___to_many_birds__ma_00422fd0);
      iVar5 = DAT_004686ec;
    }
    iVar6 = iVar6 + -1;
  } while (iVar6 != 0);
  return;
}



/* 004096f0 FUN_004096f0 undefined __cdecl FUN_004096f0(undefined4 param_1, undefined4 param_2, float param_3, float param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_004096f0(undefined4 param_1,undefined4 param_2,float param_3,float param_4)

{
  float fVar1;
  int iVar2;
  int iVar3;
  uint uVar4;
  undefined4 extraout_EDX;
  int iVar5;
  int iVar6;
  float10 fVar7;
  float10 fVar8;
  longlong lVar9;
  
  lVar9 = __ftol();
  iVar5 = (int)lVar9 * DAT_0043b428;
  lVar9 = __ftol();
  if (*(char *)((int)lVar9 + DAT_0043bddc + iVar5) != -0x80) {
    FUN_00411d80(DAT_004687e4);
    iVar6 = 0x15e;
    iVar5 = DAT_004686f8;
    do {
      if (iVar5 < 0x5dc) {
        (&DAT_00430508)[iVar5 * 7] = param_1;
        (&DAT_0043050c)[iVar5 * 7] = param_2;
        (&DAT_00430518)[iVar5 * 7] = 0xff;
        uVar4 = FUN_004086f0(0x7ff);
        fVar1 = (float)(int)uVar4 * _DAT_004206f0;
        uVar4 = FUN_004086f0(0x1ff);
        iVar3 = DAT_004686f8;
        iVar5 = DAT_004686f8 + 1;
        fVar7 = ((float10)(int)uVar4 + (float10)_DAT_004206f8) * (float10)_DAT_004205a8;
        fVar8 = (float10)fsin((float10)fVar1);
        iVar2 = DAT_004686f8 * 7;
        DAT_004686f8 = iVar5;
        (&DAT_00430510)[iVar2] = (float)(fVar8 * fVar7 * (float10)_DAT_004205d0 + (float10)param_3);
        fVar8 = (float10)fcos((float10)fVar1);
        (&DAT_00430514)[iVar3 * 7] =
             (float)(fVar8 * fVar7 * (float10)_DAT_004205d0 + (float10)param_4);
        (&DAT_00430520)[iVar3 * 7] = extraout_EDX;
        (&DAT_0043051c)[iVar3 * 7] = extraout_EDX;
      }
      iVar6 = iVar6 + -1;
    } while (iVar6 != 0);
  }
  return;
}



/* 00409820 FUN_00409820 undefined4 __cdecl FUN_00409820(undefined4 param_1, undefined4 param_2, int param_3, int param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00409820(undefined4 param_1,undefined4 param_2,int param_3,int param_4)

{
  int iVar1;
  uint uVar2;
  uint uVar3;
  int iVar4;
  int extraout_EDX;
  undefined4 uVar5;
  undefined4 extraout_EDX_00;
  
  if (param_4 == 0x13) {
    uVar5 = 0;
    iVar4 = DAT_004686f4;
    if (0 < param_3) {
      do {
        if (iVar4 < 0x5dc) {
          (&DAT_0043cf88)[iVar4 * 5] = uVar5;
          (&DAT_0043cf78)[iVar4 * 5] = param_1;
          (&DAT_0043cf7c)[iVar4 * 5] = param_2;
          uVar2 = FUN_004086f0(0xff);
          uVar3 = FUN_004086f0(0xff);
          (&DAT_0043cf80)[DAT_004686f4 * 5] =
               ((float)(int)uVar2 - (float)(int)uVar3) * _DAT_00420678;
          uVar2 = FUN_004086f0(0xff);
          uVar3 = FUN_004086f0(0xff);
          iVar4 = DAT_004686f4 + 1;
          iVar1 = DAT_004686f4 * 5;
          DAT_004686f4 = iVar4;
          (&DAT_0043cf84)[iVar1] = ((float)(int)uVar2 - (float)(int)uVar3) * _DAT_00420678;
          uVar5 = extraout_EDX_00;
        }
        param_3 = param_3 + -1;
      } while (param_3 != 0);
    }
  }
  else {
    iVar4 = DAT_004686ec;
    if (0 < param_3) {
      do {
        if (iVar4 < 0x5dc) {
          (&DAT_00453d4c)[iVar4 * 7] = param_4;
          (&DAT_00453d38)[iVar4 * 7] = param_1;
          (&DAT_00453d3c)[iVar4 * 7] = param_2;
          uVar2 = FUN_004086f0(0xff);
          (&DAT_00453d48)[DAT_004686ec * 7] = uVar2;
          uVar2 = FUN_004086f0(0xff);
          uVar3 = FUN_004086f0(0xff);
          (&DAT_00453d40)[DAT_004686ec * 7] =
               ((float)(int)uVar2 - (float)(int)uVar3) * _DAT_00420678;
          uVar2 = FUN_004086f0(0xff);
          uVar3 = FUN_004086f0(0xff);
          iVar4 = DAT_004686ec + 1;
          iVar1 = DAT_004686ec * 7;
          DAT_004686ec = iVar4;
          (&DAT_00453d44)[iVar1] = ((float)(int)uVar2 - (float)(int)uVar3) * _DAT_00420678;
          param_4 = extraout_EDX;
        }
        param_3 = param_3 + -1;
      } while (param_3 != 0);
      return 0;
    }
  }
  return 0;
}



/* 00409a10 FUN_00409a10 undefined4 __stdcall FUN_00409a10(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_00409a10(void)

{
  uint uVar1;
  uint uVar2;
  int *piVar3;
  int *piVar4;
  undefined4 *puVar5;
  undefined4 *puVar6;
  code *pcVar7;
  longlong lVar8;
  
  DAT_0043beb0 = ((int)DAT_0043beb0 < 1) - 1 & DAT_0043beb0;
  DAT_0043bfa0 = ((int)DAT_0043bfa0 < 1) - 1 & DAT_0043bfa0;
  if (DAT_0043b42c == 1) {
    FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * DAT_00460988 + 0xe4),DAT_0043bec0,
                 (undefined4 *)0x0);
    FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * DAT_00460988 + 0x7c),DAT_0043beb4,
                 (undefined4 *)0x0);
    FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * DAT_00460988 + 0x14),DAT_0043beb0,
                 (undefined4 *)0x0);
    FUN_0040aaf0((DAT_004220ac + -0xf) * DAT_00460988 + 0x14c,DAT_0043bec4,0);
    wsprintfA(&DAT_0043ba98,s__0042300c);
    _DAT_0043ba98 = 0x2d2d;
    DAT_0043ba9a = 0x2d;
    FUN_0040a280(0x1dc,DAT_004220ac + -0x16,0);
    wsprintfA(&DAT_0043ba98,s__00d_00423004,DAT_0043bebc);
    FUN_0040a280(0x240,DAT_004220ac + -0x16,0);
    if (DAT_004686c8 == '\x01') {
      lVar8 = __ftol();
      wsprintfA(&DAT_0043ba98,&DAT_00422ffc,(int)lVar8);
      FUN_0040a540(0x14,0x14,3,1,0xcb,0xc0,0,0,0);
      return 0;
    }
  }
  else if (DAT_00468744 == '\0') {
    if (DAT_0043b460 == '\x01') {
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x22) * DAT_00460988 + 0x77),DAT_0043bec0,
                   (undefined4 *)0x0);
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x22) * DAT_00460988 + 0x12),DAT_0043beb0,
                   (undefined4 *)0x0);
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x11) * DAT_00460988 + 0x12),DAT_0043beb4,
                   (undefined4 *)0x0);
      FUN_0040aaf0((DAT_004220ac + -0x11) * DAT_00460988 + 0x77,DAT_0043bec4,0);
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x22) * DAT_00460988 + 0x72 + DAT_004220a8 / 2),
                   DAT_0043bfb0,(undefined4 *)0x1);
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x22) * DAT_00460988 + 0xd + DAT_004220a8 / 2),
                   DAT_0043bfa0,(undefined4 *)0x1);
      FUN_0040a980((undefined4 *)((DAT_004220ac + -0x11) * DAT_00460988 + 0xd + DAT_004220a8 / 2),
                   DAT_0043bfa4,(undefined4 *)0x1);
      FUN_0040aaf0((DAT_004220ac + -0x11) * DAT_00460988 + 0x72 + DAT_004220a8 / 2,DAT_0043bfb4,1);
      wsprintfA(&DAT_0043ba98,s__0042300c);
      uVar2 = DAT_0043beb8;
      if (DAT_00422047 == '\0') {
        _DAT_0043ba98 = 0x2d2d;
        DAT_0043ba9a = 0x2d;
      }
      else if (0 < (int)DAT_0043beb8) {
        puVar5 = (undefined4 *)&DAT_0043ba98;
        for (uVar1 = DAT_0043beb8 >> 2; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar5 = 0x5e5e5e5e;
          puVar5 = puVar5 + 1;
        }
        for (uVar2 = uVar2 & 3; uVar2 != 0; uVar2 = uVar2 - 1) {
          *(undefined1 *)puVar5 = 0x5e;
          puVar5 = (undefined4 *)((int)puVar5 + 1);
        }
      }
      FUN_0040a280(0xf8,DAT_004220ac + -0x2a,0);
      wsprintfA(&DAT_0043ba98,s__00d_00423004,DAT_0043bebc);
      FUN_0040a280(0xfa,DAT_004220ac + -0x18,0);
      wsprintfA(&DAT_0043ba98,s__0042300c);
      uVar2 = DAT_0043bfa8;
      if (DAT_00422047 == '\0') {
        _DAT_0043ba98 = 0x2d2d;
        DAT_0043ba9a = 0x2d;
      }
      else if (0 < (int)DAT_0043bfa8) {
        puVar5 = (undefined4 *)&DAT_0043ba98;
        for (uVar1 = DAT_0043bfa8 >> 2; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar5 = 0x5e5e5e5e;
          puVar5 = puVar5 + 1;
        }
        for (uVar2 = uVar2 & 3; uVar2 != 0; uVar2 = uVar2 - 1) {
          *(undefined1 *)puVar5 = 0x5e;
          puVar5 = (undefined4 *)((int)puVar5 + 1);
        }
      }
      FUN_0040a280(DAT_004220a8 / 2 + 0xf3,DAT_004220ac + -0x2a,1);
      wsprintfA(&DAT_0043ba98,s__00d_00423004,DAT_0043bfac);
      FUN_0040a280(DAT_004220a8 / 2 + 0xf5,DAT_004220ac + -0x18,1);
      if (DAT_004686c8 == '\x01') {
        lVar8 = __ftol();
        wsprintfA(&DAT_0043ba98,&DAT_00422ffc,(int)lVar8);
        FUN_0040a540(0x14,0x14,2,1,0xcb,0xc0,0,0,0);
        FUN_0040a540(DAT_004220a8 / 2 + 0x14,0x14,2,1,0xcb,0xc0,0,0,0);
        return 0;
      }
    }
    else {
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0xea + 0xe4),DAT_0043bec0,(undefined4 *)0x0);
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0xea + 0x14),DAT_0043beb0,(undefined4 *)0x0);
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0xea + 0x7c),DAT_0043beb4,(undefined4 *)0x0);
      FUN_0040aaf0(DAT_00460988 * 0xea + 0x14c,DAT_0043bec4,0);
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0x1d8 + 0xe4),DAT_0043bfb0,(undefined4 *)0x1);
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0x1d8 + 0x14),DAT_0043bfa0,(undefined4 *)0x1);
      FUN_0040a980((undefined4 *)(DAT_00460988 * 0x1d8 + 0x7c),DAT_0043bfa4,(undefined4 *)0x1);
      FUN_0040aaf0(DAT_00460988 * 0x1d8 + 0x14c,DAT_0043bfb4,1);
      wsprintfA(&DAT_0043ba98,s__0042300c);
      uVar2 = DAT_0043beb8;
      if (DAT_00422047 == '\0') {
        _DAT_0043ba98 = 0x2d2d;
        DAT_0043ba9a = 0x2d;
      }
      else if (0 < (int)DAT_0043beb8) {
        puVar5 = (undefined4 *)&DAT_0043ba98;
        for (uVar1 = DAT_0043beb8 >> 2; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar5 = 0x5e5e5e5e;
          puVar5 = puVar5 + 1;
        }
        for (uVar2 = uVar2 & 3; uVar2 != 0; uVar2 = uVar2 - 1) {
          *(undefined1 *)puVar5 = 0x5e;
          puVar5 = (undefined4 *)((int)puVar5 + 1);
        }
      }
      FUN_0040a280(0x1dc,0xe2,0);
      wsprintfA(&DAT_0043ba98,s__00d_00423004,DAT_0043bebc);
      FUN_0040a280(0x240,0xe2,0);
      wsprintfA(&DAT_0043ba98,s__0042300c);
      uVar2 = DAT_0043bfa8;
      if (DAT_00422047 == '\0') {
        _DAT_0043ba98 = 0x2d2d;
        DAT_0043ba9a = 0x2d;
      }
      else if (0 < (int)DAT_0043bfa8) {
        puVar5 = (undefined4 *)&DAT_0043ba98;
        for (uVar1 = DAT_0043bfa8 >> 2; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar5 = 0x5e5e5e5e;
          puVar5 = puVar5 + 1;
        }
        for (uVar2 = uVar2 & 3; uVar2 != 0; uVar2 = uVar2 - 1) {
          *(undefined1 *)puVar5 = 0x5e;
          puVar5 = (undefined4 *)((int)puVar5 + 1);
        }
      }
      FUN_0040a280(0x1dc,0x1d0,1);
      wsprintfA(&DAT_0043ba98,s__00d_00423004,DAT_0043bfac);
      FUN_0040a280(0x240,0x1d0,1);
      if (DAT_004686c8 == '\x01') {
        lVar8 = __ftol();
        wsprintfA(&DAT_0043ba98,&DAT_00422ffc,(int)lVar8);
        FUN_0040a540(0x14,0x14,2,1,0xcb,0xc0,0,0,0);
        FUN_0040a540(0x14,0x104,2,1,0xcb,0xc0,0,0,1);
      }
    }
  }
  else {
    puVar5 = (undefined4 *)0x0;
    if (0 < DAT_0043b42c) {
      piVar3 = &DAT_0042997c;
      piVar4 = &DAT_0043beb4;
      do {
        FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * *piVar3 + 0xe4),piVar4[3],puVar5);
        FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * *piVar3 + 0x7c),*piVar4,puVar5);
        FUN_0040a980((undefined4 *)((DAT_004220ac + -0xf) * *piVar3 + 0x14),piVar4[-1],puVar5);
        FUN_0040aaf0((DAT_004220ac + -0xf) * *piVar3 + 0x14c,piVar4[4],(int)puVar5);
        pcVar7 = wsprintfA_exref;
        wsprintfA(&DAT_0043ba98,s__0042300c);
        uVar2 = DAT_0043beb8;
        if (DAT_00422047 == '\0') {
          _DAT_0043ba98 = 0x2d2d;
          DAT_0043ba9a = 0x2d;
        }
        else if (0 < (int)DAT_0043beb8) {
          puVar6 = (undefined4 *)&DAT_0043ba98;
          for (uVar1 = DAT_0043beb8 >> 2; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar6 = 0x5e5e5e5e;
            puVar6 = puVar6 + 1;
          }
          for (uVar2 = uVar2 & 3; pcVar7 = wsprintfA_exref, uVar2 != 0; uVar2 = uVar2 - 1) {
            *(undefined1 *)puVar6 = 0x5e;
            puVar6 = (undefined4 *)((int)puVar6 + 1);
          }
        }
        FUN_0040a280(0x1dc,DAT_004220ac + -0x16,(int)puVar5);
        (*pcVar7)(&DAT_0043ba98,s__00d_00423004,piVar4[2]);
        FUN_0040a280(0x240,DAT_004220ac + -0x16,(int)puVar5);
        if (DAT_004686c8 == '\x01') {
          lVar8 = __ftol();
          (*pcVar7)(&DAT_0043ba98,&DAT_00422ffc,(int)lVar8);
          FUN_0040a540(0x14,0x14,3,1,0xcb,0xc0,0,0,(int)puVar5);
        }
        puVar5 = (undefined4 *)((int)puVar5 + 1);
        piVar3 = piVar3 + 9;
        piVar4 = piVar4 + 0x3c;
      } while ((int)puVar5 < DAT_0043b42c);
      return 0;
    }
  }
  return 0;
}



/* 0040a280 FUN_0040a280 undefined __cdecl FUN_0040a280(int param_1, int param_2, int param_3) */

void __cdecl FUN_0040a280(int param_1,int param_2,int param_3)

{
  uint uVar1;
  int iVar2;
  int iVar3;
  byte bVar4;
  int iVar5;
  int iVar6;
  uint uVar7;
  byte bVar8;
  uint uVar9;
  uint *puVar10;
  uint *puVar11;
  int iVar12;
  undefined1 *puVar13;
  uint local_24;
  byte *local_1c;
  int local_10;
  
  iVar5 = param_3;
  bVar4 = DAT_00444cf0;
  uVar1 = (&DAT_0043b698)[DAT_00444cf0];
  iVar2 = (&DAT_0042997c)[param_3 * 9];
  iVar3 = (&DAT_00429980)[param_3 * 9];
  iVar6 = (param_2 + -1) * iVar2;
  local_24 = (uint)*(byte *)(param_1 + iVar6 + iVar3);
  if ((&DAT_00429978)[param_3 * 9] == 0x20) {
    local_24 = *(uint *)(iVar3 + (iVar6 + param_1) * 4);
  }
  param_3 = 0;
  if (DAT_0043ba98 != '\0') {
    local_1c = (byte *)&DAT_0043ba98;
    do {
      iVar6 = (uint)*local_1c * 4;
      uVar9 = (uint)(byte)(&DAT_00420172)[iVar6];
      local_10 = (byte)(&DAT_00420173)[iVar6] + 1;
      if ((&DAT_00429978)[iVar5 * 9] == 8) {
        if (local_10 != 0) {
          puVar13 = &DAT_00444cf0 +
                    (uint)(byte)(&DAT_00420170)[iVar6] + (uint)(byte)(&DAT_00420171)[iVar6] * 0xc0;
          iVar6 = iVar2 * param_2 + param_3 + iVar3 + param_1;
          do {
            iVar12 = 0;
            if (uVar9 != 0xffffffff) {
              do {
                bVar8 = puVar13[iVar12];
                if (puVar13[iVar12] == bVar4) {
                  bVar8 = (byte)local_24;
                }
                *(byte *)(iVar6 + iVar12) = bVar8;
                iVar12 = iVar12 + 1;
              } while (iVar12 < (int)(uVar9 + 1));
            }
            puVar13 = puVar13 + 0xc0;
            iVar6 = iVar6 + iVar2;
            local_10 = local_10 + -1;
          } while (local_10 != 0);
        }
      }
      else if (local_10 != 0) {
        puVar13 = &DAT_00444cf0 +
                  (uint)(byte)(&DAT_00420170)[iVar6] + (uint)(byte)(&DAT_00420171)[iVar6] * 0xc0;
        puVar11 = (uint *)(iVar3 + (iVar2 * param_2 + param_3 + param_1) * 4);
        do {
          iVar6 = 0;
          puVar10 = puVar11;
          if (uVar9 != 0xffffffff) {
            do {
              uVar7 = (&DAT_0043b698)[(byte)puVar13[iVar6]];
              if ((&DAT_0043b698)[(byte)puVar13[iVar6]] == uVar1) {
                uVar7 = local_24;
              }
              *puVar10 = uVar7;
              iVar6 = iVar6 + 1;
              puVar10 = puVar10 + 1;
            } while (iVar6 < (int)(uVar9 + 1));
          }
          puVar13 = puVar13 + 0xc0;
          puVar11 = puVar11 + iVar2;
          local_10 = local_10 + -1;
        } while (local_10 != 0);
      }
      param_3 = param_3 + 1 + uVar9;
      local_1c = local_1c + 1;
    } while (*local_1c != 0);
  }
  return;
}



/* 0040a460 FUN_0040a460 undefined __cdecl FUN_0040a460(int param_1, int param_2, uint param_3, int param_4, byte param_5, byte param_6, byte param_7) */

void __cdecl
FUN_0040a460(int param_1,int param_2,uint param_3,int param_4,byte param_5,byte param_6,byte param_7
            )

{
  int iVar1;
  byte bVar2;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  undefined1 *puVar8;
  uint uVar9;
  uint uVar3;
  
  iVar5 = 0;
  uVar9 = 0;
  if (DAT_0043ba98 != 0) {
    puVar8 = &DAT_0043ba98;
    bVar2 = DAT_0043ba98;
    do {
      uVar3 = (uint)bVar2;
      if (uVar9 < (byte)(&DAT_00420173)[uVar3 * 4]) {
        uVar9 = (uint)(byte)(&DAT_00420173)[uVar3 * 4];
      }
      bVar2 = puVar8[1];
      puVar8 = puVar8 + 1;
      iVar5 = iVar5 + 1 + (uint)(byte)(&DAT_00420172)[uVar3 * 4] + param_4;
    } while (bVar2 != 0);
  }
  iVar6 = (uVar9 + 1) * param_3 + param_2;
  iVar4 = param_2 + param_3 * -2;
  if (iVar4 < iVar6) {
    iVar7 = param_1 + param_3 * -2;
    iVar1 = iVar7;
    do {
      while (iVar1 < (int)(param_1 + (iVar5 + 1) * param_3)) {
        *(byte *)(DAT_00460988 * iVar4 + DAT_0042990c + -1 + iVar1 + 1) = param_7;
        iVar1 = iVar1 + 1;
      }
      iVar4 = iVar4 + 1;
      iVar1 = iVar7;
    } while (iVar4 < iVar6);
  }
  FUN_0040a540(param_1,param_2,param_3,param_4,param_5,param_6,param_7,0,0);
  return;
}



/* 0040a540 FUN_0040a540 undefined __cdecl FUN_0040a540(int param_1, int param_2, uint param_3, int param_4, byte param_5, byte param_6, byte param_7, byte param_8, int param_9) */

void __cdecl
FUN_0040a540(int param_1,int param_2,uint param_3,int param_4,byte param_5,byte param_6,byte param_7
            ,byte param_8,int param_9)

{
  byte bVar1;
  int iVar2;
  int iVar3;
  byte bVar4;
  int iVar5;
  undefined4 *puVar6;
  uint uVar7;
  uint uVar8;
  byte *pbVar9;
  byte *pbVar10;
  uint uVar11;
  undefined4 *puVar12;
  undefined4 *puVar13;
  byte *pbVar14;
  undefined4 *puVar15;
  byte *pbVar16;
  uint local_44;
  undefined1 *local_40;
  int local_3c;
  byte *local_38;
  uint local_30;
  int local_28;
  int local_14;
  
  bVar4 = DAT_00444cf0;
  local_3c = 0;
  iVar2 = (&DAT_00429980)[param_9 * 9];
  iVar3 = (&DAT_0042997c)[param_9 * 9];
  if (DAT_0043ba98 != '\0') {
    local_38 = (byte *)&DAT_0043ba98;
    do {
      iVar5 = (uint)*local_38 * 4;
      uVar8 = (uint)(byte)(&DAT_00420172)[iVar5];
      local_14 = (byte)(&DAT_00420173)[iVar5] + 1;
      if (local_14 != 0) {
        local_40 = &DAT_00444cf0 +
                   (uint)(byte)(&DAT_00420170)[iVar5] + (uint)(byte)(&DAT_00420171)[iVar5] * 0xc0;
        iVar5 = iVar3 * param_2 + local_3c;
        pbVar9 = (byte *)(iVar5 + iVar2 + param_1);
        puVar12 = (undefined4 *)(iVar2 + (iVar5 + param_1) * 4);
        do {
          local_28 = 0;
          pbVar10 = pbVar9;
          puVar13 = puVar12;
          if (uVar8 != 0xffffffff) {
            do {
              bVar1 = local_40[local_28];
              if ((bVar1 != bVar4) || (param_8 != 0)) {
                if (bVar1 == 0xcc) {
                  bVar1 = param_5;
                }
                if (bVar1 == 0xcd) {
                  bVar1 = param_6;
                }
                if ((param_8 & bVar1 == bVar4) != 0) {
                  bVar1 = param_7;
                }
                local_44 = (uint)bVar1;
                if ((&DAT_00429978)[param_9 * 9] == 8) {
                  if (0 < (int)param_3) {
                    local_30 = param_3;
                    pbVar14 = pbVar10;
                    do {
                      pbVar16 = pbVar14;
                      for (uVar7 = param_3 >> 2; uVar7 != 0; uVar7 = uVar7 - 1) {
                        *(uint *)pbVar16 = CONCAT22(CONCAT11(bVar1,bVar1),CONCAT11(bVar1,bVar1));
                        pbVar16 = pbVar16 + 4;
                      }
                      for (uVar7 = param_3 & 3; uVar7 != 0; uVar7 = uVar7 - 1) {
                        *pbVar16 = bVar1;
                        pbVar16 = pbVar16 + 1;
                      }
                      pbVar14 = pbVar14 + iVar3;
                      local_30 = local_30 - 1;
                    } while (local_30 != 0);
                  }
                }
                else if (0 < (int)param_3) {
                  puVar6 = puVar13;
                  uVar7 = param_3;
                  puVar15 = puVar13;
                  uVar11 = param_3;
                  do {
                    do {
                      *puVar6 = (&DAT_0043b698)[local_44];
                      uVar7 = uVar7 - 1;
                      puVar6 = puVar6 + 1;
                    } while (uVar7 != 0);
                    puVar6 = puVar15 + iVar3;
                    uVar11 = uVar11 - 1;
                    uVar7 = param_3;
                    puVar15 = puVar6;
                  } while (uVar11 != 0);
                }
              }
              local_28 = local_28 + 1;
              pbVar10 = pbVar10 + param_3;
              puVar13 = puVar13 + param_3;
            } while (local_28 < (int)(uVar8 + 1));
          }
          local_40 = local_40 + 0xc0;
          pbVar9 = pbVar9 + iVar3 * param_3;
          puVar12 = puVar12 + iVar3 * param_3;
          local_14 = local_14 + -1;
        } while (local_14 != 0);
      }
      local_3c = local_3c + (uVar8 + 1) * param_3 + param_4;
      local_38 = local_38 + 1;
    } while (*local_38 != 0);
  }
  return;
}



/* 0040a7b0 FUN_0040a7b0 undefined __cdecl FUN_0040a7b0(int param_1, int param_2, int param_3, int param_4, char param_5, char param_6, char param_7, char param_8) */

void __cdecl
FUN_0040a7b0(int param_1,int param_2,int param_3,int param_4,char param_5,char param_6,char param_7,
            char param_8)

{
  byte bVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  undefined1 *puVar5;
  int iVar6;
  int iVar7;
  char cVar8;
  int iVar9;
  uint uVar10;
  int iVar11;
  int iVar12;
  undefined1 *local_1c;
  int local_18;
  int local_14;
  char *local_10;
  int local_8;
  
  iVar3 = param_3;
  cVar2 = DAT_00444cf0;
  iVar9 = 0;
  local_14 = 0;
  if (DAT_0043ba98 != 0) {
    puVar5 = &DAT_0043ba98;
    bVar1 = DAT_0043ba98;
    do {
      iVar9 = iVar9 + ((byte)(&DAT_00420172)[(uint)bVar1 * 4] + 1) * param_3 + param_4;
      bVar1 = puVar5[1];
      puVar5 = puVar5 + 1;
    } while (bVar1 != 0);
    if (DAT_0043ba98 != 0) {
      local_10 = (char *)&DAT_0043ba98;
      iVar4 = DAT_00460988;
      do {
        iVar6 = *local_10 * 4;
        uVar10 = (uint)(byte)(&DAT_00420172)[iVar6];
        local_8 = (byte)(&DAT_00420173)[iVar6] + 1;
        if (local_8 != 0) {
          local_18 = param_2;
          local_1c = &DAT_00444cf0 +
                     (uint)(byte)(&DAT_00420170)[iVar6] + (uint)(byte)(&DAT_00420171)[iVar6] * 0xc0;
          do {
            iVar11 = local_18 * iVar4;
            iVar6 = 0;
            param_3 = 0;
            if (uVar10 != 0xffffffff) {
              do {
                cVar8 = local_1c[param_3];
                if ((cVar8 != cVar2) || (param_8 != '\0')) {
                  if (cVar8 == -0x34) {
                    cVar8 = param_5;
                  }
                  if (cVar8 == -0x33) {
                    cVar8 = param_6;
                  }
                  if ((cVar8 == cVar2) && (param_8 == '\0')) {
                    cVar8 = param_7;
                  }
                  iVar12 = 0;
                  if (0 < iVar3) {
                    do {
                      iVar7 = 0;
                      do {
                        iVar4 = iVar4 * iVar12 + iVar6 + DAT_0042990c + iVar7;
                        iVar7 = iVar7 + 1;
                        *(char *)(iVar4 + (iVar11 - iVar9) + local_14 + param_1) = cVar8;
                        iVar4 = DAT_00460988;
                      } while (iVar7 < iVar3);
                      iVar12 = iVar12 + 1;
                    } while (iVar12 < iVar3);
                  }
                }
                param_3 = param_3 + 1;
                iVar6 = iVar6 + iVar3;
              } while (param_3 < (int)(uVar10 + 1));
            }
            local_1c = local_1c + 0xc0;
            local_18 = local_18 + iVar3;
            local_8 = local_8 + -1;
          } while (local_8 != 0);
        }
        local_14 = local_14 + (uVar10 + 1) * iVar3 + param_4;
        local_10 = local_10 + 1;
      } while (*local_10 != '\0');
    }
  }
  return;
}



/* 0040a980 FUN_0040a980 undefined __cdecl FUN_0040a980(undefined4 * param_1, int param_2, undefined4 * param_3) */

void __cdecl FUN_0040a980(undefined4 *param_1,int param_2,undefined4 *param_3)

{
  int iVar1;
  int iVar2;
  undefined4 *puVar3;
  int iVar4;
  undefined4 *puVar5;
  undefined1 uVar6;
  int iVar7;
  int local_8;
  
  puVar3 = param_3;
  iVar4 = param_2 / 799;
  iVar1 = (&DAT_00429980)[(int)param_3 * 9];
  iVar2 = (&DAT_0042997c)[(int)param_3 * 9];
  iVar7 = 0xcb;
  local_8 = 6;
  puVar5 = param_1;
  if (0 < iVar4) {
    param_3 = (undefined4 *)(iVar1 + ((int)param_1 + iVar2 * 2) * 4);
    param_1 = (undefined4 *)(iVar1 + ((int)param_1 + iVar2) * 4);
    param_2 = iVar4;
    do {
      if ((&DAT_00429978)[(int)puVar3 * 9] == 8) {
        uVar6 = (undefined1)iVar7;
        *(undefined1 *)((int)puVar5 + iVar1) = uVar6;
        *(undefined1 *)((int)puVar5 + iVar1 + iVar2) = uVar6;
        *(undefined1 *)((int)puVar5 + iVar1 + iVar2 * 2) = uVar6;
      }
      else {
        *(undefined4 *)(iVar1 + (int)puVar5 * 4) = (&DAT_0043b698)[iVar7];
        *param_1 = (&DAT_0043b698)[iVar7];
        *param_3 = (&DAT_0043b698)[iVar7];
      }
      puVar5 = (undefined4 *)((int)puVar5 + 1);
      param_1 = param_1 + 1;
      param_3 = param_3 + 1;
      local_8 = local_8 + -1;
      if (local_8 == 0) {
        if (0xc3 < iVar7) {
          iVar7 = iVar7 + -1;
        }
        local_8 = 6;
      }
      param_2 = param_2 + -1;
    } while (param_2 != 0);
  }
  if (iVar4 < 0x52) {
    param_3 = (undefined4 *)(iVar1 + ((int)puVar5 + iVar2 * 2) * 4);
    param_1 = (undefined4 *)(iVar1 + ((int)puVar5 + iVar2) * 4);
    iVar4 = 0x52 - iVar4;
    do {
      if ((&DAT_00429978)[(int)puVar3 * 9] == 8) {
        *(undefined1 *)((int)puVar5 + iVar1) = 0xc0;
        *(undefined1 *)((int)puVar5 + iVar1 + iVar2) = 0xc0;
        *(undefined1 *)((int)puVar5 + iVar1 + iVar2 * 2) = 0xc0;
      }
      else {
        *(undefined4 *)(iVar1 + (int)puVar5 * 4) = DAT_0043b998;
        *param_1 = DAT_0043b998;
        *param_3 = DAT_0043b998;
      }
      param_1 = param_1 + 1;
      puVar5 = (undefined4 *)((int)puVar5 + 1);
      param_3 = param_3 + 1;
      iVar4 = iVar4 + -1;
    } while (iVar4 != 0);
  }
  return;
}



/* 0040aaf0 FUN_0040aaf0 undefined __cdecl FUN_0040aaf0(int param_1, int param_2, int param_3) */

void __cdecl FUN_0040aaf0(int param_1,int param_2,int param_3)

{
  int iVar1;
  int iVar2;
  int iVar3;
  undefined4 *puVar4;
  int iVar5;
  int iVar6;
  undefined1 uVar7;
  int iVar8;
  undefined4 *puVar9;
  
  iVar3 = param_3;
  iVar6 = param_1;
  iVar8 = 0xcb;
  iVar1 = (&DAT_00429980)[param_3 * 9];
  iVar2 = (&DAT_0042997c)[param_3 * 9];
  param_1 = 0;
  do {
    if (param_2 / 0x3333 <= param_1) {
      iVar8 = -0x40;
    }
    param_3 = 0xe;
    puVar9 = (undefined4 *)(iVar1 + (iVar6 + iVar2 * 2) * 4);
    puVar4 = (undefined4 *)(iVar1 + (iVar6 + iVar2) * 4);
    do {
      iVar5 = iVar6;
      if ((&DAT_00429978)[iVar3 * 9] == 8) {
        uVar7 = (undefined1)iVar8;
        *(undefined1 *)(iVar5 + iVar1) = uVar7;
        *(undefined1 *)(iVar5 + iVar2 + iVar1) = uVar7;
        *(undefined1 *)(iVar5 + iVar2 * 2 + iVar1) = uVar7;
      }
      else {
        *(undefined4 *)(iVar1 + iVar5 * 4) = (&DAT_0043b698)[iVar8];
        *puVar4 = (&DAT_0043b698)[iVar8];
        *puVar9 = (&DAT_0043b698)[iVar8];
      }
      puVar4 = puVar4 + 1;
      puVar9 = puVar9 + 1;
      param_3 = param_3 + -1;
      iVar6 = iVar5 + 1;
    } while (param_3 != 0);
    iVar6 = iVar5 + 4;
    iVar8 = iVar8 + -2;
    param_1 = param_1 + 1;
  } while (param_1 < 5);
  return;
}



/* 0040abc0 FUN_0040abc0 char * __cdecl FUN_0040abc0(int param_1) */

char * __cdecl FUN_0040abc0(int param_1)

{
  if (param_1 < -0x7789fe5b) {
    if (param_1 == -0x7789fe5c) {
      return s_DDERR_SURFACEALREADYDEPENDENT___A_00424698;
    }
    if (param_1 < -0x7789ff2b) {
      if (param_1 == -0x7789ff2c) {
        return s_DDERR_NOCOOPERATIVELEVELSET___A_c_004252a8;
      }
      if (param_1 < -0x7789ffa5) {
        if (param_1 == -0x7789ffa6) {
          return s_DDERR_HEIGHTALIGN___The_height_o_00425748;
        }
        if (param_1 < -0x7ff8fff1) {
          if (param_1 == -0x7ff8fff2) {
            return s_DDERR_OUTOFMEMORY___DirectDraw_d_004259a8;
          }
          if (param_1 < -0x7ffbfeab) {
            if (param_1 == -0x7ffbfeac) {
              return s_The_device_or_device_instance_is_00425af0;
            }
            if (param_1 == -0x7fffbfff) {
              return s_DDERR_UNSUPPORTED___The_operatio_00425b34;
            }
            if (param_1 == -0x7fffbffe) {
              return s_The_specified_interface_is_not_s_00425b68;
            }
            if (param_1 == -0x7fffbffb) {
              return s_DDERR_GENERIC___There_is_an_unde_00425ba0;
            }
          }
          else {
            if (param_1 == -0x7ffbfe10) {
              return s_DDERR_NOTINITIALIZED___An_attemp_00425a00;
            }
            if (param_1 == -0x7ffbfdf7) {
              return s_The_operation_could_not_be_compl_00425aa0;
            }
          }
        }
        else if (param_1 < -0x7789ffeb) {
          if (param_1 == -0x7789ffec) {
            return s_DDERR_CANNOTDETACHSURFACE___A_su_00425850;
          }
          if (param_1 == -0x7ff8ffa9) {
            return s_DDERR_INVALIDPARAMS___One_or_mor_004258b0;
          }
          if (param_1 == -0x7789fffb) {
            return s_DDERR_ALREADYINITIALIZED___The_o_00425908;
          }
          if (param_1 == -0x7789fff6) {
            return s_DDERR_CANNOTATTACHSURFACE___A_su_00425950;
          }
        }
        else {
          if (param_1 == -0x7789ffd8) {
            return s_DDERR_CURRENTLYNOTAVAIL___No_sup_004257b0;
          }
          if (param_1 == -0x7789ffc9) {
            return s_DDERR_EXCEPTION___An_exception_w_004257f0;
          }
        }
      }
      else {
        switch(param_1) {
        case -0x7789ffa1:
          return s_DDERR_INCOMPATIBLEPRIMARY___The_p_004256d0;
        case -0x7789ff9c:
          return s_DDERR_INVALIDCAPS___One_or_more_o_00425668;
        case -0x7789ff92:
          return s_DDERR_INVALIDCLIPLIST___DirectDr_00425618;
        case -0x7789ff88:
          return s_DDERR_INVALIDMODE___DirectDraw_d_004255d0;
        case -0x7789ff7e:
          return s_DDERR_INVALIDOBJECT___DirectDraw_00425570;
        case -0x7789ff6f:
          return s_DDERR_INVALIDPIXELFORMAT___The_p_00425528;
        case -0x7789ff6a:
          return s_DDERR_INVALIDRECT___The_provided_004254f0;
        case -0x7789ff60:
          return s_DDERR_LOCKEDSURFACES___One_or_mo_00425488;
        case -0x7789ff56:
          return s_DDERR_NO3D___No_3D_hardware_or_e_0042544c;
        case -0x7789ff4c:
          return s_DDERR_NOALPHAHW___No_alpha_accel_004253d0;
        case -0x7789ff33:
          return s_DDERR_NOCLIPLIST___No_clip_list_i_004253a0;
        case -0x7789ff2e:
          return s_DDERR_NOCOLORCONVHW___The_operat_00425328;
        }
      }
    }
    else {
      switch(param_1) {
      case -0x7789ff29:
        return s_DDERR_NOCOLORKEY___The_surface_d_00425210;
      case -0x7789ff24:
        return s_DDERR_NOCOLORKEYHW___The_operati_00425190;
      case -0x7789ff22:
        return s_DDERR_NODIRECTDRAWSUPPORT___Dire_00425130;
      case -0x7789ff1f:
        return s_DDERR_NOEXCLUSIVEMODE___The_oper_004250a0;
      case -0x7789ff1a:
        return s_DDERR_NOFLIPHW___Flipping_visibl_0042505c;
      case -0x7789ff10:
        return s_DDERR_NOGDI___No_GDI_is_present__00425038;
      case -0x7789ff06:
        return s_DDERR_NOMIRRORHW___The_operation_00424fc8;
      case -0x7789ff01:
        return s_DDERR_NOTFOUND___The_requested_i_00424b68;
      case -0x7789fefc:
        return s_DDERR_NOOVERLAYHW___The_operatio_00424f58;
      case -0x7789fee8:
        return s_DDERR_NORASTEROPHW___The_operati_00424ed0;
      case -0x7789fede:
        return s_DDERR_NOROTATIONHW___The_operati_00424e60;
      case -0x7789feca:
        return s_DDERR_NOSTRETCHHW___The_operatio_00424df0;
      case -0x7789fec4:
        return s_DDERR_NOT4BITCOLOR___The_DirectD_00424d58;
      case -0x7789fec3:
        return s_DDERR_NOT4BITCOLORINDEX___The_Di_00424cb0;
      case -0x7789fec0:
        return s_DDERR_NOT8BITCOLOR___The_DirectD_00424c18;
      case -0x7789feb6:
        return s_DDERR_NOTEXTUREHW___The_operatio_00424ba0;
      case -0x7789feb1:
        return s_DDERR_NOVSYNCHW___The_operation_c_00424ae0;
      case -0x7789feac:
        return s_DDERR_NOZBUFFERHW___The_operatio_00424a20;
      case -0x7789fea2:
        return s_DDERR_NOZOVERLAYHW___The_overlay_00424988;
      case -0x7789fe98:
        return s_DDERR_OUTOFCAPS___The_hardware_n_00424928;
      case -0x7789fe84:
        return s_DDERR_OUTOFVIDEOMEMORY___DirectD_004248c0;
      case -0x7789fe82:
        return s_DDERR_OVERLAYCANTCLIP___The_hard_00424878;
      case -0x7789fe80:
        return s_DDERR_OVERLAYCOLORKEYONLYONEACTI_00424808;
      case -0x7789fe7d:
        return s_DDERR_PALETTEBUSY___Access_to_th_004247a0;
      case -0x7789fe70:
        return s_DDERR_COLORKEYNOTSET___No_source_00425258;
      case -0x7789fe66:
        return s_DDERR_SURFACEALREADYATTACHED___A_00424720;
      }
    }
  }
  else if (param_1 < -0x7789fdc1) {
    if (param_1 == -0x7789fdc2) {
      return s_DDERR_BLTFASTCANTCLIP___A_Direct_00423aa8;
    }
    switch(param_1) {
    case -0x7789fe52:
      return s_DDERR_SURFACEBUSY___Access_to_th_00423fb8;
    case -0x7789fe4d:
      return s_DDERR_CANTLOCKSURFACE___Access_t_00424610;
    case -0x7789fe48:
      return s_DDERR_SURFACEISOBSCURED___Access_00423f58;
    case -0x7789fe3e:
      return s_DDERR_SURFACELOST___Access_to_th_00423e80;
    case -0x7789fe34:
      return s_DDERR_SURFACENOTATTACHED___The_r_00423e38;
    case -0x7789fe2a:
      return s_DDERR_TOOBIGHEIGHT___The_height_r_00423df0;
    case -0x7789fe20:
      return s_DDERR_TOOBIGSIZE___The_size_requ_00423d78;
    case -0x7789fe16:
      return s_DDERR_TOOBIGWIDTH___The_width_re_00423d30;
    case -0x7789fe02:
      return s_DDERR_UNSUPPORTEDFORMAT___The_Fo_00423cd8;
    case -0x7789fdf8:
      return s_DDERR_UNSUPPORTEDMASK___The_bitm_00423c70;
    case -0x7789fde7:
      return s_DDERR_VERTICALBLANKINPROGRESS___A_00423c28;
    case -0x7789fde4:
      return s_DDERR_WASSTILLDRAWING___The_prev_00423ba8;
    case -0x7789fdd0:
      return s_DDERR_XALIGN___The_provided_rect_00423b48;
    case -0x7789fdcf:
      return s_DDERR_INVALIDDIRECTDRAWGUID___Th_00424330;
    case -0x7789fdce:
      return s_DDERR_DIRECTDRAWALREADYCREATED___00424500;
    case -0x7789fdcd:
      return s_DDERR_NODIRECTDRAWHW___Hardware__00424250;
    case -0x7789fdcc:
      return s_DDERR_PRIMARYSURFACEALREADYEXIST_00424088;
    case -0x7789fdcb:
      return s_DDERR_NOEMULATION___Software_emu_00424214;
    case -0x7789fdca:
      return s_DDERR_REGIONTOOSMALL___The_regio_00424020;
    case -0x7789fdc9:
      return s_DDERR_CLIPPERISUSINGHWND___An_at_00424580;
    case -0x7789fdc8:
      return s_DDERR_NOCLIPPERATTACHED___No_Dir_004242d0;
    case -0x7789fdc7:
      return s_DDERR_NOHWND___Clipper_notificat_00424180;
    case -0x7789fdc6:
      return s_DDERR_HWNDSUBCLASSED___DirectDra_004243c8;
    case -0x7789fdc5:
      return s_DDERR_HWNDALREADYSET___The_Direc_00424458;
    case -0x7789fdc4:
      return s_DDERR_NOPALETTEATTACHED___No_pal_00424130;
    case -0x7789fdc3:
      return s_DDERR_NOPALETTEHW___There_is_no_h_004240e0;
    }
  }
  else if (param_1 < -0x7789fd89) {
    if (param_1 == -0x7789fd8a) {
      return s_DDERR_NONONLOCALVIDMEM___An_atte_00423298;
    }
    switch(param_1) {
    case -0x7789fdc1:
      return s_DDERR_NOBLTHW___No_blitter_hardw_0042376c;
    case -0x7789fdc0:
      return s_DDERR_NODDROPSHW___No_DirectDraw_004236e0;
    case -0x7789fdbf:
      return s_DDERR_OVERLAYNOTVISIBLE___The_ID_004233d8;
    case -0x7789fdbe:
      return s_DDERR_NOOVERLAYDEST___The_IDirec_00423598;
    case -0x7789fdbd:
      return s_DDERR_INVALIDPOSITION___The_posi_00423818;
    case -0x7789fdbc:
      return s_DDERR_NOTAOVERLAYSURFACE___An_ov_00423540;
    case -0x7789fdbb:
      return s_DDERR_EXCLUSIVEMODEALREADYSET___A_004238e0;
    case -0x7789fdba:
      return s_DDERR_NOTFLIPPABLE___An_attempt_h_004234e8;
    case -0x7789fdb9:
      return s_DDERR_CANTDUPLICATE___Primary_an_004239e8;
    case -0x7789fdb8:
      return s_DDERR_NOTLOCKED___An_attempt_is_m_00423498;
    case -0x7789fdb7:
      return s_DDERR_CANTCREATEDC___Windows_can_00423a58;
    case -0x7789fdb6:
      return s_DDERR_NODC___No_DC_has_ever_been_00423730;
    case -0x7789fdb5:
      return s_DDERR_WRONGMODE___This_surface_c_00423328;
    case -0x7789fdb4:
      return s_DDERR_IMPLICITLYCREATED___The_su_00423878;
    case -0x7789fdb3:
      return s_DDERR_NOTPALETTIZED___The_surfac_00423448;
    case -0x7789fdb2:
      return s_DDERR_UNSUPPORTEDMODE___The_disp_00423388;
    case -0x7789fdb1:
      return s_DDERR_NOMIPMAPHW___The_operation_00423660;
    case -0x7789fdb0:
      return s_DDERR_INVALIDSURFACETYPE___The_r_004237a0;
    case -0x7789fd94:
      return s_DDERR_DCALREADYCREATED___A_devic_00423958;
    }
  }
  else if (param_1 < -0x7789fd4d) {
    if (param_1 == -0x7789fd4e) {
      return s_DDERR_MOREDATA___There_is_more_d_00423098;
    }
    if (param_1 == -0x7789fd80) {
      return s_DDERR_CANTPAGELOCK___An_attempt_t_004230f8;
    }
    if (param_1 == -0x7789fd6c) {
      return s_DDERR_CANTPAGEUNLOCK___An_attemp_00423190;
    }
    if (param_1 == -0x7789fd58) {
      return s_DDERR_NOTPAGELOCKED___An_attempt_00423230;
    }
  }
  else {
    if (param_1 == -0x7789fd49) {
      return s_DDERR_VIDEONOTACTIVE___The_video_00423018;
    }
    if (param_1 == 0) {
      return s_DD_OK_0042304c;
    }
  }
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_Unknown_DS_DD_D3D_App_Error__d__00423070);
  }
  return s_Unknown_DS_DD_D3D_App_Error_00423054;
}



/* 0040b330 FUN_0040b330 float10 __stdcall FUN_0040b330(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 FUN_0040b330(void)

{
  longlong lVar1;
  
  lVar1 = __ftol();
  return (float10)(int)lVar1 * (float10)_DAT_004206fc;
}



/* 0040b350 FUN_0040b350 undefined4 __stdcall FUN_0040b350(void) */

undefined4 FUN_0040b350(void)

{
  undefined1 *puVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  undefined1 *puVar6;
  undefined1 *puVar7;
  longlong lVar8;
  undefined1 *local_8;
  int local_4;
  
  iVar4 = 0;
  if (0 < DAT_0043b42c) {
    local_8 = &DAT_0043c5e0;
    do {
      lVar8 = __ftol();
      iVar5 = (int)lVar8 + -0xc;
      lVar8 = __ftol();
      iVar2 = (int)lVar8 + -0xc;
      iVar3 = DAT_0043b428 * iVar2 + DAT_0043bddc;
      (&DAT_00453cf4)[iVar4] = iVar5;
      (&DAT_00453d14)[iVar4] = iVar2;
      iVar3 = iVar3 + iVar5;
      local_4 = 0x18;
      puVar7 = local_8;
      do {
        iVar2 = 0;
        puVar6 = puVar7;
        do {
          puVar1 = (undefined1 *)(iVar3 + iVar2);
          iVar2 = iVar2 + 1;
          *puVar6 = *puVar1;
          puVar6 = puVar6 + 0x18;
        } while (iVar2 < 0x18);
        iVar3 = iVar3 + DAT_0043b428;
        puVar7 = puVar7 + 1;
        local_4 = local_4 + -1;
      } while (local_4 != 0);
      iVar4 = iVar4 + 1;
      local_8 = local_8 + 0x240;
    } while (iVar4 < DAT_0043b42c);
  }
  return 0;
}



/* 0040b410 FUN_0040b410 undefined4 __stdcall FUN_0040b410(void) */

undefined4 FUN_0040b410(void)

{
  undefined1 uVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  undefined1 *puVar5;
  undefined1 *puVar6;
  int iVar7;
  int iVar8;
  int local_c;
  undefined1 *local_8;
  
  local_c = 0;
  if (0 < DAT_0043b42c) {
    local_8 = &DAT_0043c5e0;
    do {
      iVar2 = (&DAT_00453cf4)[local_c];
      iVar3 = (&DAT_00453d14)[local_c];
      iVar8 = 0;
      puVar6 = local_8;
      do {
        iVar4 = 0;
        puVar5 = puVar6;
        do {
          uVar1 = *puVar5;
          iVar7 = (iVar8 + iVar3) * DAT_0043b428 + DAT_0043bddc + iVar4;
          iVar4 = iVar4 + 1;
          puVar5 = puVar5 + 0x18;
          *(undefined1 *)(iVar7 + iVar2) = uVar1;
        } while (iVar4 < 0x18);
        iVar8 = iVar8 + 1;
        puVar6 = puVar6 + 1;
      } while (iVar8 < 0x18);
      local_c = local_c + 1;
      local_8 = local_8 + 0x240;
    } while (local_c < DAT_0043b42c);
  }
  return 0;
}



/* 0040b4b0 FUN_0040b4b0 undefined4 __stdcall FUN_0040b4b0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_0040b4b0(void)

{
  char *pcVar1;
  int iVar2;
  int iVar3;
  uint uVar4;
  int iVar5;
  int extraout_EDX;
  int local_8;
  
  iVar2 = FUN_0040b580(DAT_0043b428 - 1);
  iVar3 = FUN_0040b580(DAT_0043b494 - 1);
  if ((*(char *)(DAT_0043b428 * iVar3 + DAT_0043bddc + iVar2) == '\x01') &&
     (uVar4 = FUN_004086f0(7), (int)uVar4 < 2)) {
    iVar3 = DAT_0043b428 * extraout_EDX + DAT_0043bddc;
    iVar5 = iVar3 + iVar2;
    local_8 = extraout_EDX;
    if (*(char *)(iVar3 + iVar2) == '\x01') {
      do {
        if (DAT_0043b494 + -0xc <= local_8) break;
        pcVar1 = (char *)(iVar5 + DAT_0043b428);
        iVar5 = iVar5 + DAT_0043b428;
        local_8 = local_8 + 1;
      } while (*pcVar1 == '\x01');
    }
    iVar3 = 0x13;
    uVar4 = FUN_004086f0(3);
    FUN_00409820((float)iVar2,(float)local_8 - _DAT_00420648,uVar4,iVar3);
  }
  return 0;
}



/* 0040b580 FUN_0040b580 undefined __cdecl FUN_0040b580(uint param_1) */

void __cdecl FUN_0040b580(uint param_1)

{
  uint uVar1;
  uint uVar2;
  uint extraout_EDX;
  
  uVar2 = 0;
  for (uVar1 = param_1; uVar1 != 0; uVar1 = (int)uVar1 >> 1) {
    uVar2 = uVar2 | uVar1;
  }
  do {
    uVar1 = FUN_004086f0(uVar2);
    uVar2 = extraout_EDX;
  } while ((int)param_1 < (int)uVar1);
  return;
}



/* 0040b5b0 FUN_0040b5b0 undefined __cdecl FUN_0040b5b0(undefined1 param_1, undefined1 param_2, undefined1 param_3) */

void __cdecl FUN_0040b5b0(undefined1 param_1,undefined1 param_2,undefined1 param_3)

{
  undefined1 *puVar1;
  
  puVar1 = &DAT_00460379;
  do {
    puVar1[-1] = param_1;
    *puVar1 = param_2;
    puVar1[1] = param_3;
    puVar1 = puVar1 + 4;
  } while ((int)puVar1 < 0x460779);
  FUN_004039b0(DAT_00468770,0);
  FUN_004039b0(DAT_00468768,0);
  FUN_004039b0(DAT_00468760,0);
  DAT_0043bdd0 = (**(code **)(*DAT_00468758 + 0x18))(DAT_00468758,0,0,0x100,&DAT_00460378);
  if ((DAT_004686e4 != (int *)0x0) && (DAT_0043bdd0 != 0)) {
    FUN_0040abc0(DAT_0043bc98);
    FUN_004142de(DAT_004686e4,(byte *)s_SetEntries____s_00425bd8);
    return;
  }
  return;
}



/* 0040b660 FUN_0040b660 undefined __stdcall FUN_0040b660(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040b660(void)

{
  DAT_0043be24 = 0;
  DAT_0043be28 = 0;
  DAT_0043be2c = 0x43340000;
  DAT_0043bec0 = 0xffff;
  DAT_0043bec4 = 0xffff;
  DAT_0043beb0 = 0xffff;
  DAT_0043beb4 = 0xffff;
  DAT_0043bebc = 0;
  DAT_0043beb8 = 4;
  DAT_0043be3c = 0;
  DAT_0043bec8 = 1;
  DAT_0043be30 = 0;
  DAT_0043be34 = 0;
  DAT_0043bed4 = 1;
  DAT_0043bed8 = 1;
  DAT_0043bed0 = 0;
  DAT_0043bee4 = 0;
  DAT_0043be38 = 0;
  DAT_0043bee5 = 1;
  DAT_0043bee6 = 0;
  DAT_0043bedc = 0xc1;
  DAT_0043bee0 = 0xc2;
  DAT_0043bf14 = 0;
  DAT_0043bf18 = 0;
  DAT_0043bfb0 = 0xffff;
  DAT_0043bfb4 = 0xffff;
  DAT_0043bfa0 = 0xffff;
  DAT_0043bfa4 = 0xffff;
  DAT_0043bfac = 0;
  DAT_0043bfa8 = 4;
  DAT_0043bf2c = 0;
  _DAT_0043bf1c = 0x43340000;
  _DAT_0043bfb8 = 1;
  _DAT_0043bf20 = 0;
  _DAT_0043bf24 = 0;
  _DAT_0043bfc4 = 1;
  _DAT_0043bfc8 = 1;
  _DAT_0043bfc0 = 0;
  DAT_0043bfd4 = 0;
  _DAT_0043bf28 = 0;
  DAT_0043bfd5 = 1;
  DAT_0043bfd6 = 0;
  DAT_0043bfcc = 0xcb;
  DAT_0043bfd0 = 0xfd;
  _DAT_0043c0bc = 0xd7;
  _DAT_0043c0c0 = 0xe2;
  DAT_004686ec = 0;
  DAT_004686f0 = 0;
  DAT_004686f4 = 0;
  DAT_004686f8 = 0;
  DAT_00468700 = 0;
  DAT_004686c8 = 0;
  DAT_0043be00 = 0;
  return;
}



/* 0040b7d0 FUN_0040b7d0 undefined __stdcall FUN_0040b7d0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040b7d0(void)

{
  FUN_00411e20(DAT_004687bc);
  FUN_00411e20(DAT_004687c0);
  FUN_00411e20(DAT_004687f4);
  FUN_00411e20(DAT_00468814);
  FUN_00411e20(DAT_004687dc);
  DAT_0046871c = 0;
  _DAT_00468720 = 0;
  return;
}



/* 0040b820 FUN_0040b820 undefined __stdcall FUN_0040b820(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040b820(void)

{
  float fVar1;
  char cVar2;
  byte bVar3;
  float fVar4;
  double dVar5;
  bool bVar6;
  bool bVar7;
  uint uVar8;
  uint uVar9;
  int iVar10;
  int iVar11;
  int iVar12;
  int extraout_EDX;
  int iVar13;
  undefined4 *puVar14;
  int iVar15;
  int iVar16;
  int iVar17;
  float10 extraout_ST0;
  float10 fVar18;
  longlong lVar19;
  longlong lVar20;
  int *piVar21;
  int local_30;
  int local_2c;
  int local_28;
  undefined1 *local_24;
  int local_8;
  
  bVar7 = false;
  local_30 = 0;
  if (0 < DAT_0043b42c) {
    do {
      iVar16 = local_30 * 0xf0;
      if ((float)(&DAT_0043be3c)[local_30 * 0x3c] <= _DAT_0042062c) {
        (&DAT_0043be08)[local_30 * 0x3c] =
             _DAT_00422084 * (float)(&DAT_0043be10)[local_30 * 0x3c] +
             (float)(&DAT_0043be1c)[local_30 * 0x3c];
        (&DAT_0043be0c)[local_30 * 0x3c] =
             _DAT_00422084 * (float)(&DAT_0043be14)[local_30 * 0x3c] +
             (float)(&DAT_0043be20)[local_30 * 0x3c];
        fVar1 = _DAT_0042208c * (float)(&DAT_0043be10)[local_30 * 0x3c];
        fVar4 = _DAT_0042208c * (float)(&DAT_0043be14)[local_30 * 0x3c];
        (&DAT_0043be10)[local_30 * 0x3c] = fVar1;
        (&DAT_0043be14)[local_30 * 0x3c] = fVar4 + _DAT_00422088;
        lVar19 = __ftol();
        iVar15 = (int)lVar19 + -0xc;
        lVar19 = __ftol();
        iVar13 = (int)lVar19 + -0xc;
        lVar20 = __ftol();
        iVar11 = DAT_0043b428;
        iVar17 = 0;
        bVar6 = false;
        local_28 = 0;
        iVar10 = DAT_0043b428 * iVar13 + DAT_0043bddc + iVar15;
        local_2c = 0;
        bVar3 = 0;
        local_24 = &DAT_00444cf0 + ((uint)lVar20 & 7) * 0x18 + ((int)(uint)lVar20 >> 3) * 0x1200;
        do {
          iVar12 = 0;
          do {
            if ((local_24[iVar12] != DAT_00444cf0) && (0x7f < *(byte *)(iVar10 + iVar12))) {
              bVar6 = true;
              local_2c = iVar17;
              local_28 = iVar12;
              bVar3 = *(byte *)(iVar10 + iVar12);
            }
            iVar12 = iVar12 + 1;
          } while (iVar12 < 0x18);
          iVar17 = iVar17 + 1;
          local_24 = local_24 + 0xc0;
          iVar10 = iVar10 + DAT_0043b428;
        } while (iVar17 < 0x18);
        cVar2 = *(char *)(((int)lVar19 + 8) * DAT_0043b428 + DAT_0043bddc + 0xc + iVar15);
        if (bVar6) {
          (&DAT_0043be40)[local_30 * 0x3c] = (float)(local_28 + -0xc);
          (&DAT_0043be44)[local_30 * 0x3c] = (float)(local_2c + -0xc);
        }
        (&DAT_0043bee6)[iVar16] = 0;
        if (((cVar2 == -0x7d || cVar2 == -0x7f) || cVar2 == -0x7e) &&
           (ABS((float)(&DAT_0043be2c)[local_30 * 0x3c] - _DAT_00420604) < (float)_DAT_00420750)) {
          (&DAT_0043bee6)[iVar16] = 1;
        }
        if ((ABS((float)(&DAT_0043be2c)[local_30 * 0x3c] - _DAT_00420604) < (float)_DAT_00420750) &&
           (ABS(extraout_ST0) < (float10)_DAT_00420748)) {
          if (cVar2 == -0x7f || cVar2 == -0x7e) {
            lVar19 = __ftol();
            (&DAT_0043bec0)[local_30 * 0x3c] = (int)lVar19;
            lVar20 = __ftol();
            (&DAT_0043bec4)[local_30 * 0x3c] = (int)lVar20;
            if (((int)lVar19 < 0xffff) || ((int)lVar20 < 0xffff)) {
              bVar7 = true;
              (&DAT_0043be14)[local_30 * 0x3c] = 0;
            }
          }
          if ((&DAT_0043bee6)[iVar16] != '\0') {
            (&DAT_0043be28)[local_30 * 0x3c] = 0;
            lVar19 = __ftol();
            (&DAT_0043beb4)[local_30 * 0x3c] = (int)lVar19;
            lVar20 = __ftol();
            (&DAT_0043be10)[local_30 * 0x3c] = -fVar1;
            (&DAT_0043beb0)[local_30 * 0x3c] = (int)lVar20;
            if (((int)lVar19 < 0xffff) || ((int)lVar20 < 0xffff)) {
              bVar7 = true;
              (&DAT_0043be14)[local_30 * 0x3c] = 0;
            }
          }
        }
        if (bVar6) {
          fVar1 = (float)(&DAT_0043be24)[local_30 * 0x3c] * _DAT_0042073c;
          (&DAT_0043be08)[local_30 * 0x3c] = (&DAT_0043be1c)[local_30 * 0x3c];
          (&DAT_0043be10)[local_30 * 0x3c] = fVar1;
          fVar1 = (float)(&DAT_0043be28)[local_30 * 0x3c] * _DAT_0042073c;
          (&DAT_0043be0c)[local_30 * 0x3c] = (&DAT_0043be20)[local_30 * 0x3c];
          (&DAT_0043be14)[local_30 * 0x3c] = fVar1;
          if ((float)(&DAT_0043be18)[local_30 * 0x3c] != (float)(&DAT_0043be2c)[local_30 * 0x3c]) {
            if (0xc < local_28) {
              (&DAT_0043be08)[local_30 * 0x3c] =
                   (float)(&DAT_0043be1c)[local_30 * 0x3c] - _DAT_00420648;
            }
            if (local_28 < 0xc) {
              (&DAT_0043be08)[local_30 * 0x3c] =
                   (float)(&DAT_0043be08)[local_30 * 0x3c] + _DAT_00420648;
            }
            if (0xc < local_2c) {
              (&DAT_0043be0c)[local_30 * 0x3c] =
                   (float)(&DAT_0043be20)[local_30 * 0x3c] - _DAT_00420648;
            }
            if (local_2c < 0xc) {
              (&DAT_0043be0c)[local_30 * 0x3c] =
                   (float)(&DAT_0043be0c)[local_30 * 0x3c] + _DAT_00420648;
            }
          }
          (&DAT_0043be18)[local_30 * 0x3c] = (&DAT_0043be2c)[local_30 * 0x3c];
          fVar18 = FUN_0040c4c0();
          piVar21 = DAT_004687fc;
          if ((bVar3 != 0x83 && bVar3 != 0x82) && bVar3 != 0x81) {
LAB_0040be60:
            FUN_00411d80(piVar21);
          }
          else {
            if (_DAT_00420604 < (float)(&DAT_0043be18)[local_30 * 0x3c] &&
                (float)(&DAT_0043be18)[local_30 * 0x3c] < _DAT_00420738) {
              (&DAT_0043be18)[local_30 * 0x3c] =
                   (float)(&DAT_0043be18)[local_30 * 0x3c] - _DAT_00420698;
            }
            if (_DAT_00420734 < (float)(&DAT_0043be18)[local_30 * 0x3c] &&
                (float)(&DAT_0043be18)[local_30 * 0x3c] < _DAT_00420604) {
              (&DAT_0043be18)[local_30 * 0x3c] =
                   (float)(&DAT_0043be18)[local_30 * 0x3c] + _DAT_00420698;
            }
            if (_DAT_00420738 < (float)(&DAT_0043be18)[local_30 * 0x3c] &&
                (float)(&DAT_0043be18)[local_30 * 0x3c] < _DAT_00420730) {
              (&DAT_0043be18)[local_30 * 0x3c] =
                   (float)(&DAT_0043be18)[local_30 * 0x3c] + _DAT_00420698;
            }
            if (_DAT_004205dc < (float)(&DAT_0043be18)[local_30 * 0x3c] &&
                (float)(&DAT_0043be18)[local_30 * 0x3c] < _DAT_00420734) {
              (&DAT_0043be18)[local_30 * 0x3c] =
                   (float)(&DAT_0043be18)[local_30 * 0x3c] - _DAT_00420698;
            }
            if (ABS((float)(&DAT_0043be18)[local_30 * 0x3c] - _DAT_00420604) < (float)_DAT_00420728)
            {
              (&DAT_0043be18)[local_30 * 0x3c] = 0x43340000;
            }
            if (ABS((float)(&DAT_0043be24)[local_30 * 0x3c]) < (float)_DAT_00420640) {
              (&DAT_0043be24)[local_30 * 0x3c] = 0;
            }
            if (ABS((float)(&DAT_0043be28)[local_30 * 0x3c]) < (float)_DAT_00420640) {
              (&DAT_0043be28)[local_30 * 0x3c] = 0;
            }
            (&DAT_0043be10)[local_30 * 0x3c] =
                 (float)(&DAT_0043be24)[local_30 * 0x3c] * _DAT_004205f0;
            piVar21 = DAT_00468800;
            if ((float10)_DAT_00420720 < ABS(fVar18)) goto LAB_0040be60;
          }
          dVar5 = ABS((double)(float)(&DAT_0043be24)[local_30 * 0x3c]);
          if (ABS((double)(float)(&DAT_0043be24)[local_30 * 0x3c]) <=
              (double)ABS((float)(&DAT_0043be28)[local_30 * 0x3c])) {
            dVar5 = (double)ABS((float)(&DAT_0043be28)[local_30 * 0x3c]);
          }
          if (_DAT_00420640 < dVar5) {
            FUN_00408f10((float)local_28 + (float)iVar15,(float)local_2c + (float)iVar13,0x19,0x14,0
                        );
            piVar21 = DAT_004687f8;
            if ((bVar3 == 0x83 || bVar3 == 0x82) || bVar3 == 0x81) {
              piVar21 = DAT_00468800;
            }
            FUN_00411d80(piVar21);
          }
          lVar19 = __ftol();
          lVar20 = __ftol();
          iVar11 = (&DAT_0043beb0)[local_30 * 0x3c] + (int)lVar19 * (int)lVar20;
          (&DAT_0043beb0)[local_30 * 0x3c] = iVar11;
          if ((0x7f < bVar3) && ((&DAT_0043bee6)[iVar16] == '\0')) {
            lVar19 = __ftol();
            (&DAT_0043beb0)[local_30 * 0x3c] = iVar11 - (int)lVar19;
          }
        }
        else {
          lVar19 = __ftol();
          lVar20 = __ftol();
          cVar2 = *(char *)((int)lVar20 + DAT_0043bddc + (int)lVar19 * iVar11);
          if ((cVar2 == '\x01') || (cVar2 == 'A')) {
            if ((float)(&DAT_0043be38)[local_30 * 0x3c] <
                _DAT_00420708 - _DAT_00422084 * _DAT_00420610) {
              __ftol();
              FUN_00411d80(DAT_00468810);
            }
            fVar1 = _DAT_00420648 - _DAT_00422084 * _DAT_004206ec;
            (&DAT_0043be10)[local_30 * 0x3c] = fVar1 * (float)(&DAT_0043be10)[local_30 * 0x3c];
            (&DAT_0043be14)[local_30 * 0x3c] = fVar1 * (float)(&DAT_0043be14)[local_30 * 0x3c];
            (&DAT_0043be38)[local_30 * 0x3c] = _DAT_00422084 + _DAT_00420708;
            FUN_004086f0(0xf);
          }
          else {
            if ((&DAT_0043be38)[local_30 * 0x3c] == 0x42fe0000) {
              FUN_00411d80(DAT_0046880c);
            }
            if ((_DAT_0042062c < (float)(&DAT_0043be38)[local_30 * 0x3c]) &&
               (uVar9 = FUN_004086f0(0x7f),
               (float)(int)uVar9 < (float)(&DAT_0043be38)[local_30 * 0x3c])) {
              (&DAT_00453d4c)[DAT_004686ec * 7] = 0x12;
              uVar9 = FUN_004086f0(7);
              fVar1 = (float)(&DAT_0043be1c)[local_30 * 0x3c];
              uVar8 = FUN_004086f0(7);
              (&DAT_00453d38)[DAT_004686ec * 7] = (float)(int)uVar8 + (fVar1 - (float)(int)uVar9);
              uVar9 = FUN_004086f0(7);
              fVar1 = (float)(&DAT_0043be20)[local_30 * 0x3c];
              uVar8 = FUN_004086f0(7);
              *(float *)((int)&DAT_00453d3c + extraout_EDX) =
                   (float)(int)uVar8 + (fVar1 - (float)(int)uVar9);
              *(undefined4 *)((int)&DAT_00453d40 + extraout_EDX) = 0;
              uVar9 = FUN_004086f0(0x1f);
              iVar16 = DAT_004686ec * 7;
              DAT_004686ec = DAT_004686ec + 1;
              (&DAT_00453d44)[iVar16] = (float)(int)uVar9 * _DAT_00420710;
            }
          }
        }
        fVar1 = (float)(&DAT_0043be30)[local_30 * 0x3c] - _DAT_00422084;
        (&DAT_0043be20)[local_30 * 0x3c] = (&DAT_0043be0c)[local_30 * 0x3c];
        (&DAT_0043be1c)[local_30 * 0x3c] = (&DAT_0043be08)[local_30 * 0x3c];
        (&DAT_0043be30)[local_30 * 0x3c] = fVar1;
        fVar1 = (float)(&DAT_0043be34)[local_30 * 0x3c] - _DAT_00422084;
        (&DAT_0043be2c)[local_30 * 0x3c] = (&DAT_0043be18)[local_30 * 0x3c];
        (&DAT_0043be24)[local_30 * 0x3c] = (&DAT_0043be10)[local_30 * 0x3c];
        (&DAT_0043be28)[local_30 * 0x3c] = (&DAT_0043be14)[local_30 * 0x3c];
        (&DAT_0043be34)[local_30 * 0x3c] = fVar1;
        (&DAT_0043be38)[local_30 * 0x3c] = (float)(&DAT_0043be38)[local_30 * 0x3c] - _DAT_00422084;
      }
      local_30 = local_30 + 1;
    } while (local_30 < DAT_0043b42c);
    if (bVar7) {
      if (_DAT_0043bdd8 == _DAT_0042062c) {
        FUN_00411dd0(DAT_00468814);
      }
      _DAT_0043bdd8 = _DAT_00422084 * _DAT_00420698;
      goto LAB_0040c2af;
    }
  }
  if (_DAT_0043bdd8 == _DAT_0042062c) {
    FUN_00411e20(DAT_00468814);
  }
LAB_0040c2af:
  _DAT_0043bdd8 = _DAT_0043bdd8 - _DAT_00422084;
  if (_DAT_0043bdd8 < _DAT_0042062c) {
    _DAT_0043bdd8 = 0.0;
  }
  FUN_0040b350();
  cVar2 = DAT_00444cf0;
  local_30 = 0;
  if (0 < DAT_0043b42c) {
    puVar14 = &DAT_0043be20;
    do {
      lVar19 = __ftol();
      iVar11 = (int)lVar19 + -0xc;
      lVar19 = __ftol();
      iVar16 = (int)lVar19 + -0xc;
      lVar19 = __ftol();
      bVar7 = false;
      if ((float)puVar14[7] == _DAT_0042062c) {
        local_8 = 0x18;
        local_24 = &DAT_00444cf0 + ((uint)lVar19 & 7) * 0x18 + ((int)(uint)lVar19 >> 3) * 0x1200;
        uVar9 = 0x2b8;
        do {
          iVar10 = 0;
          do {
            if (local_24[iVar10] != cVar2) {
              iVar13 = iVar16 * DAT_0043b428 + DAT_0043bddc + iVar10;
              bVar3 = *(byte *)(iVar13 + iVar11);
              if (0x7f < bVar3) {
                uVar9 = (uint)bVar3;
                bVar7 = true;
              }
              *(char *)(iVar13 + iVar11) = (char)local_30 + -0x10;
            }
            iVar10 = iVar10 + 1;
          } while (iVar10 < 0x18);
          local_24 = local_24 + 0xc0;
          iVar16 = iVar16 + 1;
          local_8 = local_8 + -1;
        } while (local_8 != 0);
        if (bVar7) {
          puVar14[1] = -(float)puVar14[1];
          iVar16 = uVar9 * 3 + -0x2d0;
          puVar14[2] = -(float)puVar14[2];
          (&DAT_0043be24)[iVar16 * 0x14] = -(float)(&DAT_0043be24)[iVar16 * 0x14];
          (&DAT_0043be28)[iVar16 * 0x14] = -(float)(&DAT_0043be28)[iVar16 * 0x14];
          if (0xef < uVar9) {
            lVar19 = __ftol();
            puVar14[0x24] = puVar14[0x24] + (int)lVar19;
            lVar19 = __ftol();
            (&DAT_0043beb0)[iVar16 * 0x14] = (&DAT_0043beb0)[iVar16 * 0x14] + (int)lVar19;
          }
        }
      }
      local_30 = local_30 + 1;
      puVar14 = puVar14 + 0x3c;
    } while (local_30 < DAT_0043b42c);
  }
  return;
}



/* 0040c4a0 FUN_0040c4a0 undefined __stdcall FUN_0040c4a0(void) */

void FUN_0040c4a0(void)

{
  int iVar1;
  undefined4 *puVar2;
  
  puVar2 = (undefined4 *)&DAT_0043bb98;
  for (iVar1 = 0x40; iVar1 != 0; iVar1 = iVar1 + -1) {
    *puVar2 = 0;
    puVar2 = puVar2 + 1;
  }
  return;
}



/* 0040c4c0 FUN_0040c4c0 float10 __stdcall FUN_0040c4c0(void) */

float10 FUN_0040c4c0(void)

{
  float10 fVar1;
  float10 extraout_ST1;
  
  FUN_00414740();
  fVar1 = (float10)FUN_00414740();
  return SQRT(fVar1 + extraout_ST1);
}



/* 0040c4f0 FUN_0040c4f0 undefined __stdcall FUN_0040c4f0(void) */

void FUN_0040c4f0(void)

{
  undefined4 uVar1;
  FILE *pFVar2;
  int iVar3;
  uint uVar4;
  int extraout_EDX;
  uint *puVar5;
  char *pcVar6;
  undefined4 *puVar7;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____writeConfig_____00425c20);
  }
  pFVar2 = (FILE *)FUN_004143d1(s_gameData_head_on_cfg_00425c08,&DAT_004224f4);
  if (pFVar2 == (FILE *)0x0) {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_writeConfig___WriteError__00425bec);
    }
    return;
  }
  pcVar6 = (char *)&DAT_0043be58;
  do {
    FUN_004145d9(pcVar6 + -0xc,4,1,(int *)pFVar2);
    FUN_004145d9(pcVar6,4,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 4,4,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + -8,4,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + -4,4,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 8,0x10,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 0x38,0x10,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 0x48,0x10,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 0x18,0x10,1,(int *)pFVar2);
    FUN_004145d9(pcVar6 + 0x28,0x10,1,(int *)pFVar2);
    pcVar6 = pcVar6 + 0xf0;
  } while ((int)pcVar6 < 0x43c038);
  if (DAT_0043b460 == '\0') {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0;
      goto LAB_0040c60b;
    }
    *pFVar2->_ptr = '\0';
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  else {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0xff;
LAB_0040c60b:
      FUN_004144c4(uVar4,(int *)pFVar2);
    }
    else {
      *pFVar2->_ptr = -1;
      pFVar2->_ptr = pFVar2->_ptr + 1;
    }
  }
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    FUN_004144c4(DAT_0043b42c,(int *)pFVar2);
  }
  else {
    *pFVar2->_ptr = (char)DAT_0043b42c;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  if (DAT_00422047 == '\0') {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0;
      goto LAB_0040c677;
    }
    *pFVar2->_ptr = '\0';
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  else {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0xff;
LAB_0040c677:
      FUN_004144c4(uVar4,(int *)pFVar2);
    }
    else {
      *pFVar2->_ptr = -1;
      pFVar2->_ptr = pFVar2->_ptr + 1;
    }
  }
  if (DAT_00468744 == '\0') {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0;
      goto LAB_0040c6ba;
    }
    *pFVar2->_ptr = '\0';
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  else {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (iVar3 < 0) {
      uVar4 = 0xff;
LAB_0040c6ba:
      FUN_004144c4(uVar4,(int *)pFVar2);
    }
    else {
      *pFVar2->_ptr = -1;
      pFVar2->_ptr = pFVar2->_ptr + 1;
    }
  }
  if (DAT_004220a5 == '\0') {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (-1 < iVar3) {
      *pFVar2->_ptr = '\0';
      pFVar2->_ptr = pFVar2->_ptr + 1;
      goto LAB_0040c705;
    }
    uVar4 = 0;
  }
  else {
    iVar3 = pFVar2->_cnt + -1;
    pFVar2->_cnt = iVar3;
    if (-1 < iVar3) {
      *pFVar2->_ptr = -1;
      pFVar2->_ptr = pFVar2->_ptr + 1;
      goto LAB_0040c705;
    }
    uVar4 = 0xff;
  }
  FUN_004144c4(uVar4,(int *)pFVar2);
LAB_0040c705:
  uVar1 = DAT_00422098;
  DAT_00422098 = 0x9ad85;
  puVar7 = &DAT_004600f0;
  puVar5 = &DAT_0045fca0;
  do {
    uVar4 = FUN_004086f0(0xffff);
    *puVar5 = *puVar5 ^ uVar4;
    do {
      uVar4 = FUN_004086f0(0xffff);
      *(byte *)((int)puVar7 + extraout_EDX) = *(byte *)((int)puVar7 + extraout_EDX) ^ (byte)uVar4;
    } while (extraout_EDX + 1 < 0x20);
    puVar5 = puVar5 + 1;
    puVar7 = puVar7 + 8;
  } while ((int)puVar5 < 0x45fcf0);
  DAT_00422098 = uVar1;
  FUN_004145d9((char *)&DAT_0045fca0,0x50,1,(int *)pFVar2);
  FUN_004145d9((char *)&DAT_004600f0,0x280,1,(int *)pFVar2);
  FUN_004145d9(&DAT_0043b408,0x10,1,(int *)pFVar2);
  FUN_004145d9(&DAT_0043b418,0x10,1,(int *)pFVar2);
  FUN_004146e3(pFVar2);
  return;
}



/* 0040c7d0 FUN_0040c7d0 undefined __stdcall FUN_0040c7d0(void) */

void FUN_0040c7d0(void)

{
  undefined4 uVar1;
  FILE *pFVar2;
  int iVar3;
  uint uVar4;
  int extraout_EDX;
  int extraout_EDX_00;
  uint *puVar5;
  undefined4 *puVar6;
  char *pcVar7;
  undefined1 *puVar8;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____readConfig_____00425c64);
  }
  pFVar2 = (FILE *)FUN_004143d1(s_gameData_head_on_cfg_00425c08,&DAT_00422514);
  if (pFVar2 == (FILE *)0x0) {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_readConfig___ReadError__00425c38);
    }
    uVar1 = DAT_00422098;
    puVar6 = &DAT_0045fca0;
    for (iVar3 = 0x14; iVar3 != 0; iVar3 = iVar3 + -1) {
      *puVar6 = 0;
      puVar6 = puVar6 + 1;
    }
    DAT_0043be4c = 0x11;
    puVar6 = &DAT_004600f0;
    for (iVar3 = 0xa0; iVar3 != 0; iVar3 = iVar3 + -1) {
      *puVar6 = 0x20202020;
      puVar6 = puVar6 + 1;
    }
    DAT_0043be50 = 0x1e;
    DAT_0043be54 = 0x20;
    DAT_0043be58 = 0x1d;
    DAT_0043be5c = 0x1f;
    DAT_0043bf3c = 0x48;
    DAT_0043bf40 = 0x4b;
    DAT_0043bf44 = 0x4d;
    DAT_0043bf48 = 0x52;
    DAT_0043bf4c = 0x4c;
    DAT_0043b460 = 1;
    DAT_0043b42c = 2;
    DAT_00422047 = 1;
    DAT_00468744 = 0;
    DAT_004220a5 = 1;
    DAT_00422098 = 0x9ad85;
    puVar6 = &DAT_004600f0;
    puVar5 = &DAT_0045fca0;
    do {
      uVar4 = FUN_004086f0(0xffff);
      *puVar5 = *puVar5 ^ uVar4;
      do {
        uVar4 = FUN_004086f0(0xffff);
        *(byte *)((int)puVar6 + extraout_EDX_00) =
             *(byte *)((int)puVar6 + extraout_EDX_00) ^ (byte)uVar4;
      } while (extraout_EDX_00 + 1 < 0x20);
      puVar5 = puVar5 + 1;
      puVar6 = puVar6 + 8;
    } while ((int)puVar5 < 0x45fcf0);
    DAT_00422098 = uVar1;
    wsprintfA(&DAT_0043b408,s_Player1_00425c5c);
    wsprintfA(&DAT_0043b418,s_Player2_00425c54);
    FUN_0040c4f0();
    puVar6 = &DAT_0045fca0;
    for (iVar3 = 0x14; iVar3 != 0; iVar3 = iVar3 + -1) {
      *puVar6 = 0;
      puVar6 = puVar6 + 1;
    }
    puVar6 = &DAT_004600f0;
    for (iVar3 = 0xa0; iVar3 != 0; iVar3 = iVar3 + -1) {
      *puVar6 = 0x20202020;
      puVar6 = puVar6 + 1;
    }
    return;
  }
  pcVar7 = (char *)&DAT_0043be58;
  do {
    FUN_00415bf9(pcVar7 + -0xc,4,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7,4,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 4,4,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + -8,4,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + -4,4,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 8,0x10,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 0x38,0x10,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 0x48,0x10,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 0x18,0x10,1,(int *)pFVar2);
    FUN_00415bf9(pcVar7 + 0x28,0x10,1,(int *)pFVar2);
    pcVar7 = pcVar7 + 0xf0;
  } while ((int)pcVar7 < 0x43c038);
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  DAT_0043b460 = uVar4 == 0xff;
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    DAT_0043b42c = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    DAT_0043b42c = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  DAT_00422047 = uVar4 == 0xff;
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  if ((uVar4 == 0xff) && (1 < DAT_00468740)) {
    DAT_00468744 = 1;
    DAT_00468745 = 1;
    FUN_00406d60(DAT_004220a8,DAT_004220ac);
  }
  iVar3 = pFVar2->_cnt + -1;
  pFVar2->_cnt = iVar3;
  if (iVar3 < 0) {
    uVar4 = FUN_00414a2c((undefined4 *)pFVar2);
  }
  else {
    uVar4 = (uint)(byte)*pFVar2->_ptr;
    pFVar2->_ptr = pFVar2->_ptr + 1;
  }
  DAT_004220a5 = uVar4 == 0xff;
  puVar6 = &DAT_0045fca0;
  for (iVar3 = 0x14; iVar3 != 0; iVar3 = iVar3 + -1) {
    *puVar6 = 0;
    puVar6 = puVar6 + 1;
  }
  FUN_00415bf9((char *)&DAT_0045fca0,0x50,1,(int *)pFVar2);
  uVar4 = FUN_00415bf9((char *)&DAT_004600f0,0x280,1,(int *)pFVar2);
  uVar1 = DAT_00422098;
  if (0 < (int)uVar4) {
    DAT_00422098 = 0x9ad85;
    puVar8 = &DAT_0046010f;
    puVar5 = &DAT_0045fca0;
    do {
      uVar4 = FUN_004086f0(0xffff);
      *puVar5 = *puVar5 ^ uVar4;
      do {
        uVar4 = FUN_004086f0(0xffff);
        puVar8[extraout_EDX + -0x1f] = puVar8[extraout_EDX + -0x1f] ^ (byte)uVar4;
      } while (extraout_EDX + 1 < 0x20);
      *puVar8 = 0;
      puVar5 = puVar5 + 1;
      puVar8 = puVar8 + 0x20;
    } while ((int)puVar5 < 0x45fcf0);
  }
  DAT_00422098 = uVar1;
  wsprintfA(&DAT_0043b408,s_Player1_00425c5c);
  wsprintfA(&DAT_0043b418,s_Player2_00425c54);
  FUN_00415bf9(&DAT_0043b408,0x10,1,(int *)pFVar2);
  FUN_00415bf9(&DAT_0043b418,0x10,1,(int *)pFVar2);
  FUN_004146e3(pFVar2);
  DAT_0043bca0 = 0;
  puVar6 = &DAT_0043be60;
  do {
    if ((puVar6[-5] & 0x8000) != 0) {
      FUN_0040ccf0(*puVar6,puVar6[1],puVar6[2],puVar6[3]);
    }
    if ((puVar6[-2] & 0x8000) != 0) {
      FUN_0040ccf0(puVar6[0xc],puVar6[0xd],puVar6[0xe],puVar6[0xf]);
    }
    if ((puVar6[-1] & 0x8000) != 0) {
      FUN_0040ccf0(puVar6[0x10],puVar6[0x11],puVar6[0x12],puVar6[0x13]);
    }
    if ((puVar6[-4] & 0x8000) != 0) {
      FUN_0040ccf0(puVar6[4],puVar6[5],puVar6[6],puVar6[7]);
    }
    if ((puVar6[-3] & 0x8000) != 0) {
      FUN_0040ccf0(puVar6[8],puVar6[9],puVar6[10],puVar6[0xb]);
    }
    puVar6 = puVar6 + 0x3c;
  } while ((int)puVar6 < 0x43c040);
  return;
}



/* 0040ccf0 FUN_0040ccf0 undefined4 __cdecl FUN_0040ccf0(undefined4 param_1, undefined4 param_2, undefined4 param_3, undefined4 param_4) */

undefined4 __cdecl
FUN_0040ccf0(undefined4 param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int *piVar4;
  int *piVar5;
  int *piVar6;
  bool bVar7;
  
  iVar1 = DAT_0043bca0;
  iVar2 = 0;
  if (0 < DAT_0043bca0) {
    piVar4 = &DAT_0042e0c4;
    do {
      iVar3 = 4;
      bVar7 = true;
      piVar6 = piVar4;
      piVar5 = (int *)register0x00000010;
      do {
        piVar5 = piVar5 + 1;
        if (iVar3 == 0) break;
        iVar3 = iVar3 + -1;
        bVar7 = *piVar5 == *piVar6;
        piVar6 = piVar6 + 1;
      } while (bVar7);
      if (bVar7) goto LAB_0040cd78;
      iVar2 = iVar2 + 1;
      piVar4 = piVar4 + 0x91;
    } while (iVar2 < DAT_0043bca0);
  }
  iVar3 = DAT_0043bca0 * 0x244;
  iVar2 = DAT_0043bca0 * 0x91;
  *(undefined4 *)(&DAT_0042e0c0 + iVar3) = 0x244;
  (&DAT_0042e0c4)[iVar2] = param_1;
  (&DAT_0042e0c8)[iVar1 * 0x91] = param_2;
  (&DAT_0042e0cc)[iVar1 * 0x91] = param_3;
  (&DAT_0042e0d0)[iVar1 * 0x91] = param_4;
  wsprintfA(&DAT_0042e0e8 + iVar3,s_readConfig__d__00425c78,iVar1);
  iVar2 = DAT_0043bca0 + 1;
  DAT_0043bca0 = iVar2;
LAB_0040cd78:
  return CONCAT31((int3)((uint)iVar2 >> 8),1);
}



/* 0040cd80 FUN_0040cd80 undefined __stdcall FUN_0040cd80(void) */

void FUN_0040cd80(void)

{
  uint *puVar1;
  int iVar2;
  uint uVar3;
  uint *puVar4;
  uint *puVar5;
  bool bVar6;
  uint *local_14;
  uint local_10 [4];
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____remapGUID__d______00425c88);
  }
  uVar3 = 0;
  if (0 < DAT_0043bca0) {
    local_14 = &DAT_0042e0c4;
    do {
      local_10[0] = *local_14;
      local_10[1] = local_14[1];
      local_10[2] = local_14[2];
      puVar1 = &DAT_0043be4c;
      local_10[3] = local_14[3];
      do {
        if ((char)(*puVar1 >> 8) < '\0') {
          iVar2 = 4;
          bVar6 = true;
          puVar4 = puVar1 + 5;
          puVar5 = local_10;
          do {
            if (iVar2 == 0) break;
            iVar2 = iVar2 + -1;
            bVar6 = *puVar4 == *puVar5;
            puVar4 = puVar4 + 1;
            puVar5 = puVar5 + 1;
          } while (bVar6);
          if (bVar6) {
            *puVar1 = (uVar3 | 0x80) << 8 | *puVar1 & 0xff;
          }
        }
        if ((char)(puVar1[3] >> 8) < '\0') {
          iVar2 = 4;
          bVar6 = true;
          puVar4 = puVar1 + 0x11;
          puVar5 = local_10;
          do {
            if (iVar2 == 0) break;
            iVar2 = iVar2 + -1;
            bVar6 = *puVar4 == *puVar5;
            puVar4 = puVar4 + 1;
            puVar5 = puVar5 + 1;
          } while (bVar6);
          if (bVar6) {
            puVar1[3] = (uVar3 | 0x80) << 8 | puVar1[3] & 0xff;
          }
        }
        if ((char)(puVar1[4] >> 8) < '\0') {
          iVar2 = 4;
          bVar6 = true;
          puVar4 = puVar1 + 0x15;
          puVar5 = local_10;
          do {
            if (iVar2 == 0) break;
            iVar2 = iVar2 + -1;
            bVar6 = *puVar4 == *puVar5;
            puVar4 = puVar4 + 1;
            puVar5 = puVar5 + 1;
          } while (bVar6);
          if (bVar6) {
            puVar1[4] = (uVar3 | 0x80) << 8 | puVar1[4] & 0xff;
          }
        }
        if ((char)(puVar1[1] >> 8) < '\0') {
          iVar2 = 4;
          bVar6 = true;
          puVar4 = puVar1 + 9;
          puVar5 = local_10;
          do {
            if (iVar2 == 0) break;
            iVar2 = iVar2 + -1;
            bVar6 = *puVar4 == *puVar5;
            puVar4 = puVar4 + 1;
            puVar5 = puVar5 + 1;
          } while (bVar6);
          if (bVar6) {
            puVar1[1] = (uVar3 | 0x80) << 8 | puVar1[1] & 0xff;
          }
        }
        if ((char)(puVar1[2] >> 8) < '\0') {
          iVar2 = 4;
          bVar6 = true;
          puVar4 = puVar1 + 0xd;
          puVar5 = local_10;
          do {
            if (iVar2 == 0) break;
            iVar2 = iVar2 + -1;
            bVar6 = *puVar4 == *puVar5;
            puVar4 = puVar4 + 1;
            puVar5 = puVar5 + 1;
          } while (bVar6);
          if (bVar6) {
            puVar1[2] = (uVar3 | 0x80) << 8 | puVar1[2] & 0xff;
          }
        }
        puVar1 = puVar1 + 0x3c;
      } while ((int)puVar1 < 0x43c02c);
      uVar3 = uVar3 + 1;
      local_14 = local_14 + 0x91;
    } while ((int)uVar3 < DAT_0043bca0);
  }
  return;
}



/* 0040cef0 FUN_0040cef0 undefined __cdecl FUN_0040cef0(int param_1, int param_2, int param_3, char param_4) */

void __cdecl FUN_0040cef0(int param_1,int param_2,int param_3,char param_4)

{
  char cVar1;
  char cVar2;
  int iVar3;
  undefined *puVar4;
  int iVar5;
  int local_4;
  
  FUN_00403740();
  cVar1 = DAT_00444cf0;
  local_4 = -0xc;
  puVar4 = &DAT_004470fc;
  do {
    iVar5 = -0xc;
    do {
      cVar2 = puVar4[iVar5];
      iVar3 = (local_4 + param_2) * DAT_00460988;
      if (cVar2 != cVar1) {
        if (cVar2 == -0x3f) {
          cVar2 = param_4;
        }
        if (cVar2 == -0x3e) {
          cVar2 = param_4;
        }
        *(char *)(DAT_0042990c + iVar3 + iVar5 + param_1) = cVar2;
        *(char *)(((param_3 * 2 - iVar5) - param_1) + DAT_0042990c + iVar3) = cVar2;
      }
      iVar5 = iVar5 + 1;
    } while (iVar5 < 0xc);
    puVar4 = puVar4 + 0xc0;
    local_4 = local_4 + 1;
  } while ((int)puVar4 < 0x4482fc);
  FUN_00403780();
  return;
}



/* 0040cf90 FUN_0040cf90 undefined __cdecl FUN_0040cf90(uint param_1) */

void __cdecl FUN_0040cf90(uint param_1)

{
  int iVar1;
  uint uVar2;
  
  if ((param_1 & 0x8000) == 0) {
    switch(param_1) {
    case 0x1d:
      wsprintfA(&DAT_0043ba98,s_Left_Ctrl_00425ce4);
      return;
    case 0x2a:
      wsprintfA(&DAT_0043ba98,s_Left_Shift_00425ccc);
      return;
    case 0x36:
      wsprintfA(&DAT_0043ba98,s_Right_Shift_00425cc0);
      return;
    case 0x38:
      wsprintfA(&DAT_0043ba98,s_Left_Alt_00425cb4);
      return;
    case 0x9d:
      wsprintfA(&DAT_0043ba98,s_Right_Ctrl_00425cd8);
      return;
    case 0xb8:
      wsprintfA(&DAT_0043ba98,s_Right_Alt_00425ca8);
      return;
    case 200:
      wsprintfA(&DAT_0043ba98,s_Up_Arrow_00425cfc);
      return;
    case 0xcb:
      wsprintfA(&DAT_0043ba98,s_Left_Arrow_00425d14);
      return;
    case 0xcd:
      wsprintfA(&DAT_0043ba98,s_Right_Arrow_00425d08);
      return;
    case 0xd0:
      wsprintfA(&DAT_0043ba98,s_Down_Arrow_00425cf0);
      return;
    }
    iVar1 = GetKeyNameTextA(param_1 << 0x10,&DAT_0043ba98,0xff);
    if (iVar1 == 0) {
      wsprintfA(&DAT_0043ba98,&DAT_00425ca0,param_1);
    }
  }
  else {
    uVar2 = param_1 & 0xff;
    switch(uVar2) {
    case 1:
      wsprintfA(&DAT_0043ba98,s_Joy_Right_00425d54);
      break;
    case 2:
      wsprintfA(&DAT_0043ba98,s_Joy_Left_00425d48);
      break;
    case 3:
      wsprintfA(&DAT_0043ba98,s_Joy_Down_00425d3c);
      break;
    case 4:
      wsprintfA(&DAT_0043ba98,s_Joy_Up_00425d34);
      break;
    case 5:
    case 6:
      wsprintfA(&DAT_0043ba98,s_Axis__d_00425d2c,uVar2);
    }
    if (0x3f < uVar2) {
      wsprintfA(&DAT_0043ba98,s_Button__d_00425d20,uVar2 - 0x40);
      return;
    }
  }
  return;
}



/* 0040d260 FUN_0040d260 float10 __stdcall FUN_0040d260(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 FUN_0040d260(void)

{
  if ((_DAT_004206cc <= _DAT_00422038) && (DAT_0043bb99 < '\0')) {
    return (float10)_DAT_00420648;
  }
  return (float10)_DAT_0042062c;
}



/* 0040d290 FUN_0040d290 undefined __cdecl FUN_0040d290(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0040d290(int param_1)

{
  float10 fVar1;
  
  fVar1 = FUN_0040d2d0(param_1);
  if ((fVar1 == (float10)_DAT_0042062c) && (DAT_00422048 != '\0')) {
    FUN_0040d2d0(1 - param_1);
    return;
  }
  return;
}



/* 0040d2d0 FUN_0040d2d0 float10 __cdecl FUN_0040d2d0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d2d0(int param_1)

{
  float fVar1;
  char cVar2;
  float10 fVar3;
  float local_4;
  
  local_4 = 0.0;
  fVar1 = (float)(&DAT_0043be50)[param_1 * 0x3c];
  if (_DAT_00422038 < _DAT_004206cc) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_0043b42c + -1 <= param_1) {
    param_1 = DAT_0043b42c + -1;
  }
  if (_DAT_0042062c < (float)(&DAT_0043be3c)[param_1 * 0x3c]) {
    return (float10)_DAT_0042062c;
  }
  cVar2 = (char)((uint)fVar1 >> 8);
  if (DAT_00422090 == 4) {
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0(fVar1);
      return fVar3;
    }
    if ((char)(&DAT_0043bb98)[(int)fVar1] < '\0') {
      local_4 = 1.0;
    }
  }
  else {
    if (DAT_0043bc63 < '\0') {
      return (float10)_DAT_00420648;
    }
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0((float)((uint)fVar1 & 0x7f00 | 2));
      return fVar3;
    }
  }
  return (float10)local_4;
}



/* 0040d3a0 FUN_0040d3a0 undefined __cdecl FUN_0040d3a0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0040d3a0(int param_1)

{
  float10 fVar1;
  
  fVar1 = FUN_0040d3e0(param_1);
  if ((fVar1 == (float10)_DAT_0042062c) && (DAT_00422048 != '\0')) {
    FUN_0040d3e0(1 - param_1);
    return;
  }
  return;
}



/* 0040d3e0 FUN_0040d3e0 float10 __cdecl FUN_0040d3e0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d3e0(int param_1)

{
  float fVar1;
  char cVar2;
  float10 fVar3;
  float local_4;
  
  local_4 = 0.0;
  fVar1 = (float)(&DAT_0043be54)[param_1 * 0x3c];
  if (_DAT_00422038 < _DAT_004206cc) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_0043b42c + -1 <= param_1) {
    param_1 = DAT_0043b42c + -1;
  }
  if (_DAT_0042062c < (float)(&DAT_0043be3c)[param_1 * 0x3c]) {
    return (float10)_DAT_0042062c;
  }
  cVar2 = (char)((uint)fVar1 >> 8);
  if (DAT_00422090 == 4) {
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0(fVar1);
      return fVar3;
    }
    if ((char)(&DAT_0043bb98)[(int)fVar1] < '\0') {
      local_4 = 1.0;
    }
  }
  else {
    if (DAT_0043bc65 < '\0') {
      return (float10)_DAT_00420648;
    }
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0((float)((uint)fVar1 & 0x7f00 | 1));
      return fVar3;
    }
  }
  return (float10)local_4;
}



/* 0040d4b0 FUN_0040d4b0 undefined __cdecl FUN_0040d4b0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0040d4b0(int param_1)

{
  float10 fVar1;
  
  fVar1 = FUN_0040d4f0(param_1);
  if ((fVar1 == (float10)_DAT_0042062c) && (DAT_00422048 != '\0')) {
    FUN_0040d4f0(1 - param_1);
    return;
  }
  return;
}



/* 0040d4f0 FUN_0040d4f0 float10 __cdecl FUN_0040d4f0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d4f0(int param_1)

{
  float fVar1;
  char cVar2;
  float10 fVar3;
  float local_4;
  
  local_4 = 0.0;
  fVar1 = (float)(&DAT_0043be4c)[param_1 * 0x3c];
  if (_DAT_00422038 < _DAT_004206cc) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_0043b42c + -1 <= param_1) {
    param_1 = DAT_0043b42c + -1;
  }
  if (_DAT_0042062c < (float)(&DAT_0043be3c)[param_1 * 0x3c]) {
    return (float10)_DAT_0042062c;
  }
  cVar2 = (char)((uint)fVar1 >> 8);
  if (DAT_00422090 == 4) {
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0(fVar1);
      return fVar3;
    }
    if ((char)(&DAT_0043bb98)[(int)fVar1] < '\0') {
      local_4 = 1.0;
    }
  }
  else {
    if (DAT_0043bc60 < '\0') {
      return (float10)_DAT_00420648;
    }
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0((float)((uint)fVar1 & 0x7f00 | 4));
      return fVar3;
    }
  }
  return (float10)local_4;
}



/* 0040d5c0 FUN_0040d5c0 undefined __cdecl FUN_0040d5c0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0040d5c0(int param_1)

{
  float10 fVar1;
  
  fVar1 = FUN_0040d600(param_1);
  if ((fVar1 == (float10)_DAT_0042062c) && (DAT_00422048 != '\0')) {
    FUN_0040d600(1 - param_1);
    return;
  }
  return;
}



/* 0040d600 FUN_0040d600 float10 __cdecl FUN_0040d600(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d600(int param_1)

{
  ushort uVar1;
  float extraout_EDX;
  float fVar2;
  float10 fVar3;
  float local_4;
  
  local_4 = 0.0;
  fVar2 = (float)(&DAT_0043be58)[param_1 * 0x3c];
  if (_DAT_00422038 < _DAT_004206cc) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_0043b42c + -1 <= param_1) {
    param_1 = DAT_0043b42c + -1;
  }
  if (_DAT_0042062c < (float)(&DAT_0043be3c)[param_1 * 0x3c]) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_00422090 != 4) {
    uVar1 = FUN_00408640();
    fVar2 = extraout_EDX;
    if ((char)uVar1 != '\0') {
      return (float10)_DAT_00420648;
    }
  }
  if ((char)((uint)fVar2 >> 8) < '\0') {
    fVar3 = FUN_0040d7c0(fVar2);
    return fVar3;
  }
  if ((char)(&DAT_0043bb98)[(int)fVar2] < '\0') {
    local_4 = 1.0;
  }
  return (float10)local_4;
}



/* 0040d6b0 FUN_0040d6b0 undefined __cdecl FUN_0040d6b0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0040d6b0(int param_1)

{
  float10 fVar1;
  
  fVar1 = FUN_0040d6f0(param_1);
  if ((fVar1 == (float10)_DAT_0042062c) && (DAT_00422048 != '\0')) {
    FUN_0040d6f0(1 - param_1);
    return;
  }
  return;
}



/* 0040d6f0 FUN_0040d6f0 float10 __cdecl FUN_0040d6f0(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d6f0(int param_1)

{
  float fVar1;
  char cVar2;
  float10 fVar3;
  float local_4;
  
  local_4 = 0.0;
  fVar1 = (float)(&DAT_0043be5c)[param_1 * 0x3c];
  if (_DAT_00422038 < _DAT_004206cc) {
    return (float10)_DAT_0042062c;
  }
  if (DAT_0043b42c + -1 <= param_1) {
    param_1 = DAT_0043b42c + -1;
  }
  if (_DAT_0042062c < (float)(&DAT_0043be3c)[param_1 * 0x3c]) {
    return (float10)_DAT_0042062c;
  }
  cVar2 = (char)((uint)fVar1 >> 8);
  if (DAT_00422090 == 4) {
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0(fVar1);
      return fVar3;
    }
  }
  else {
    if ((DAT_0043bc68 & 0x80) != 0) {
      return (float10)_DAT_00420648;
    }
    if (cVar2 < '\0') {
      fVar3 = FUN_0040d7c0((float)((uint)fVar1 & 0x7f00 | 3));
      return fVar3;
    }
  }
  if (((&DAT_0043bb98)[(int)fVar1] & 0x80) != 0) {
    local_4 = 1.0;
  }
  return (float10)local_4;
}



/* 0040d7c0 FUN_0040d7c0 float10 __cdecl FUN_0040d7c0(float param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0040d7c0(float param_1)

{
  uint uVar1;
  uint uVar2;
  float10 fVar3;
  
  uVar2 = (uint)param_1 & 0xff;
  uVar1 = (int)param_1 >> 8;
  switch(uVar2) {
  case 1:
    fVar3 = (float10)(int)(&DAT_00429ab8)[(uVar1 & 0x7f) * 0x14];
    break;
  case 2:
    fVar3 = (float10)(int)-(&DAT_00429ab8)[(uVar1 & 0x7f) * 0x14];
    break;
  case 3:
    fVar3 = (float10)(int)(&DAT_00429abc)[(uVar1 & 0x7f) * 0x14];
    break;
  case 4:
    fVar3 = (float10)(int)-(&DAT_00429abc)[(uVar1 & 0x7f) * 0x14];
    break;
  case 5:
    fVar3 = (float10)*(int *)(&DAT_00429ac0 + (uVar1 & 0x7f) * 0x50);
    break;
  case 6:
    fVar3 = (float10)-*(int *)(&DAT_00429ac0 + (uVar1 & 0x7f) * 0x50);
    break;
  default:
    fVar3 = (float10)param_1;
    goto LAB_0040d8a3;
  }
  if (fVar3 < (float10)_DAT_0042062c) {
    fVar3 = (float10)_DAT_0042062c;
  }
  fVar3 = fVar3 * (float10)_DAT_00420658;
LAB_0040d8a3:
  if (0x3f < uVar2) {
    if ((char)(&DAT_00429aa8)[uVar2 + (uVar1 & 0x7f) * 0x50] < '\0') {
      return (float10)_DAT_00420648;
    }
    fVar3 = (float10)_DAT_0042062c;
  }
  return fVar3;
}



/* 0040d8f0 FUN_0040d8f0 undefined __stdcall FUN_0040d8f0(void) */

void FUN_0040d8f0(void)

{
  int *piStack_18;
  undefined4 uStack_14;
  undefined1 *puStack_10;
  
  DAT_0043bca0 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    puStack_10 = (undefined1 *)0x40d90f;
    FUN_004142de(DAT_004686e4,(byte *)s_____enumDevices_____00425d60);
  }
  puStack_10 = &LAB_0040d950;
  uStack_14 = 4;
  piStack_18 = DAT_00468748;
  (**(code **)(*DAT_00468748 + 0x10))();
  (**(code **)(*DAT_00468748 + 0x10))(DAT_00468748,1,&LAB_0040d950,&piStack_18,1);
  return;
}



/* 0040d9b0 FUN_0040d9b0 undefined __stdcall FUN_0040d9b0(void) */

void FUN_0040d9b0(void)

{
  int *piVar1;
  int iVar2;
  int *piVar3;
  undefined4 *puVar4;
  bool bVar5;
  undefined4 uStack_300;
  int **ppiStack_2fc;
  int *piStack_2f8;
  undefined4 uStack_2f4;
  undefined1 *puStack_2f0;
  int *piStack_2ec;
  undefined4 uStack_2e8;
  int **ppiStack_2e4;
  int *piStack_2e0;
  undefined4 uStack_2dc;
  undefined1 *puStack_2d8;
  int *piStack_2c8;
  undefined4 *puVar6;
  undefined4 *local_27c;
  undefined4 auStack_274 [5];
  int local_260;
  undefined4 *puStack_258;
  undefined4 auStack_254 [149];
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____openAllDevices__d______00425e14);
  }
  local_260 = 0;
  if (0 < DAT_0043bca0) {
    piVar3 = &DAT_00429910;
    local_27c = &DAT_00429ab8;
    do {
      puVar6 = local_27c;
      for (iVar2 = 0x14; iVar2 != 0; iVar2 = iVar2 + -1) {
        *puVar6 = 0;
        puVar6 = puVar6 + 1;
      }
      DAT_0043bdd0 = (**(code **)(*DAT_00468748 + 0xc))();
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s_CreateDevice____s_00425e00);
      }
      if (DAT_0043bdd0 < 0) {
        return;
      }
      DAT_0043bdd0 = (**(code **)*puStack_258)();
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s_QueryInterface____s_00425de8);
      }
      if (DAT_0043bdd0 < 0) {
        return;
      }
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x2c))();
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        piStack_2c8 = (int *)0x40dad7;
        FUN_004142de(DAT_004686e4,(byte *)s_SetDataFormat____s_00425dd4);
      }
      if (DAT_0043bdd0 < 0) {
        return;
      }
      puVar6 = (undefined4 *)0x5;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x34))();
      if (DAT_004686e4 != (int *)0x0) {
        piStack_2c8 = (int *)0x40db0d;
        piStack_2c8 = (int *)FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s_SetCooperativeLevel____s_00425db8);
      }
      if (DAT_0043bdd0 < 0) {
        return;
      }
      puVar4 = auStack_274;
      for (iVar2 = 0x91; iVar2 != 0; iVar2 = iVar2 + -1) {
        *puVar4 = 0;
        puVar4 = puVar4 + 1;
      }
      piStack_2c8 = (int *)*piVar3;
      auStack_274[0] = 0x244;
      DAT_0043bdd0 = (**(code **)(*piStack_2c8 + 0x3c))();
      piVar1 = DAT_004686e4;
      bVar5 = DAT_004686e4 != (int *)0x0;
      puVar4 = auStack_254;
      for (iVar2 = 0x41; iVar2 != 0; iVar2 = iVar2 + -1) {
        *puVar6 = *puVar4;
        puVar4 = puVar4 + 1;
        puVar6 = puVar6 + 1;
      }
      if (bVar5) {
        puStack_2d8 = (undefined1 *)0x40db7b;
        FUN_004142de(piVar1,(byte *)s_opened____s_00425da8);
      }
      puStack_2d8 = (undefined1 *)0x40dbbe;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))();
      piStack_2e0 = (int *)*piVar3;
      puStack_2d8 = &stack0xfffffd44;
      uStack_2dc = 4;
      ppiStack_2e4 = (int **)0x40dbd5;
      DAT_0043bdd0 = (**(code **)(*piStack_2e0 + 0x18))();
      piStack_2ec = (int *)*piVar3;
      ppiStack_2e4 = &piStack_2c8;
      uStack_2e8 = 4;
      puStack_2f0 = (undefined1 *)0x40dbf0;
      DAT_0043bdd0 = (**(code **)(*piStack_2ec + 0x18))();
      piStack_2f8 = (int *)*piVar3;
      puStack_2f0 = &stack0xfffffd2c;
      uStack_2f4 = 4;
      ppiStack_2fc = (int **)0x40dc07;
      DAT_0043bdd0 = (**(code **)(*piStack_2f8 + 0x18))();
      ppiStack_2fc = &piStack_2e0;
      puStack_2d8 = (undefined1 *)0x14;
      uStack_300 = 4;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3);
      uStack_2dc = 0;
      puStack_2d8 = (undefined1 *)0x3e8;
      ppiStack_2e4 = (int **)0x8;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3,4,&piStack_2ec);
      puStack_2d8 = (undefined1 *)0x10;
      uStack_2dc = 0x14;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3,5,&uStack_2dc);
      puStack_2d8 = (undefined1 *)0x7d0;
      piStack_2e0 = (int *)0x4;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3,5,&uStack_2e8);
      ppiStack_2e4 = (int **)0x1770;
      piStack_2ec = (int *)0x0;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3,6,&uStack_2f4);
      piStack_2f8 = (int *)0x4;
      DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x18))((int *)*piVar3,6,&uStack_300);
      if ((int *)*piVar3 != (int *)0x0) {
        DAT_0043bdd0 = (**(code **)(*(int *)*piVar3 + 0x1c))();
      }
      if (DAT_004686e4 != (int *)0x0) {
        FUN_0040abc0(DAT_0043bdd0);
        FUN_004142de(DAT_004686e4,(byte *)s__s_s_s_004227fc);
      }
      local_27c = local_27c + 0x14;
      local_260 = local_260 + 1;
      piVar3 = piVar3 + 1;
    } while (local_260 < DAT_0043bca0);
  }
  return;
}



/* 0040dd60 FUN_0040dd60 undefined __stdcall FUN_0040dd60(void) */

void FUN_0040dd60(void)

{
  int iVar1;
  int *piVar2;
  undefined4 *puVar3;
  int iVar4;
  undefined4 *puVar5;
  
  iVar4 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____closeAllDevices__d______00425e40);
  }
  if (0 < DAT_0043bca0) {
    puVar3 = &DAT_00429ab8;
    piVar2 = DAT_004686e4;
    do {
      puVar5 = puVar3;
      for (iVar1 = 0x14; iVar1 != 0; iVar1 = iVar1 + -1) {
        *puVar5 = 0;
        puVar5 = puVar5 + 1;
      }
      if ((DAT_00468748 != 0) && ((&DAT_00429910)[iVar4] != 0)) {
        if (piVar2 != (int *)0x0) {
          FUN_004142de(piVar2,(byte *)s_closing____s_00425e30);
        }
        (**(code **)(*(int *)(&DAT_00429910)[iVar4] + 0x20))((int *)(&DAT_00429910)[iVar4]);
        (**(code **)(*(int *)(&DAT_00429910)[iVar4] + 8))((int *)(&DAT_00429910)[iVar4]);
        piVar2 = DAT_004686e4;
        (&DAT_00429910)[iVar4] = 0;
      }
      iVar4 = iVar4 + 1;
      puVar3 = puVar3 + 0x14;
    } while (iVar4 < DAT_0043bca0);
    DAT_0043bca0 = 0;
    return;
  }
  DAT_0043bca0 = 0;
  return;
}



/* 0040de30 FUN_0040de30 undefined __stdcall FUN_0040de30(void) */

void FUN_0040de30(void)

{
  uint uVar1;
  bool bVar2;
  int *piVar3;
  uint uVar4;
  uint uVar5;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____closeDevicesNotInUse_____00425e60);
  }
  uVar4 = 0;
  uVar5 = DAT_0043bca0;
  if (0 < (int)DAT_0043bca0) {
    do {
      bVar2 = false;
      piVar3 = &DAT_0043be5c;
      do {
        if (((char)((uint)piVar3[-1] >> 8) < '\0') && ((piVar3[-1] >> 8 & 0x7fU) == uVar4)) {
          bVar2 = true;
        }
        if (((char)((uint)*piVar3 >> 8) < '\0') && ((*piVar3 >> 8 & 0x7fU) == uVar4)) {
          bVar2 = true;
        }
        if (((char)((uint)piVar3[-3] >> 8) < '\0') && ((piVar3[-3] >> 8 & 0x7fU) == uVar4)) {
          bVar2 = true;
        }
        if (((char)((uint)piVar3[-2] >> 8) < '\0') && ((piVar3[-2] >> 8 & 0x7fU) == uVar4)) {
          bVar2 = true;
        }
        if (((char)((uint)piVar3[-4] >> 8) < '\0') && ((piVar3[-4] >> 8 & 0x7fU) == uVar4)) {
          bVar2 = true;
        }
        piVar3 = piVar3 + 0x3c;
      } while ((int)piVar3 < 0x43c03c);
      if (!bVar2) {
        FUN_0040df00(uVar4);
        uVar1 = DAT_0043bca0 - 1;
        uVar5 = DAT_0043bca0;
        if (uVar4 == uVar1) {
          uVar5 = uVar1;
          DAT_0043bca0 = uVar1;
        }
      }
      uVar4 = uVar4 + 1;
    } while ((int)uVar4 < (int)uVar5);
  }
  return;
}



/* 0040df00 FUN_0040df00 undefined __cdecl FUN_0040df00(int param_1) */

void __cdecl FUN_0040df00(int param_1)

{
  int iVar1;
  undefined4 *puVar2;
  
  if ((DAT_00468748 != 0) && ((&DAT_00429910)[param_1] != 0)) {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_closing____s_00425e30);
    }
    (**(code **)(*(int *)(&DAT_00429910)[param_1] + 0x20))((int *)(&DAT_00429910)[param_1]);
    (**(code **)(*(int *)(&DAT_00429910)[param_1] + 8))((int *)(&DAT_00429910)[param_1]);
    (&DAT_00429910)[param_1] = 0;
  }
  puVar2 = &DAT_00429ab8 + param_1 * 0x14;
  for (iVar1 = 0x14; iVar1 != 0; iVar1 = iVar1 + -1) {
    *puVar2 = 0;
    puVar2 = puVar2 + 1;
  }
  return;
}



/* 0040df80 FUN_0040df80 undefined8 __stdcall FUN_0040df80(void) */

undefined8 FUN_0040df80(void)

{
  int *piVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  
  iVar4 = -1;
  iVar3 = -1;
  iVar2 = 0;
  if (DAT_0043bca0 < 1) {
LAB_0040e0bc:
    return CONCAT44(iVar4,iVar3);
  }
  do {
    iVar3 = iVar2;
    piVar1 = (int *)(&DAT_00429910)[iVar3];
    if (piVar1 != (int *)0x0) {
      DAT_0043bdd0 = (**(code **)(*piVar1 + 100))(piVar1);
      DAT_0043bdd0 = (**(code **)(*(int *)(&DAT_00429910)[iVar3] + 0x24))
                               ((int *)(&DAT_00429910)[iVar3],0x50,&DAT_0043c588);
      if (((DAT_0043bdd0 < 0) && (DAT_0043bdd0 == -0x7ff8ffe2)) &&
         (iVar4 = (**(code **)(*(int *)(&DAT_00429910)[iVar3] + 0x1c))
                            ((int *)(&DAT_00429910)[iVar3]), iVar4 < 0)) {
        (&DAT_00429910)[iVar3] = 0;
      }
      if (0x15e < DAT_0043c588) {
        return CONCAT44(1,iVar3);
      }
      if (DAT_0043c588 < -0x15e) {
        return CONCAT44(2,iVar3);
      }
      if (0x15e < DAT_0043c58c) {
        return CONCAT44(3,iVar3);
      }
      if (DAT_0043c58c < -0x15e) {
        return CONCAT44(4,iVar3);
      }
      if (0x15e < DAT_0043c594) {
        return CONCAT44(7,iVar3);
      }
      if (DAT_0043c594 < -0x15e) {
        return CONCAT44(8,iVar3);
      }
      if (0x15e < DAT_0043c598) {
        return CONCAT44(9,iVar3);
      }
      if (DAT_0043c598 < -0x15e) {
        return CONCAT44(10,iVar3);
      }
      iVar4 = 0;
      do {
        if (((&DAT_0043c5b8)[iVar4] & 0x80) != 0) {
          iVar4 = iVar4 + 0x40;
          goto LAB_0040e0bc;
        }
        iVar4 = iVar4 + 1;
      } while (iVar4 < 0x20);
      iVar4 = 0;
    }
    iVar2 = iVar3 + 1;
    if (DAT_0043bca0 <= iVar3 + 1) {
      return CONCAT44(iVar4,0xffffffff);
    }
  } while( true );
}



/* 0040e0c0 FUN_0040e0c0 undefined __stdcall FUN_0040e0c0(void) */

void FUN_0040e0c0(void)

{
  int *piVar1;
  int iVar2;
  int iVar3;
  undefined4 *puVar4;
  
  iVar3 = 0;
  if (0 < DAT_0043bca0) {
    puVar4 = &DAT_00429ab8;
    do {
      piVar1 = (int *)(&DAT_00429910)[iVar3];
      if (piVar1 != (int *)0x0) {
        DAT_0043bdd0 = (**(code **)(*piVar1 + 100))(piVar1);
        if ((DAT_0043bdd0 < 0) && (DAT_004686e4 != (int *)0x0)) {
          FUN_0040abc0(DAT_0043bdd0);
          FUN_004142de(DAT_004686e4,(byte *)s_pollDevices____s_00425eb4);
        }
        DAT_0043bdd0 = (**(code **)(*(int *)(&DAT_00429910)[iVar3] + 0x24))
                                 ((int *)(&DAT_00429910)[iVar3],0x50,puVar4);
        if ((((DAT_0043bdd0 < 0) && (DAT_0043bdd0 == -0x7ff8ffe2)) &&
            (iVar2 = (**(code **)(*(int *)(&DAT_00429910)[iVar3] + 0x1c))
                               ((int *)(&DAT_00429910)[iVar3]), piVar1 = DAT_004686e4, iVar2 < 0))
           && ((&DAT_00429910)[iVar3] = 0, piVar1 != (int *)0x0)) {
          FUN_004142de(piVar1,(byte *)s_____pollDevices____DIERR_INPUTLO_00425e80);
        }
      }
      iVar3 = iVar3 + 1;
      puVar4 = puVar4 + 0x14;
    } while (iVar3 < DAT_0043bca0);
  }
  return;
}



/* 0040e180 FUN_0040e180 undefined __stdcall FUN_0040e180(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040e180(void)

{
  char cVar1;
  undefined4 uVar2;
  FILE *pFVar3;
  undefined4 *puVar4;
  uint uVar5;
  void *this;
  float10 fVar6;
  longlong lVar7;
  byte bVar8;
  byte bVar9;
  byte bVar10;
  byte bVar11;
  int iVar12;
  int iVar13;
  int iVar14;
  undefined4 uStack_70;
  int *piStack_6c;
  undefined4 uStack_68;
  undefined4 uStack_64;
  int *piStack_60;
  undefined *puStack_5c;
  undefined4 uStack_58;
  int *piStack_54;
  undefined4 uStack_50;
  undefined4 uStack_4c;
  int *piStack_48;
  undefined *puStack_44;
  undefined4 uStack_40;
  int *piStack_3c;
  undefined4 uStack_38;
  
  if (DAT_00422042 != '\0') {
    DAT_00422050 = -1;
    DAT_00422042 = '\0';
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_____ChooseLevels_____00425f44);
    }
    FUN_00403740();
    uStack_38 = 0x40e1e4;
    uVar2 = FUN_004079b0(s_gameData_gfx_levelsMenu_bear_00425f24,DAT_0042990c,DAT_00460988,0);
    if ((char)uVar2 == '\0') {
      return;
    }
    FUN_00403780();
    FUN_00411f00();
    uStack_38 = 0;
    piStack_3c = DAT_00468760;
    uStack_40 = 0x40e213;
    (**(code **)(*DAT_00468760 + 0x1c))();
    _DAT_0042203c = 127.0;
    DAT_0042a0b8 = 0xf;
  }
  _DAT_00460978 = 0x20;
  _DAT_0046097c = 0x20;
  _DAT_00460970 = 1;
  _DAT_00460974 = 1;
  uStack_38 = 0xc1;
  piStack_3c = DAT_00468768;
  uStack_40 = 0x40e266;
  (**(code **)(*DAT_00468768 + 0x1c))();
  uStack_40 = 0x10;
  puStack_44 = &DAT_00460970;
  piStack_48 = DAT_00468760;
  uStack_4c = 0xba;
  uStack_50 = 0x1a7;
  piStack_54 = DAT_00468768;
  uStack_58 = 0x40e289;
  (**(code **)(*DAT_00468768 + 0x1c))();
  uStack_58 = 0x10;
  puStack_5c = &DAT_00460970;
  piStack_60 = DAT_00468760;
  uStack_64 = 0x18e;
  uStack_68 = 0xc2;
  piStack_6c = DAT_00468768;
  uStack_70 = 0x40e2ac;
  (**(code **)(*DAT_00468768 + 0x1c))();
  uStack_70 = 0x10;
  (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0x1a6,0x18e,DAT_00468760,&DAT_00460970);
  if (DAT_0042a0b8 == 0xf) {
    fVar6 = (float10)FUN_0040d3a0(0);
    if ((float10)_DAT_00420618 < fVar6) {
      _DAT_0042203c = 127.0;
      DAT_004686d4 = DAT_004686d4 + 1;
      _DAT_00422038 = 0;
    }
    fVar6 = (float10)FUN_0040d290(0);
    if ((float10)_DAT_00420618 < fVar6) {
      DAT_004686d4 = DAT_004686d4 + -1;
      if (DAT_004686d4 < 0) {
        FUN_00411d80(DAT_004687c4);
        DAT_004686d4 = 0;
      }
      _DAT_0042203c = 127.0;
      _DAT_00422038 = 0;
    }
  }
  if (DAT_004686d4 != DAT_00422050) {
    wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02dt_bear_00425f04,DAT_004686d4);
    pFVar3 = (FILE *)FUN_004143d1(&DAT_0043ba98,&DAT_00425f00);
    if (pFVar3 == (FILE *)0x0) {
      _DAT_00468708 = DAT_004686d4;
      DAT_004686d4 = DAT_004686d4 + -1;
      FUN_00411d80(DAT_004687c4);
    }
    else {
      FUN_004146e3(pFVar3);
    }
    uStack_70 = 0;
    piStack_6c = (int *)0xc8;
    uStack_68 = 0xc0;
    uStack_64 = 0x1a4;
    (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0xe0,0xb4,DAT_00468768,&uStack_70,0x10);
    wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02dt_bear_00425f04,DAT_004686d4);
    FUN_00403740();
    uVar2 = FUN_004079b0(&DAT_0043ba98,DAT_0042990c + 0xe0 + DAT_00460988 * 0xb4,DAT_00460988,0x80);
    FUN_00403780();
    DAT_00468710 = DAT_00460980;
    FUN_00411f00();
    if ((char)uVar2 == '\0') {
      return;
    }
    (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    DAT_00422050 = DAT_004686d4;
  }
  if (DAT_0042a0b8 == 0xf) {
    lVar7 = __ftol();
    cVar1 = (char)lVar7;
    iVar14 = 0xc6;
    iVar12 = 0x1b3;
  }
  else {
    lVar7 = __ftol();
    cVar1 = (char)lVar7;
    iVar14 = 0x19a;
    iVar12 = 0xce;
  }
  FUN_0040cef0(iVar12,iVar14,0x140,cVar1);
  _DAT_0042203c = _DAT_0042203c - _DAT_00422084 * _DAT_0042076c;
  if (_DAT_0042203c < _DAT_00420768) {
    _DAT_0042203c = 127.0;
  }
  fVar6 = (float10)FUN_0040d6b0(0);
  if ((float10)_DAT_00420618 < fVar6) {
    _DAT_00422038 = 0;
    DAT_0042a0b8 = DAT_0042a0b8 + 1;
    _DAT_0042203c = 127.0;
  }
  fVar6 = (float10)FUN_0040d4b0(0);
  if ((float10)_DAT_00420618 < fVar6) {
    _DAT_00422038 = 0;
    DAT_0042a0b8 = DAT_0042a0b8 + -1;
    _DAT_0042203c = 127.0;
  }
  if (DAT_0042a0b8 < 0x11) {
    if (DAT_0042a0b8 < 0xf) {
      DAT_0042a0b8 = 0x10;
    }
  }
  else {
    DAT_0042a0b8 = 0xf;
  }
  fVar6 = (float10)FUN_0040d5c0(0);
  if (fVar6 != (float10)_DAT_0042062c) {
    _DAT_0042203c = 127.0;
    _DAT_00422038 = 0;
    FUN_0040c4a0();
    if (DAT_0042a0b8 == 0xf) {
      if (DAT_00468714 != '\0') {
        DAT_00422098 = DAT_0046870c;
      }
      DAT_00422042 = '\x01';
      FUN_00411ec0(DAT_00468824);
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_Random_Seed___d__00425eec);
      }
      DAT_0046870c = DAT_00422098;
      if (DAT_00422098 == 0) {
        DAT_00422098 = 0x2dcd74e7;
      }
      _DAT_004686cc = 0x477fff00;
      DAT_00422090 = 4;
      DAT_0043bdd4 = FUN_00415ce1(DAT_0043bdd4,DAT_0043bdd4,DAT_00422030);
      DAT_0043bddc = FUN_00415ce1(this,DAT_0043bddc,DAT_00422030);
      if ((DAT_0043bdd4 == (int *)0x0) || (DAT_0043bddc == (int *)0x0)) {
        FUN_00411b80(0,s_Out_of_Memory_00425edc);
        return;
      }
      FUN_00407d80();
      if (DAT_00468744 != '\0') {
        FUN_00407e00();
      }
      if (DAT_00422050 == 9) {
        FUN_0040b580(DAT_004220a8);
        lVar7 = __ftol();
        DAT_0043b428 = (undefined4)lVar7;
        FUN_0040b580(DAT_004220ac);
        lVar7 = __ftol();
        DAT_0043b494 = (undefined4)lVar7;
        DAT_0046098c = 0;
        FUN_00410cf0();
        FUN_004118a0();
      }
      else {
        uVar2 = FUN_00407600();
        if ((char)uVar2 == '\0') goto LAB_0040e600;
      }
      if (0 < DAT_0043b42c) {
        puVar4 = &DAT_0043be20;
        iVar12 = DAT_0043b42c;
        do {
          puVar4[-1] = 0x497423f0;
          *puVar4 = 0x497423f0;
          puVar4 = puVar4 + 0x3c;
          iVar12 = iVar12 + -1;
        } while (iVar12 != 0);
      }
      FUN_00411640();
      if (DAT_0046098c == 0) {
        FUN_00411110(3);
        FUN_00411640();
      }
      FUN_00406fb0();
      if (DAT_00468744 != '\0') {
        FUN_00407090();
      }
      iVar12 = 0;
      DAT_00422034 = 0xffffffff;
      if (0 < DAT_0043b42c) {
        do {
          FUN_004105c0(iVar12);
          iVar14 = DAT_0043b42c;
          (&DAT_0043bde0)[iVar12] = 0x3f800000;
          iVar12 = iVar12 + 1;
        } while (iVar12 < iVar14);
      }
      FUN_004081e0();
      FUN_00407170();
      if (DAT_00468744 != '\0') {
        FUN_004072b0();
      }
      FUN_0040b660();
      iVar12 = DAT_0043b42c + 1;
      if (0 < iVar12) {
        puVar4 = &DAT_0043becc;
        do {
          *puVar4 = 0x1f400;
          puVar4 = puVar4 + 0x3c;
          iVar12 = iVar12 + -1;
        } while (iVar12 != 0);
      }
      FUN_00411f00();
    }
    else if (DAT_0042a0b8 == 0x10) {
      DAT_00422042 = '\x01';
      DAT_00422041 = 1;
      DAT_0042a0b8 = 3;
      DAT_00422090 = 2;
      _DAT_00422038 = 0;
    }
  }
LAB_0040e600:
  fVar6 = FUN_0040d260();
  if (fVar6 != (float10)_DAT_0042062c) {
    DAT_0042a0b8 = 3;
    DAT_00422042 = '\x01';
    DAT_00422041 = 1;
    DAT_00422090 = 2;
    _DAT_00422038 = 0;
    return;
  }
  if (DAT_00422090 == 3) {
    if ((DAT_00468714 != '\0') && (DAT_00422050 == 9)) {
      uVar5 = FUN_0040ea10();
      uVar5 = uVar5 & 0xff;
      if (uVar5 != 0) {
        if ((uVar5 == 8) || (uVar5 == 0x9f)) {
          DAT_004686b4 = DAT_004686b4 + -1;
          DAT_0046870c = DAT_0046870c / 10;
        }
        else {
          iVar12 = uVar5 - 0x30;
          if (((iVar12 < 0) || (9 < iVar12)) || (0x19999999 < DAT_0046870c)) goto LAB_0040e949;
          DAT_0046870c = iVar12 + DAT_0046870c * 10;
        }
        uStack_64 = 0xa0;
        uStack_68 = 600;
        piStack_6c = (int *)0x96;
        uStack_70 = 1;
        (**(code **)(*DAT_00468768 + 0x1c))
                  (DAT_00468768,0,DAT_00468710 + 0xba,DAT_00468768,&uStack_70,0x10);
      }
LAB_0040e949:
      FUN_00403740();
      wsprintfA(&DAT_0043ba98,s_Fractal_Seed____u_00425ec8,DAT_0046870c);
      iVar13 = 0;
      bVar11 = 0;
      bVar10 = 0xc;
      bVar9 = 0xc;
      bVar8 = 0;
      iVar14 = 1;
      iVar12 = DAT_00468710 + 0xba;
      uVar5 = 1;
      lVar7 = __ftol();
      FUN_0040a540((int)lVar7,iVar12,uVar5,iVar14,bVar8,bVar9,bVar10,bVar11,iVar13);
      FUN_00403780();
      (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
      return;
    }
    uStack_70 = 1;
    piStack_6c = (int *)0x96;
    uStack_68 = 600;
    uStack_64 = 0xa0;
    (**(code **)(*DAT_00468768 + 0x1c))
              (DAT_00468768,0,DAT_00468710 + 0xba,DAT_00468768,&uStack_70,0x10);
  }
  return;
}



/* 0040ea10 FUN_0040ea10 uint __stdcall FUN_0040ea10(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint FUN_0040ea10(void)

{
  char cVar1;
  byte bVar2;
  undefined4 in_EAX;
  int iVar3;
  uint uVar4;
  char cVar5;
  
  cVar1 = '\0';
  cVar5 = ' ';
  if (_DAT_00422038 < _DAT_004206cc) {
    return CONCAT22((short)((uint)in_EAX >> 0x10),
                    (ushort)(_DAT_00422038 < _DAT_004206cc) << 8 |
                    (ushort)(NAN(_DAT_00422038) || NAN(_DAT_004206cc)) << 10 |
                    (ushort)(_DAT_00422038 == _DAT_004206cc) << 0xe);
  }
  iVar3 = 0;
  do {
    if ((char)(&DAT_0043bb98)[iVar3] < '\0') {
      cVar1 = (char)iVar3;
    }
  } while ((((cVar1 == '\0') || (cVar1 == '*')) || (cVar1 == '6')) &&
          (iVar3 = iVar3 + 1, iVar3 < 0x100));
  if (DAT_0043bbc2 < '\0') {
    cVar5 = '\0';
  }
  if (DAT_0043bbce < '\0') {
    cVar5 = '\0';
  }
  uVar4 = FUN_00412da0(cVar1);
  bVar2 = (byte)uVar4;
  if ((0x40 < bVar2) && (bVar2 < 0x80)) {
    uVar4 = CONCAT31((int3)(uVar4 >> 8),bVar2 + cVar5);
  }
  if ((char)uVar4 == -1) {
    return uVar4 & 0xffffff00;
  }
  if ((char)uVar4 != '\0') {
    _DAT_00422038 = 0.0;
  }
  return uVar4;
}



/* 0040eab0 FUN_0040eab0 undefined __stdcall FUN_0040eab0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040eab0(void)

{
  int *piVar1;
  char cVar2;
  int *piVar3;
  undefined4 *puVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  uint uVar9;
  undefined *puVar10;
  undefined *puVar11;
  undefined *puVar12;
  bool bVar13;
  float10 fVar14;
  longlong lVar15;
  byte bVar16;
  byte bVar17;
  uint local_c;
  int local_8;
  
  if (DAT_00422045 != '\0') {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_____highScore_____00425f94);
    }
    DAT_004686b8 = 0;
    uVar9 = 10;
    DAT_004686bc = 0;
    _DAT_004686c0 = 0;
    DAT_004686b4 = 0;
    DAT_00422045 = '\0';
    DAT_004686c2 = '\0';
    local_c = 10;
    if ((DAT_00422047 == '\0') || (DAT_0043b42c == 1)) {
      local_c = 0;
      uVar9 = 0;
    }
    iVar8 = 0;
    iVar6 = DAT_0043b42c;
    if (DAT_0043b42c < 1) {
LAB_0040ec3b:
      FUN_00412dd0();
      _DAT_0042203c = 127.0;
      return;
    }
    do {
      iVar7 = 0;
      piVar1 = &DAT_0043bebc + iVar8 * 0x3c;
      piVar3 = &DAT_0045fca0 + uVar9;
      while (*piVar1 <= *piVar3) {
        iVar7 = iVar7 + 1;
        piVar3 = piVar3 + 1;
        if (9 < iVar7) goto LAB_0040ec28;
      }
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_newHighscore__d_00425f80);
      }
      if (iVar7 < 9) {
        puVar4 = &DAT_0045fcc4 + uVar9;
        iVar6 = 9 - iVar7;
        puVar11 = &DAT_00460210 + uVar9 * 0x20;
        do {
          *puVar4 = puVar4[-1];
          puVar4 = puVar4 + -1;
          puVar10 = puVar11 + -0x20;
          puVar12 = puVar11;
          for (iVar5 = 0x20; iVar5 != 0; iVar5 = iVar5 + -1) {
            *puVar12 = *puVar10;
            puVar10 = puVar10 + 1;
            puVar12 = puVar12 + 1;
          }
          iVar6 = iVar6 + -1;
          uVar9 = local_c;
          puVar11 = puVar11 + -0x20;
        } while (iVar6 != 0);
      }
      iVar7 = uVar9 + iVar7;
      DAT_004686c2 = '\x01';
      (&DAT_0045fca0)[iVar7] = *piVar1;
      wsprintfA((LPSTR)(&DAT_004600f0 + iVar7 * 8),&DAT_00425f7c,&DAT_0043b408 + iVar8 * 0x10);
      iVar6 = DAT_0043b42c;
      bVar13 = DAT_0043b42c == 2;
      (&DAT_004686c0)[iVar8] = 1;
      (&DAT_004686b8)[iVar8] = iVar7;
      uVar9 = local_c;
      if (((bVar13) && (iVar8 == 1)) && (iVar7 <= DAT_004686b8)) {
        DAT_004686b8 = DAT_004686b8 + 1;
      }
LAB_0040ec28:
      iVar8 = iVar8 + 1;
      *piVar1 = 0;
      if (iVar6 <= iVar8) goto LAB_0040ec3b;
    } while( true );
  }
  if (((char)_DAT_004686c0 == '\0') && ((char)((ushort)_DAT_004686c0 >> 8) == '\0')) {
    lVar15 = __ftol();
    cVar2 = (char)lVar15;
  }
  else {
    cVar2 = '\x01';
  }
  FUN_0040cef0(0xf0,0x19a,0x140,cVar2);
  _DAT_0042203c = _DAT_0042203c - _DAT_00422084 * _DAT_0042076c;
  if (_DAT_0042203c < _DAT_00420768) {
    _DAT_0042203c = 127.0;
  }
  local_8 = 0x8c;
  if ((DAT_00422047 != '\0') && (DAT_0043b42c == 2)) {
    local_8 = 0x186;
  }
  iVar6 = 0;
  if (0 < DAT_0043b42c) {
    do {
      if ((&DAT_004686c0)[iVar6] != '\0') {
        iVar8 = (&DAT_004686b8)[iVar6];
        if (9 < iVar8) {
          iVar8 = iVar8 + -10;
        }
        local_c = FUN_0040ea10();
        local_c = local_c & 0xff;
        if ((local_c == 8) || (local_c == 0x9f)) {
          DAT_004686b4 = DAT_004686b4 + -1;
          iVar7 = DAT_004686b4 + (&DAT_004686b8)[iVar6] * 0x20;
          *(undefined1 *)(iVar7 + 0x4600f0) = 0;
          *(undefined1 *)((int)&DAT_004600f0 + iVar7 + 1) = 0;
LAB_0040ed55:
          local_c = 0;
        }
        else if (0x80 < local_c) goto LAB_0040ed55;
        if (DAT_004686b4 < 0) {
          DAT_004686b4 = 0;
        }
        FUN_004037a0();
        if (local_c == 0 || DAT_004686b4 < 8) {
          if (0x1b < local_c) {
            iVar7 = (&DAT_004686b8)[iVar6] * 0x20 + DAT_004686b4;
            DAT_004686b4 = DAT_004686b4 + 1;
            *(char *)((int)&DAT_004600f0 + iVar7) = (char)local_c;
            *(undefined1 *)((int)&DAT_004600f0 + iVar7 + 1) = 0;
          }
        }
        else {
          FUN_00411d80(DAT_004687c4);
          if (0x1b < local_c) {
            local_c = 0;
          }
        }
        wsprintfA(&DAT_0043ba98,s__00425f70);
        iVar8 = iVar8 * 0x14 + 0xb9;
        local_8 = local_8 + 0x32;
        bVar17 = (byte)(&DAT_0043bedc)[iVar6 * 0x3c];
        lVar15 = __ftol();
        FUN_0040a460(local_8,iVar8,2,2,(byte)(&DAT_0043bee0)[iVar6 * 0x3c],(byte)lVar15,bVar17);
        wsprintfA(&DAT_0043ba98,&DAT_00425f7c,&DAT_004600f0 + (&DAT_004686b8)[iVar6] * 8);
        bVar17 = (byte)(&DAT_0043bedc)[iVar6 * 0x3c];
        iVar7 = 0;
        bVar16 = 0;
        lVar15 = __ftol();
        FUN_0040a540(local_8,iVar8,2,2,(byte)(&DAT_0043bee0)[iVar6 * 0x3c],(byte)lVar15,bVar17,
                     bVar16,iVar7);
        fVar14 = (float10)FUN_0040d5c0(0);
        if (((fVar14 != (float10)_DAT_0042062c) || (local_c == 0xd)) || (local_c == 0x1b)) {
          (&DAT_004686c0)[iVar6] = 0;
          FUN_00408490();
          _DAT_0042203c = 127.0;
          DAT_004686b4 = 0;
          wsprintfA(&DAT_0043ba98,s__00425f60);
          FUN_0040a460(local_8,iVar8,2,2,0,0x65,1);
          wsprintfA(&DAT_0043ba98,&DAT_00425f5c,&DAT_004600f0 + (&DAT_004686b8)[iVar6] * 8);
          FUN_0040a460(local_8,iVar8,2,2,0,0x65,1);
          wsprintfA(&DAT_0043b408 + iVar6 * 0x10,&DAT_00425f7c,
                    &DAT_004600f0 + (&DAT_004686b8)[iVar6] * 8);
        }
        FUN_00403850();
        (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
        break;
      }
      iVar6 = iVar6 + 1;
    } while (iVar6 < DAT_0043b42c);
  }
  fVar14 = (float10)FUN_0040d5c0(0);
  if ((fVar14 != (float10)_DAT_0042062c) ||
     (fVar14 = FUN_0040d260(), fVar14 != (float10)_DAT_0042062c)) {
    DAT_0043bebc = 0;
    DAT_0043bfac = 0;
    FUN_00408490();
    DAT_00422045 = '\x01';
    if (DAT_004686c2 != '\0') {
      DAT_00422090 = 3;
      DAT_00422042 = 1;
      _DAT_00422038 = 0;
      return;
    }
    DAT_00422090 = 2;
    DAT_00422041 = 1;
    DAT_0042a0b8 = 4;
    _DAT_00422038 = 0;
  }
  return;
}



/* 0040eff0 FUN_0040eff0 undefined __stdcall FUN_0040eff0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040eff0(void)

{
  int iVar1;
  float10 fVar2;
  undefined8 uVar3;
  
  if (DAT_00422040 != '\0') {
    DAT_00422040 = '\0';
    _DAT_004686fc = 1400.0;
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_____SplashScreen_____0042609c);
    }
    FUN_00403740();
    FUN_004079b0(s_gameData_gfx_splash_bear_00426080,DAT_0042990c,DAT_00460988,0);
    FUN_00403780();
    FUN_00411f00();
    (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    while( true ) {
      uVar3 = FUN_0040df80();
      iVar1 = (int)uVar3;
      if (iVar1 == -1) break;
      do {
        FUN_004037a0();
        FUN_004079b0(s_gameData_gfx_stuck_bear_00426068,
                     DAT_004220a8 / 2 + -0xa0 +
                     DAT_0042990c + (DAT_004220ac / 2 + -0x30) * DAT_00460988,DAT_00460988,0);
        FUN_00411f00();
        wsprintfA(&DAT_0043ba98,&DAT_00426060,&DAT_0042e0e8 + (int)uVar3 * 0x244);
        FUN_0040a540(0xaf,0xd2,2,0,1,0xdf,0xf,0,0);
        wsprintfA(&DAT_0043ba98,s_is_sticking__Please_try_to_cente_00426038);
        FUN_0040a540(0xaf,0xeb,2,0,1,0xdf,0xf,0,0);
        wsprintfA(&DAT_0043ba98,s_controller_and_or_push_the_butto_00426014);
        FUN_0040a540(0xaf,0x104,2,0,1,0xdf,0xf,0,0);
        wsprintfA(&DAT_0043ba98,s_Press__Esc__to_disable_it__00425ff8);
        FUN_0040a540(0xe6,0x127,2,0,1,0xdf,0xf,0,0);
        FUN_00403850();
        (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
        FUN_00408400();
        fVar2 = FUN_0040d260();
        if (fVar2 != (float10)_DAT_0042062c) {
          FUN_0040df00(iVar1);
          do {
            FUN_00408400();
            fVar2 = FUN_0040d260();
          } while (fVar2 != (float10)_DAT_0042062c);
        }
        uVar3 = FUN_0040df80();
      } while ((int)uVar3 != -1);
    }
    FUN_00403740();
    FUN_004079b0(s_gameData_gfx_splash_bear_00426080,DAT_0042990c,DAT_00460988,0);
    FUN_00403780();
    FUN_00411f00();
    (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    FUN_00412930();
    FUN_00411e40(DAT_00468824);
  }
  _DAT_004686fc = _DAT_004686fc - _DAT_00422084;
  FUN_004037a0();
  wsprintfA(&DAT_0043ba98,&DAT_00425f7c,s_Licence__Full_Version_004222cc);
  FUN_0040a540(10,0x1b2,1,0,0,0x21,0,0,0);
  wsprintfA(&DAT_0043ba98,&DAT_00425f7c,s_Please_donate_a_suitable_amount__00425fc4);
  FUN_0040a540(10,0x1bf,1,0,0,0x21,0,0,0);
  wsprintfA(&DAT_0043ba98,s_Version___s_00425fb8,&DAT_004222c4);
  FUN_0040a540(10,0x1d1,1,0,0,0x21,0,0,0);
  FUN_00403850();
  if (((_DAT_004686fc < _DAT_00420648) || (fVar2 = FUN_0040d260(), fVar2 != (float10)_DAT_0042062c))
     || (fVar2 = (float10)FUN_0040d5c0(0), fVar2 != (float10)_DAT_0042062c)) {
    FUN_00412440();
    DAT_00422090 = 2;
    _DAT_00422038 = 0;
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_splashFPS__d_00425fa8);
    }
  }
  return;
}



/* 0040f390 FUN_0040f390 undefined __fastcall FUN_0040f390(undefined4 param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __fastcall FUN_0040f390(undefined4 param_1)

{
  char cVar1;
  char cVar2;
  ushort uVar3;
  uint uVar4;
  uint uVar5;
  int iVar6;
  undefined4 *puVar7;
  undefined1 uVar8;
  undefined4 *puVar9;
  int iVar10;
  uint uVar11;
  undefined1 *puVar12;
  int iVar13;
  float10 fVar14;
  longlong lVar15;
  byte bVar16;
  byte bVar17;
  undefined1 local_1;
  
  cVar2 = DAT_00444cf0;
  if (DAT_00422044 == '\0') {
    iVar10 = 0;
    (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0,0,DAT_00468770,0,0x10);
    _DAT_00460970 = 0;
    _DAT_00460974 = 0x52;
    _DAT_00460978 = 0x84;
    _DAT_0046097c = 0x61;
    if (DAT_0043b460 != '\0') {
      _DAT_00460974 = 0x61;
      _DAT_0046097c = 0x71;
    }
    (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0x122,0x153,DAT_00468778,&DAT_00460970,0x10);
    _DAT_00460970 = 8;
    _DAT_00460974 = 0x86;
    _DAT_0046097c = 0x95;
    _DAT_00460978 = 0x84;
    if (DAT_00468745 == '\0') {
      DAT_00468744 = 0;
    }
    else {
      _DAT_00460974 = 0x74;
      _DAT_0046097c = 0x84;
      DAT_00468744 = 1;
      if (DAT_00468754 == 0) {
        FUN_00406d60(DAT_004220a8,DAT_004220ac);
        FUN_00411f00();
      }
    }
    if (DAT_00468740 < 2) {
      _DAT_00460974 = 0x97;
      _DAT_0046097c = 0xa7;
    }
    (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0x146,0x168,DAT_00468778,&DAT_00460970,0x10);
    _DAT_00460970 = 1;
    if (DAT_004220a5 == '\0') {
      _DAT_00460974 = 0xa8;
      _DAT_0046097c = 0xb8;
    }
    else {
      _DAT_00460974 = 0xb8;
      _DAT_0046097c = 200;
    }
    (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0x153,0x140,DAT_00468778,&DAT_00460970,0x10);
    iVar6 = DAT_0042a0b8;
    if (DAT_004220a4 == '\0') {
      iVar13 = 0x1cc;
      iVar10 = 0x113;
    }
    else {
      iVar13 = 0xb9;
    }
    if (10 < DAT_0042a0b8) {
      iVar13 = 0x140;
      iVar10 = 0;
    }
    lVar15 = __ftol();
    cVar2 = (char)lVar15;
    if (DAT_00468704 != '\0') {
      cVar2 = '\x7f';
    }
    FUN_0040cef0((&DAT_00460780)[iVar6] + iVar10,(&DAT_00460870)[iVar6],iVar13,cVar2);
    FUN_004037a0();
    FUN_0040cf90(DAT_0043be50);
    FUN_0040a540(DAT_00460798 + 0x82,DAT_00460888 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043be54);
    FUN_0040a540(DAT_0046079c + 0x82,DAT_0046088c + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043be4c);
    FUN_0040a540(DAT_0046079c + 0x82,DAT_00460890 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043be58);
    FUN_0040a540(DAT_004607a0 + 0x82,DAT_00460894 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043be5c);
    FUN_0040a540(DAT_004607a4 + 0x82,DAT_00460898 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043bf40);
    FUN_0040a540(DAT_00460798 + 0x195,DAT_00460888 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043bf44);
    FUN_0040a540(DAT_0046079c + 0x195,DAT_0046088c + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043bf3c);
    FUN_0040a540(DAT_0046079c + 0x195,DAT_00460890 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043bf48);
    FUN_0040a540(DAT_004607a0 + 0x195,DAT_00460894 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_0040cf90(DAT_0043bf4c);
    FUN_0040a540(DAT_004607a4 + 0x195,DAT_00460898 + -5,2,0,0x7f,0x65,0,0,0);
    FUN_00403850();
    if (DAT_00468704 == '\0') {
      if ((DAT_0042a0b8 < 0xb) &&
         ((fVar14 = (float10)FUN_0040d290(0), fVar14 != (float10)_DAT_0042062c ||
          (fVar14 = (float10)FUN_0040d3a0(0), fVar14 != (float10)_DAT_0042062c)))) {
        _DAT_00422038 = 0;
        DAT_004220a4 = DAT_004220a4 == '\0';
        _DAT_0042203c = 127.0;
      }
      fVar14 = (float10)FUN_0040d6b0(0);
      if (fVar14 != (float10)_DAT_0042062c) {
        _DAT_00422038 = 0;
        DAT_0042a0b8 = DAT_0042a0b8 + 1;
        _DAT_0042203c = 127.0;
      }
      fVar14 = (float10)FUN_0040d4b0(0);
      if (fVar14 != (float10)_DAT_0042062c) {
        _DAT_00422038 = 0;
        DAT_0042a0b8 = DAT_0042a0b8 + -1;
        _DAT_0042203c = 127.0;
      }
    }
    if (DAT_0042a0b8 < 0xf) {
      if (DAT_0042a0b8 < 6) {
        DAT_0042a0b8 = 0xe;
      }
    }
    else {
      DAT_0042a0b8 = 6;
    }
    fVar14 = FUN_0040d260();
    if (fVar14 != (float10)_DAT_0042062c) {
      if (DAT_00468704 == '\0') {
        FUN_0040c4f0();
        FUN_0040c7d0();
        DAT_00422090 = 2;
        DAT_00422041 = 1;
        DAT_0042a0b8 = 2;
        FUN_0040de30();
        DAT_004686e0 = 1;
        FUN_00408490();
      }
      else {
        DAT_00468704 = '\0';
      }
      FUN_00408490();
      _DAT_00422038 = 0;
      _DAT_0042203c = 127.0;
    }
    if ((DAT_00468704 != '\0') && (DAT_0042a0b8 < 0xb)) {
      uVar4 = FUN_00408570();
      FUN_004037a0();
      wsprintfA(&DAT_0043ba98,s_Press_Key__004260b4);
      iVar6 = DAT_0042a0b8;
      bVar17 = 1;
      bVar16 = 1;
      lVar15 = __ftol();
      FUN_0040a460((&DAT_00460780)[iVar6] + 0x82 + iVar10,(&DAT_00460870)[iVar6] + -5,2,0,
                   (byte)lVar15,bVar16,bVar17);
      FUN_00403850();
      if (uVar4 != 0) {
        uVar5 = (uint)(DAT_004220a4 == '\0');
        if (DAT_0042a0b8 - 6U < 5) {
          uVar11 = (int)uVar4 >> 8;
          switch(DAT_0042a0b8) {
          case 6:
            (&DAT_0043be50)[uVar5 * 0x3c] = uVar4;
            puVar7 = &DAT_0042e0c4 + (uVar11 & 0x7f) * 0x91;
            puVar9 = &DAT_0043be70 + uVar5 * 0x3c;
            break;
          case 7:
            (&DAT_0043be54)[uVar5 * 0x3c] = uVar4;
            puVar7 = &DAT_0042e0c4 + (uVar11 & 0x7f) * 0x91;
            puVar9 = &DAT_0043be80 + uVar5 * 0x3c;
            break;
          case 8:
            (&DAT_0043be4c)[uVar5 * 0x3c] = uVar4;
            puVar7 = &DAT_0042e0c4 + (uVar11 & 0x7f) * 0x91;
            puVar9 = &DAT_0043be60 + uVar5 * 0x3c;
            break;
          case 9:
            (&DAT_0043be58)[uVar5 * 0x3c] = uVar4;
            puVar7 = &DAT_0042e0c4 + (uVar11 & 0x7f) * 0x91;
            puVar9 = &DAT_0043be90 + uVar5 * 0x3c;
            break;
          case 10:
            (&DAT_0043be5c)[uVar5 * 0x3c] = uVar4;
            puVar7 = &DAT_0042e0c4 + (uVar11 & 0x7f) * 0x91;
            puVar9 = &DAT_0043bea0 + uVar5 * 0x3c;
          }
          *puVar9 = *puVar7;
          puVar9[1] = puVar7[1];
          puVar9[2] = puVar7[2];
          puVar9[3] = puVar7[3];
        }
        DAT_00468704 = '\0';
        _DAT_0042203c = 127.0;
        _DAT_00422038 = 0;
        FUN_0040c4a0();
      }
    }
    uVar3 = FUN_00408640();
    if (((char)uVar3 != '\0') && (DAT_00468704 == '\0')) {
      _DAT_00422038 = 0;
      _DAT_0042203c = 127.0;
      switch(DAT_0042a0b8) {
      case 6:
      case 7:
      case 8:
      case 9:
      case 10:
        DAT_00468704 = '\x01';
        break;
      case 0xb:
        DAT_004220a5 = DAT_004220a5 == '\0';
        if ((bool)DAT_004220a5) {
          FUN_00411e40(DAT_00468824);
        }
        else {
          FUN_00411ec0(DAT_00468824);
        }
        break;
      case 0xc:
        DAT_0043b460 = DAT_0043b460 == '\0';
        break;
      case 0xd:
        DAT_00468745 = DAT_00468745 == '\0';
        if (DAT_00468740 == 1) {
          FUN_00411d80(DAT_004687c4);
          DAT_00468745 = '\0';
        }
        break;
      case 0xe:
        FUN_0040c4f0();
        FUN_0040c7d0();
        DAT_00422090 = 2;
        DAT_00422041 = 1;
        _DAT_00422038 = 0;
        DAT_0042a0b8 = 2;
        FUN_0040de30();
        DAT_004686e0 = 1;
        FUN_00408490();
      }
    }
    _DAT_0042203c = _DAT_0042203c - _DAT_00422084 * _DAT_0042076c;
    if (_DAT_0042203c < _DAT_00420768) {
      _DAT_0042203c = 127.0;
    }
    return;
  }
  DAT_004686e0 = 0;
  DAT_0042a0b8 = 6;
  _DAT_0042203c = 127.0;
  DAT_00422044 = '\0';
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____options_____004260e4);
  }
  FUN_00403740();
  FUN_004079b0(s_gameData_gfx_optionsMenu_bear_004260c4,DAT_0042990c,DAT_00460988,0);
  local_1 = (undefined1)((uint)param_1 >> 0x18);
  puVar12 = &DAT_004494f0;
  iVar10 = 0xb1;
  do {
    iVar6 = 0;
    do {
      cVar1 = puVar12[iVar6];
      if (cVar1 != cVar2) {
        uVar8 = (undefined1)DAT_0043bfcc;
        if ((cVar1 != -0x3f) && (uVar8 = local_1, cVar1 == -0x3e)) {
          uVar8 = (undefined1)DAT_0043bfd0;
        }
        *(char *)(iVar6 + 0xfd + iVar10 * DAT_00460988 + DAT_0042990c) = cVar1;
        *(undefined1 *)(iVar10 * DAT_00460988 + DAT_0042990c + 0x210 + iVar6) = uVar8;
        local_1 = uVar8;
      }
      iVar6 = iVar6 + 1;
    } while (iVar6 < 0x18);
    puVar12 = puVar12 + 0xc0;
    iVar6 = iVar10 + -0xb0;
    iVar10 = iVar10 + 1;
  } while (iVar6 < 0x18);
  FUN_00403780();
  (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
  (**(code **)(*DAT_00468770 + 0x1c))(DAT_00468770,0,0,DAT_00468768,0,0x10);
  DAT_004220a4 = '\x01';
  DAT_00468704 = '\0';
  FUN_0040dd60();
  FUN_0040d8f0();
  FUN_0040d9b0();
  FUN_0040cd80();
  return;
}



/* 0040fd90 FUN_0040fd90 undefined __stdcall FUN_0040fd90(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0040fd90(void)

{
  int iVar1;
  float10 fVar2;
  longlong lVar3;
  
  if (DAT_00422041 != '\0') {
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_____MainMenu_____00426114);
    }
    FUN_00403740();
    FUN_004079b0(s_gameData_gfx_mainMenu_bear_004260f8,DAT_0042990c,DAT_00460988,0);
    FUN_00403780();
    DAT_0043bdd0 = (**(code **)(*DAT_00468770 + 0x1c))(DAT_00468770,0,0,DAT_00468768,0,0x10);
    DAT_0043bdd0 = (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    FUN_00411f00();
    _DAT_0042203c = 127.0;
  }
  _DAT_00460970 = 0xc3;
  _DAT_00460974 = 0x87;
  _DAT_00460978 = 0x1c3;
  _DAT_0046097c = 0x186;
  (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0,0,DAT_00468770,0,0x10);
  fVar2 = (float10)FUN_0040d6b0(0);
  if ((float)((float10)_DAT_00420618 < fVar2) != _DAT_0042062c) {
    _DAT_00422038 = 0;
    DAT_0042a0b8 = DAT_0042a0b8 + 1;
    _DAT_0042203c = 127.0;
  }
  fVar2 = (float10)FUN_0040d4b0(0);
  if ((float10)_DAT_00420618 < fVar2) {
    _DAT_00422038 = 0;
    DAT_0042a0b8 = DAT_0042a0b8 + -1;
    _DAT_0042203c = 127.0;
  }
  if (DAT_0042a0b8 < 6) {
    if (DAT_0042a0b8 < 0) {
      DAT_0042a0b8 = 5;
    }
  }
  else {
    DAT_0042a0b8 = 0;
  }
  if (DAT_00422047 != '\0') {
    _DAT_00460974 = 0x28;
    _DAT_0046097c = 0x3d;
    if (DAT_0043b42c != 1) goto LAB_0040ff64;
  }
  _DAT_00460974 = 0x3d;
  _DAT_0046097c = 0x51;
LAB_0040ff64:
  _DAT_00460978 = 0xbf;
  _DAT_00460970 = 0;
  (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0xe2,0xb0,DAT_00468778,&DAT_00460970,0x10);
  _DAT_00460978 = 0xbf;
  _DAT_00460970 = 0;
  if (DAT_0043b42c == 1) {
    _DAT_00460974 = 0;
    _DAT_0046097c = 0x14;
  }
  else {
    _DAT_00460974 = 0x14;
    _DAT_0046097c = 0x28;
  }
  (**(code **)(*DAT_00468768 + 0x1c))(DAT_00468768,0xe1,0x8d,DAT_00468778,&DAT_00460970,0x10);
  iVar1 = DAT_0042a0b8;
  lVar3 = __ftol();
  FUN_0040cef0((&DAT_00460780)[iVar1],(&DAT_00460870)[iVar1],0x140,(char)lVar3);
  _DAT_0042203c = _DAT_0042203c - _DAT_00422084 * _DAT_0042076c;
  if (_DAT_0042203c < _DAT_00420768) {
    _DAT_0042203c = 127.0;
  }
  if (DAT_00422041 != '\0') {
    (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    DAT_00422041 = '\0';
    FUN_00408490();
  }
  fVar2 = (float10)FUN_0040d5c0(0);
  if (fVar2 != (float10)_DAT_0042062c) {
    _DAT_0042203c = 127.0;
    _DAT_00422038 = 0;
    FUN_0040c4a0();
    switch(DAT_0042a0b8) {
    case 0:
      DAT_0043b42c = 3 - DAT_0043b42c;
      break;
    case 1:
      DAT_00422047 = DAT_00422047 == '\0';
      break;
    case 2:
      DAT_00422090 = 6;
      DAT_00422044 = 1;
      break;
    case 3:
      DAT_00422042 = 1;
      DAT_00422090 = 3;
      break;
    case 4:
      DAT_00422045 = 1;
      DAT_00422090 = 7;
      break;
    case 5:
      DAT_004686e0 = 0;
      FUN_0040b5b0(0xff,0xff,0xff);
      PostMessageA(DAT_0043bcc4,0x10,0,0);
    }
  }
  fVar2 = FUN_0040d260();
  if (fVar2 != (float10)_DAT_0042062c) {
    FUN_0040b5b0(0xff,0xff,0xff);
    PostMessageA(DAT_0043bcc4,0x10,0,0);
    _DAT_00422038 = 0;
  }
  return;
}



/* 004101a0 FUN_004101a0 undefined __stdcall FUN_004101a0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004101a0(void)

{
  int iVar1;
  int iVar2;
  int *piVar3;
  float10 fVar4;
  longlong lVar5;
  
  if (DAT_00422046 != '\0') {
    FUN_0040b7d0();
    FUN_00411e40(DAT_00468824);
    FUN_00408490();
    DAT_00422046 = '\0';
    DAT_0043be3c = 0;
    DAT_0043bf2c = 0;
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_____gameOver_____0042618c);
    }
    iVar2 = 10;
    if ((DAT_00422047 == '\0') || (DAT_0043b42c == 1)) {
      iVar2 = 0;
    }
    iVar1 = 0;
    if (0 < DAT_0043b42c) {
      piVar3 = &DAT_0043bebc;
      do {
        if ((int)(&DAT_0045fcc4)[iVar2] < *piVar3) {
          DAT_00422090 = 7;
          DAT_00422046 = '\x01';
          _DAT_00422038 = 0;
          return;
        }
        iVar1 = iVar1 + 1;
        piVar3 = piVar3 + 0x3c;
      } while (iVar1 < DAT_0043b42c);
    }
    FUN_00403740();
    FUN_004079b0(s_gameData_gfx_gameOver_bear_00426170,DAT_0042990c,DAT_00460988,0);
    FUN_00403780();
    FUN_00411f00();
    FUN_004037a0();
    _DAT_0042203c = 127.0;
    if (DAT_0043b42c == 1) {
      wsprintfA(&DAT_0043ba98,s_You_got__d_points__0042615c,DAT_0043bebc);
      FUN_0040a540(0xf2,0xdc,2,1,0,0x65,0,0,0);
    }
    else {
      if (DAT_0043bfac < DAT_0043bebc) {
        wsprintfA(&DAT_0043ba98,s_1__Player1_00426150);
        FUN_0040a540(0xfc,0xdc,2,0,(byte)DAT_0043bedc,0x65,0,0,0);
        wsprintfA(&DAT_0043ba98,&DAT_0042614c,DAT_0043bebc);
        FUN_0040a7b0(0x188,0xdc,2,0,'\0','e','\0','\0');
        wsprintfA(&DAT_0043ba98,s_2__Player2_00426140);
        FUN_0040a540(0xfc,0xf0,2,0,(byte)DAT_0043bfcc,0x65,0,0,0);
        iVar2 = DAT_0043bfac;
      }
      else if (DAT_0043bebc < DAT_0043bfac) {
        wsprintfA(&DAT_0043ba98,s_1__Player2_00426134);
        FUN_0040a540(0xfc,0xdc,2,0,(byte)DAT_0043bfcc,0x65,0,0,0);
        wsprintfA(&DAT_0043ba98,&DAT_0042614c,DAT_0043bfac);
        FUN_0040a7b0(0x188,0xdc,2,0,'\0','e','\0','\0');
        wsprintfA(&DAT_0043ba98,s_2__Player1_00426128);
        FUN_0040a540(0xfc,0xf0,2,0,(byte)DAT_0043bedc,0x65,0,0,0);
        iVar2 = DAT_0043bebc;
      }
      else {
        wsprintfA(&DAT_0043ba98,s_1__Player1_00426150);
        FUN_0040a540(0xfc,0xdc,2,0,(byte)DAT_0043bee0,0x65,0,0,0);
        wsprintfA(&DAT_0043ba98,&DAT_0042614c,DAT_0043bebc);
        FUN_0040a7b0(0x188,0xdc,2,0,'\0','e','\0','\0');
        wsprintfA(&DAT_0043ba98,s_1__Player2_00426134);
        FUN_0040a540(0xfc,0xf0,2,0,(byte)DAT_0043bfd0,0x65,0,0,0);
        iVar2 = DAT_0043bfac;
      }
      wsprintfA(&DAT_0043ba98,&DAT_0042614c,iVar2);
      FUN_0040a7b0(0x188,0xf0,2,0,'\0','e','\0','\0');
    }
    FUN_00403850();
    (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
    FUN_00412aa0();
    FUN_00408490();
    DAT_0043bebc = 0;
    DAT_0043bfac = 0;
  }
  lVar5 = __ftol();
  FUN_0040cef0(0xd9,0x19a,0x140,(char)lVar5);
  _DAT_0042203c = _DAT_0042203c - _DAT_00422084 * _DAT_0042076c;
  if (_DAT_0042203c < _DAT_00420768) {
    _DAT_0042203c = 127.0;
  }
  fVar4 = (float10)FUN_0040d5c0(0);
  if ((fVar4 == (float10)_DAT_0042062c) && (fVar4 = FUN_0040d260(), fVar4 == (float10)_DAT_0042062c)
     ) {
    return;
  }
  FUN_00408490();
  DAT_00422090 = 3;
  DAT_00422046 = '\x01';
  _DAT_00422038 = 0;
  return;
}



/* 004105c0 FUN_004105c0 undefined __cdecl FUN_004105c0(int param_1) */

void __cdecl FUN_004105c0(int param_1)

{
  uint uVar1;
  int iVar2;
  int *piVar3;
  float10 fVar4;
  longlong lVar5;
  int local_10;
  int local_c;
  int local_8;
  int local_4;
  
  if (DAT_0046098c < DAT_0043b42c) {
    DAT_0046098c = 0;
  }
  if ((DAT_0046098c < 0) || (1 < DAT_0046098c)) {
    if (DAT_0043b42c == 1) {
      do {
        iVar2 = FUN_0040b580(DAT_0046098c - 1);
      } while (iVar2 == DAT_00422034);
      DAT_00422034 = iVar2;
      lVar5 = __ftol();
      local_10 = (int)lVar5;
      lVar5 = __ftol();
      local_c = (int)lVar5;
      piVar3 = DAT_004686e4;
    }
    else {
      local_8 = 200;
      local_4 = 0xfa;
      do {
        FUN_0040b580(DAT_0046098c - 1);
        lVar5 = __ftol();
        local_10 = (int)lVar5;
        lVar5 = __ftol();
        local_c = (int)lVar5;
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_x__d_y__d_Platform__d_004261f4);
        }
        piVar3 = DAT_004686e4;
        local_8 = local_8 + -1;
        if (local_8 < 1) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)s_____spawnShip_Failed__0042620c);
          }
          local_8 = 0x96;
          goto LAB_004107f3;
        }
        local_4 = local_4 + -1;
        fVar4 = FUN_0040c4c0();
      } while (fVar4 < (float10)local_4);
    }
  }
  else {
    iVar2 = 0x96;
    do {
      local_10 = FUN_0040b580(DAT_0043b428 - 0x32);
      local_c = FUN_0040b580(DAT_0043b494 - 0x32);
      uVar1 = FUN_00410870(local_10,local_c);
      iVar2 = iVar2 + -1;
      if (iVar2 < 1) {
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_____spawnShip_Failed__0042620c);
        }
        local_10 = 0x96;
        local_c = 0x96;
        break;
      }
    } while ((char)uVar1 == '\0');
    local_10 = local_10 + 0x19;
    local_c = local_c + 0x19;
    piVar3 = DAT_004686e4;
  }
  goto LAB_00410786;
  while (piVar3 = DAT_004686e4, (char)uVar1 == '\0') {
LAB_004107f3:
    local_10 = FUN_0040b580(DAT_0043b428 - 0x32);
    local_c = FUN_0040b580(DAT_0043b494 - 0x32);
    uVar1 = FUN_00410870(local_10,local_c);
    local_8 = local_8 + -1;
    if (local_8 < 1) {
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_____spawnShip_Failed_Again__004261a0);
      }
      local_10 = 0x96;
      local_c = 0x96;
      piVar3 = DAT_004686e4;
      break;
    }
  }
LAB_00410786:
  (&DAT_0043be1c)[param_1 * 0x3c] = (float)local_10;
  (&DAT_0043be20)[param_1 * 0x3c] = (float)local_c;
  (&DAT_0043be08)[param_1 * 0x3c] = (float)local_10;
  (&DAT_0043be0c)[param_1 * 0x3c] = (float)local_c;
  if (piVar3 != (int *)0x0) {
    FUN_004142de(piVar3,(byte *)s_____spawnShip__d__levelPosN__d_P_004261c0);
  }
  return;
}



/* 00410870 FUN_00410870 uint __cdecl FUN_00410870(int param_1, int param_2) */

uint __cdecl FUN_00410870(int param_1,int param_2)

{
  uint uVar1;
  int iVar2;
  int iVar3;
  
  iVar3 = 0;
  uVar1 = DAT_0043b428 * param_2 + DAT_0043bddc + param_1;
  do {
    iVar2 = 0;
    do {
      if (*(char *)(uVar1 + iVar2) != '\0') {
        return uVar1 & 0xffffff00;
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 < 0x30);
    iVar3 = iVar3 + 1;
    uVar1 = uVar1 + DAT_0043b428;
  } while (iVar3 < 0x30);
  return CONCAT31((int3)(uVar1 >> 8),1);
}



/* 004108b0 FUN_004108b0 int __stdcall FUN_004108b0(void) */

int FUN_004108b0(void)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  undefined1 uVar5;
  undefined1 *puVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  int iVar10;
  undefined1 *puVar11;
  char *local_18;
  int local_14;
  int local_10;
  int local_c;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_makeminiLevel_0042623c);
  }
  iVar3 = DAT_0043b428;
  local_c = DAT_0043b494 / 0x18;
  local_14 = 0;
  if (0 < local_c) {
    iVar9 = DAT_0043b428 / 0x18;
    iVar1 = DAT_0043b428 * 0x18;
    iVar8 = DAT_0043bddc;
    do {
      if (0 < iVar9) {
        puVar6 = &DAT_0042a0c0 + local_14;
        iVar7 = iVar8;
        local_18 = (char *)iVar9;
        do {
          uVar5 = 0;
          iVar10 = 0x17;
          iVar4 = iVar7;
          do {
            iVar2 = 0;
            do {
              if (*(char *)(iVar4 + iVar2) != '\0') {
                uVar5 = 0xff;
              }
              iVar2 = iVar2 + 1;
            } while (iVar2 < 0x17);
            iVar4 = iVar4 + iVar3;
            iVar10 = iVar10 + -1;
          } while (iVar10 != 0);
          *puVar6 = uVar5;
          iVar7 = iVar7 + 0x18;
          puVar6 = puVar6 + 0x80;
          local_18 = (char *)((int)local_18 + -1);
        } while (local_18 != (char *)0x0);
      }
      local_14 = local_14 + 1;
      iVar8 = iVar8 + iVar1;
    } while (local_14 < local_c);
  }
  iVar9 = 0;
  iVar3 = iVar3 / 0x18;
  puVar11 = &DAT_0042a0c0;
  puVar6 = &DAT_0042a0c0 + local_c;
  do {
    (&DAT_0042a0c0)[iVar9] = 0xff;
    (&DAT_0042a0c0)[iVar9 + iVar3 * 0x80] = 0xff;
    *puVar11 = 0xff;
    *puVar6 = 0xff;
    puVar11 = puVar11 + 0x80;
    iVar9 = iVar9 + 1;
    puVar6 = puVar6 + 0x80;
  } while ((int)puVar11 < 0x42e0c0);
  iVar9 = 1;
  local_10 = 0;
  iVar8 = 1;
  if (1 < local_c + -1) {
    do {
      iVar1 = 1;
      if (1 < iVar3 + -1) {
        local_18 = &DAT_0042a140 + iVar8;
        do {
          if (*local_18 == '\0') {
            iVar3 = FUN_00410ab0(iVar1,iVar8);
            if (DAT_004686e4 != (int *)0x0) {
              FUN_004142de(DAT_004686e4,(byte *)s_floodmini_x_d_y_d_s__00426224);
            }
            if (local_10 < iVar3) {
              local_10 = iVar3;
              local_c = iVar9;
            }
            iVar9 = iVar9 + 1;
          }
          iVar3 = DAT_0043b428 / 0x18;
          local_18 = local_18 + 0x80;
          iVar1 = iVar1 + 1;
        } while (iVar1 < iVar3 + -1);
      }
      iVar8 = iVar8 + 1;
    } while (iVar8 < DAT_0043b494 / 0x18 + -1);
  }
  return local_c;
}



/* 00410ab0 FUN_00410ab0 int __cdecl FUN_00410ab0(undefined4 param_1, undefined4 param_2) */

int __cdecl FUN_00410ab0(int param_1,undefined4 param_2)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  char *pcVar5;
  int iVar6;
  char *pcVar7;
  int iVar8;
  undefined1 in_stack_00020014;
  
  FUN_00415f90();
  iVar8 = 0;
  iVar6 = 1;
  do {
    iVar6 = iVar6 + -1;
    if (iVar6 < 0) {
      return iVar8;
    }
    iVar1 = (&param_2)[iVar6];
    iVar2 = *(int *)(&stack0x00010008 + iVar6 * 4);
    param_1 = 3;
    iVar4 = iVar2 + -1;
    (&DAT_0042a0c0)[iVar2 + iVar1 * 0x80] = in_stack_00020014;
    pcVar5 = &DAT_0042a0c0 + iVar2 + iVar1 * 0x80 + -0x81;
    do {
      iVar3 = -1;
      iVar2 = iVar1 + -1;
      pcVar7 = pcVar5;
      do {
        if ((iVar2 < 1) || (iVar4 < 1)) break;
        if (*pcVar7 == '\0') {
          (&param_2)[iVar6] = iVar2;
          *(int *)(&stack0x00010008 + iVar6 * 4) = iVar4;
          iVar6 = iVar6 + 1;
        }
        iVar3 = iVar3 + 1;
        pcVar7 = pcVar7 + 0x80;
        iVar2 = iVar2 + 1;
      } while (iVar3 < 2);
      pcVar5 = pcVar5 + 1;
      iVar4 = iVar4 + 1;
      param_1 = param_1 + -1;
    } while (param_1 != 0);
    iVar8 = iVar8 + 1;
    if (iVar6 < 1) {
      return iVar8;
    }
  } while( true );
}



/* 00410b80 FUN_00410b80 undefined __cdecl FUN_00410b80(int param_1, undefined4 param_2, undefined4 param_3, int param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_00410b80(int param_1,undefined4 param_2,undefined4 param_3,int param_4)

{
  undefined4 uVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  uint uVar5;
  int iVar6;
  int extraout_EDX;
  float10 fVar7;
  float10 fVar8;
  
  iVar6 = DAT_004686f8;
  if (0 < param_1) {
    do {
      (&DAT_00430518)[iVar6 * 7] = 0xff;
      iVar3 = FUN_0040b580(0x1a);
      fVar7 = (float10)fsin((float10)(float)(&DAT_0043be2c)[param_4 * 0x3c] * (float10)_DAT_004205d0
                           );
      iVar4 = FUN_0040b580(0x1a);
      iVar6 = DAT_004686f8;
      uVar1 = (&DAT_0043be24)[param_4 * 0x3c];
      fVar8 = (float10)fcos((float10)(float)(&DAT_0043be2c)[param_4 * 0x3c] * (float10)_DAT_004205d0
                           );
      uVar2 = (&DAT_0043be28)[param_4 * 0x3c];
      (&DAT_00430508)[DAT_004686f8 * 7] =
           (float)(fVar7 * (float10)(-6 - iVar3)) + (float)(&DAT_0043be1c)[param_4 * 0x3c];
      (&DAT_0043050c)[iVar6 * 7] =
           (float)(fVar8 * (float10)(-6 - iVar4) + (float10)(float)(&DAT_0043be20)[param_4 * 0x3c]);
      (&DAT_00430510)[iVar6 * 7] = uVar1;
      (&DAT_00430514)[iVar6 * 7] = uVar2;
      FUN_004086f0(0xff);
      uVar5 = FUN_004086f0(0xff);
      iVar6 = DAT_004686f8;
      fVar7 = ((float10)(int)(extraout_EDX - uVar5) * (float10)_DAT_00420774 +
               (float10)(float)(&DAT_0043be2c)[param_4 * 0x3c] + (float10)_DAT_00420604) *
              (float10)_DAT_004205b0;
      fVar8 = (float10)fsin(fVar7);
      (&DAT_00430510)[DAT_004686f8 * 7] =
           (float)(fVar8 * (float10)_DAT_00420770 +
                  (float10)(float)(&DAT_00430510)[DAT_004686f8 * 7]);
      fVar7 = (float10)fcos(fVar7);
      (&DAT_00430514)[iVar6 * 7] =
           (float)(fVar7 * (float10)_DAT_00420770 + (float10)(float)(&DAT_00430514)[iVar6 * 7]);
      (&DAT_00430520)[iVar6 * 7] = 0;
      (&DAT_0043051c)[iVar6 * 7] = 0;
      if (iVar6 < 0x5dc) {
        iVar6 = iVar6 + 1;
        DAT_004686f8 = iVar6;
      }
      param_1 = param_1 + -1;
    } while (param_1 != 0);
  }
  return;
}



/* 00410cf0 FUN_00410cf0 undefined __stdcall FUN_00410cf0(void) */

void FUN_00410cf0(void)

{
  int *piVar1;
  undefined4 *puVar2;
  int iVar3;
  undefined4 uVar4;
  uint uVar5;
  int iVar6;
  int *piVar7;
  undefined4 *puVar8;
  uint uVar9;
  int iVar10;
  int extraout_EDX;
  int iVar11;
  int *piVar12;
  undefined4 *local_1c;
  int local_18;
  int local_14;
  int local_8;
  int local_4;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____growLevel_____00426294);
  }
  iVar11 = 0;
  piVar1 = _malloc(0x100000);
  puVar2 = _malloc(0x100000);
  if ((piVar1 != (int *)0x0) && (puVar2 != (undefined4 *)0x0)) {
    iVar10 = 0;
    uVar5 = DAT_0043b428;
    if (0 < (int)DAT_0043b494) {
      do {
        iVar3 = 0;
        if (0 < (int)uVar5) {
          do {
            *(undefined1 *)(uVar5 * iVar10 + DAT_0043bddc + iVar3) = 0;
            iVar3 = iVar3 + 1;
            *(undefined1 *)(DAT_0043b428 * iVar10 + DAT_0043bdd4 + -1 + iVar3) = 0xc0;
            uVar5 = DAT_0043b428;
          } while (iVar3 < (int)DAT_0043b428);
        }
        iVar10 = iVar10 + 1;
      } while (iVar10 < (int)DAT_0043b494);
    }
    iVar10 = 0;
    do {
      iVar3 = 0;
      if (0 < (int)uVar5) {
        do {
          piVar1[iVar11] = iVar3;
          puVar2[iVar11] = iVar10;
          piVar1[iVar11 + 1] = iVar3;
          puVar2[iVar11 + 1] = (DAT_0043b494 - iVar10) + -1;
          iVar11 = iVar11 + 2;
          iVar3 = iVar3 + 1;
          uVar5 = DAT_0043b428;
        } while (iVar3 < (int)DAT_0043b428);
      }
      iVar10 = iVar10 + 1;
    } while (iVar10 < 10);
    iVar10 = 0;
    uVar5 = DAT_0043b494;
    do {
      iVar3 = 0;
      if (0 < (int)uVar5) {
        do {
          piVar1[iVar11] = iVar10;
          puVar2[iVar11] = iVar3;
          piVar1[iVar11 + 1] = (DAT_0043b428 - iVar10) + -1;
          puVar2[iVar11 + 1] = iVar3;
          iVar11 = iVar11 + 2;
          iVar3 = iVar3 + 1;
          uVar5 = DAT_0043b494;
        } while (iVar3 < (int)DAT_0043b494);
      }
      iVar10 = iVar10 + 1;
    } while (iVar10 < 10);
    uVar5 = (DAT_004220ac * DAT_004220a8) / 0x3c00;
    local_14 = FUN_0040b580(uVar5);
    local_14 = local_14 + uVar5;
    if (0 < local_14) {
      local_1c = puVar2 + iVar11;
      iVar11 = iVar11 + local_14;
      do {
        uVar4 = FUN_0040b580(DAT_0043b428);
        *(undefined4 *)(((int)piVar1 - (int)puVar2) + (int)local_1c) = uVar4;
        uVar4 = FUN_0040b580(DAT_0043b494);
        *local_1c = uVar4;
        local_1c = local_1c + 1;
        local_14 = local_14 + -1;
      } while (local_14 != 0);
    }
    if (DAT_004686e4 != (int *)0x0) {
      __ftol();
      FUN_004142de(DAT_004686e4,(byte *)s_terraForming__d_Iterations__d_Se_0042626c);
    }
    local_4 = 0x91;
    iVar10 = (int)puVar2 - (int)piVar1;
    do {
      piVar7 = piVar1;
      local_8 = iVar11;
      if (0 < iVar11) {
        do {
          iVar3 = *piVar7;
          iVar6 = *(int *)(iVar10 + (int)piVar7);
          if ((((-1 < iVar3) && (-1 < iVar6)) && (iVar3 < (int)DAT_0043b428)) &&
             (iVar6 < (int)DAT_0043b494)) {
            *(undefined1 *)(DAT_0043b428 * iVar6 + DAT_0043bddc + iVar3) = 1;
          }
          local_18 = -1;
          do {
            local_1c = (undefined4 *)0xffffffff;
            piVar12 = puVar2 + iVar11;
            do {
              iVar3 = *(int *)(iVar10 + (int)piVar7) + local_18;
              uVar5 = FUN_004086f0(0xff);
              if ((((0xbe < (int)uVar5) && (-1 < extraout_EDX)) &&
                  ((-1 < iVar3 &&
                   ((extraout_EDX < (int)DAT_0043b428 && (iVar3 < (int)DAT_0043b494)))))) &&
                 (iVar6 = DAT_0043b428 * iVar3 + DAT_0043bddc,
                 *(char *)(iVar6 + extraout_EDX) != '\x01')) {
                *(undefined1 *)(iVar6 + extraout_EDX) = 1;
                iVar11 = iVar11 + 1;
                *(int *)((int)piVar12 + ((int)piVar1 - (int)puVar2)) = extraout_EDX;
                *piVar12 = iVar3;
                piVar12 = piVar12 + 1;
              }
              local_1c = (undefined4 *)((int)local_1c + 1);
            } while ((int)local_1c < 2);
            local_18 = local_18 + 1;
          } while (local_18 < 2);
          *piVar7 = -1;
          local_8 = local_8 + -1;
          piVar7 = piVar7 + 1;
        } while (local_8 != 0);
      }
      if (200000 < iVar11) {
        if (DAT_004686e4 != (int *)0x0) {
          FUN_004142de(DAT_004686e4,(byte *)s_manySeeds__d_0042625c);
        }
        iVar11 = 200000;
      }
      iVar3 = 0;
      iVar6 = 0;
      piVar7 = piVar1;
      puVar8 = puVar2;
      do {
        *piVar7 = *(int *)((int)puVar8 + ((int)piVar1 - (int)puVar2));
        *(undefined4 *)((int)piVar7 + iVar10) = *puVar8;
        if (-1 < *piVar7) {
          iVar6 = iVar6 + 1;
          piVar7 = piVar7 + 1;
        }
        iVar3 = iVar3 + 1;
        puVar8 = puVar8 + 1;
      } while (iVar3 < iVar11);
      iVar11 = iVar6 + -1;
      local_4 = local_4 + -1;
    } while (local_4 != 0);
    iVar11 = 0;
    uVar5 = DAT_0043b494;
    uVar9 = DAT_0043b428;
    if (0 < (int)DAT_0043b494) {
      do {
        iVar10 = 0;
        if (0 < (int)uVar9) {
          do {
            if ((*(char *)(uVar9 * iVar11 + DAT_0043bddc + iVar10) == '\x01') &&
               (iVar3 = FUN_004117a0(iVar10,iVar11,0x80), uVar9 = DAT_0043b428, iVar3 < 0x5dc)) {
              FUN_004117a0(iVar10,iVar11,0);
              uVar9 = DAT_0043b428;
            }
            iVar10 = iVar10 + 1;
            uVar5 = DAT_0043b494;
          } while (iVar10 < (int)uVar9);
        }
        iVar11 = iVar11 + 1;
      } while (iVar11 < (int)uVar5);
    }
    iVar11 = 0;
    if (0 < (int)uVar5) {
      do {
        iVar10 = 0;
        if (0 < (int)uVar9) {
          do {
            *(byte *)(uVar9 * iVar11 + DAT_0043bdd4 + iVar10) =
                 ((*(char *)(DAT_0043bddc + uVar9 * iVar11 + iVar10) != -0x80) - 1U & 0x2c) - 0x33;
            iVar10 = iVar10 + 1;
            uVar9 = DAT_0043b428;
          } while (iVar10 < (int)DAT_0043b428);
        }
        iVar11 = iVar11 + 1;
      } while (iVar11 < (int)DAT_0043b494);
    }
    FUN_0041445b((undefined *)piVar1);
    FUN_0041445b((undefined *)puVar2);
    return;
  }
  FUN_00411b80(0,s_Out_Of_Memory_0042624c);
  return;
}



/* 00411110 FUN_00411110 undefined __cdecl FUN_00411110(int param_1) */

void __cdecl FUN_00411110(int param_1)

{
  bool bVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  char *pcVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  char *pcVar9;
  char cVar10;
  int iVar11;
  int iVar12;
  int iVar13;
  int iVar14;
  int iVar15;
  longlong lVar16;
  int local_b0;
  int local_ac;
  int local_a8;
  int local_98;
  int local_94;
  int local_90;
  int aiStack_80 [16];
  int aiStack_40 [16];
  
  local_94 = 0;
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_placePlatforms__d__004262e0);
  }
  iVar2 = FUN_004108b0();
  iVar12 = 0;
  local_90 = 0;
  if (param_1 < 1) {
    return;
  }
  local_98 = 0;
  local_ac = 0;
LAB_00411177:
  do {
    bVar1 = false;
    do {
      iVar3 = FUN_0040b580(DAT_0043b428 - 0x72);
      iVar14 = iVar3 + 0x32;
      iVar4 = FUN_0040b580(DAT_0043b494 - 0x72);
      iVar15 = iVar4 + 0x32;
      iVar12 = iVar12 + 1;
      if (1000 < iVar12) break;
    } while ((&DAT_0042a0c0)[(iVar4 + 0x12) / 0x18 + ((iVar3 + 0x52) / 0x18) * 0x80] != (char)iVar2)
    ;
    iVar4 = 0;
    pcVar5 = (char *)(DAT_0043b428 * iVar15 + DAT_0043bddc + iVar14);
    do {
      iVar13 = 0x40;
      pcVar9 = pcVar5;
      do {
        if (*pcVar9 != '\0') {
          bVar1 = true;
        }
        pcVar9 = pcVar9 + 1;
        iVar13 = iVar13 + -1;
      } while (iVar13 != 0);
      if (bVar1) break;
      iVar4 = iVar4 + 1;
      pcVar5 = pcVar5 + DAT_0043b428;
    } while (iVar4 < 0x40);
    local_ac = local_ac + 1;
    if (3000 < local_ac) {
      if (DAT_004686e4 == (int *)0x0) {
        return;
      }
      FUN_004142de(DAT_004686e4,(byte *)s_No_room_for_platform__004262c8);
      return;
    }
  } while (bVar1);
  bVar1 = true;
  pcVar5 = (char *)(DAT_0043b428 * iVar15 + DAT_0043bddc + iVar14);
  do {
    iVar4 = 0x40;
    pcVar9 = pcVar5;
    do {
      if (*pcVar9 == -0x80) {
        bVar1 = false;
      }
      pcVar9 = pcVar9 + 1;
      iVar4 = iVar4 + -1;
    } while (iVar4 != 0);
    if (bVar1) {
      iVar15 = iVar15 + 1;
      pcVar5 = pcVar5 + DAT_0043b428;
    }
    local_ac = local_ac + 1;
    if ((3000 < local_ac) || (DAT_0043b494 + -0xc < iVar15)) {
      if (DAT_004686e4 == (int *)0x0) {
        return;
      }
      FUN_004142de(DAT_004686e4,(byte *)s_No_ground_to_put_platform_on__004262a8);
      return;
    }
  } while (bVar1);
  iVar4 = 0;
  if (0 < local_98) goto LAB_004112d2;
  goto LAB_00411331;
LAB_004112d2:
  do {
    FUN_0040c4c0();
    lVar16 = __ftol();
    iVar4 = iVar4 + 1;
  } while (iVar4 < local_94);
  if ((int)lVar16 < 0x96) goto LAB_00411177;
LAB_00411331:
  iVar13 = 0;
  local_b0 = 0;
  cVar10 = -0x1d;
  iVar4 = iVar15;
  while( true ) {
    do {
      *(undefined1 *)(iVar14 + iVar4 * DAT_0043b428 + DAT_0043bddc + iVar13) = 0x81;
      iVar11 = iVar4 * DAT_0043b428 + DAT_0043bdd4 + iVar13;
      iVar13 = iVar13 + 1;
      *(char *)(iVar11 + iVar14) = cVar10;
    } while (iVar13 < 0x40);
    local_b0 = local_b0 + 1;
    if (4 < local_b0) break;
    iVar13 = 0;
    cVar10 = (char)local_b0 + -0x1d;
    iVar4 = local_b0 + iVar15;
  }
  iVar4 = iVar15 + 5;
  local_a8 = 0;
  local_ac = 0;
  local_b0 = 0;
  pcVar5 = (char *)(iVar4 * DAT_0043b428 + DAT_0043bddc + 0x15 + iVar14);
  iVar13 = 0x15;
  do {
    if (pcVar5[-0x15] != '\0') {
      local_ac = local_ac + 1;
    }
    if (*pcVar5 != '\0') {
      local_b0 = local_b0 + 1;
    }
    if (pcVar5[0x15] != '\0') {
      local_a8 = local_a8 + 1;
    }
    pcVar5 = pcVar5 + 1;
    iVar13 = iVar13 + -1;
  } while (iVar13 != 0);
  iVar11 = FUN_00411560(iVar3 + 0x3e,iVar4,0,'\0');
  iVar6 = FUN_00411560(iVar3 + 0x66,iVar4,0,'\0');
  iVar13 = iVar3 + 0x52;
  iVar7 = FUN_00411560(iVar13,iVar4,0xffffffff,'\0');
  iVar8 = FUN_00411560(iVar13,iVar4,1,'\0');
  if (iVar11 < 0x20) {
    local_ac = FUN_00411560(iVar3 + 0x3e,iVar4,0,'\x01');
  }
  if (iVar6 < 0x20) {
    local_a8 = FUN_00411560(iVar3 + 0x66,iVar4,0,'\x01');
  }
  if ((local_ac == 0) && (local_b0 == 0)) {
    if (local_a8 == 0) goto LAB_004114bf;
    if (iVar8 < 0x40) {
      FUN_00411560(iVar13,iVar4,1,'\x01');
    }
  }
  if ((((local_a8 == 0) && (local_b0 == 0)) && (local_ac != 0)) && (iVar7 < 0x40)) {
    FUN_00411560(iVar13,iVar4,0xffffffff,'\x01');
  }
LAB_004114bf:
  *(int *)((int)aiStack_80 + local_98) = iVar14;
  *(int *)((int)aiStack_40 + local_98) = iVar15;
  local_98 = local_98 + 4;
  local_94 = local_94 + 1;
  local_90 = local_90 + 1;
  if (param_1 <= local_90) {
    return;
  }
  local_ac = 0;
  goto LAB_00411177;
}



/* 00411560 FUN_00411560 int __cdecl FUN_00411560(int param_1, int param_2, uint param_3, char param_4) */

int __cdecl FUN_00411560(int param_1,int param_2,uint param_3,char param_4)

{
  bool bVar1;
  int iVar2;
  char cVar3;
  char cVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  char local_9;
  int local_8;
  
  cVar4 = '\x04';
  iVar6 = (param_3 ^ (int)param_3 >> 0x1f) - ((int)param_3 >> 0x1f);
  local_8 = 0;
  local_9 = '\x04';
  iVar5 = param_1;
  do {
    cVar3 = cVar4 + -0x16;
    bVar1 = false;
    param_1 = 0xfe;
    for (iVar2 = (iVar5 - iVar6) + -2; iVar2 < iVar6 + 3 + iVar5; iVar2 = iVar2 + 1) {
      iVar7 = param_2 * DAT_0043b428 + DAT_0043bddc;
      if ((*(char *)(iVar7 + iVar2) == '\0') && (bVar1 = true, param_4 != '\0')) {
        *(undefined1 *)(iVar7 + iVar2) = 0x80;
        *(char *)(param_2 * DAT_0043b428 + DAT_0043bdd4 + iVar2) = cVar3;
      }
      if (iVar5 <= iVar2) {
        param_1 = 2;
      }
      cVar3 = cVar3 + (char)param_1;
      cVar4 = local_9;
    }
    if ('\0' < cVar4) {
      cVar4 = cVar4 + -1;
      local_9 = cVar4;
    }
    iVar5 = iVar5 + param_3;
    local_8 = local_8 + 1;
    param_2 = param_2 + 1;
  } while (bVar1);
  return local_8;
}



/* 00411640 FUN_00411640 undefined __stdcall FUN_00411640(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00411640(void)

{
  int *piVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  bool bVar6;
  float10 fVar7;
  int local_14;
  
  iVar5 = 0;
  DAT_0046098c = 0;
  local_14 = 0;
  if (0 < DAT_0043b494) {
    do {
      iVar2 = 0;
      iVar3 = 0;
      iVar4 = DAT_0043b428;
      if (0 < DAT_0043b428) {
        do {
          if (*(char *)(iVar4 * local_14 + DAT_0043bddc + iVar3) == -0x7f) {
            if (iVar2 == 0) {
              iVar2 = iVar3;
            }
          }
          else if (0 < iVar2) {
            iVar4 = 0;
            if (0 < iVar5) {
              do {
                fVar7 = FUN_0040c4c0();
                if (fVar7 < (float10)_DAT_004205c4) goto LAB_00411765;
                iVar4 = iVar4 + 1;
              } while (iVar4 < iVar5);
            }
            piVar1 = DAT_004686e4;
            bVar6 = DAT_004686e4 != (int *)0x0;
            (&DAT_0043cee0)[iVar5 * 2] = (float)(iVar2 + iVar3) * _DAT_004205f0;
            (&DAT_0043cee4)[iVar5 * 2] = (float)local_14 - _DAT_00420780;
            if (bVar6) {
              FUN_004142de(piVar1,(byte *)s_foundPlatform__f___f_004262f4);
              iVar5 = DAT_0046098c;
            }
            if (iVar5 < 7) {
              iVar5 = iVar5 + 1;
              DAT_0046098c = iVar5;
            }
LAB_00411765:
            iVar2 = 0;
            iVar4 = DAT_0043b428;
          }
          iVar3 = iVar3 + 1;
        } while (iVar3 < iVar4);
      }
      local_14 = local_14 + 1;
    } while (local_14 < DAT_0043b494);
  }
  return;
}



/* 004117a0 FUN_004117a0 int __cdecl FUN_004117a0(int param_1, int param_2, undefined1 param_3) */

int __cdecl FUN_004117a0(int param_1,int param_2,undefined1 param_3)

{
  char cVar1;
  undefined1 uVar2;
  int *piVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  
  uVar2 = param_3;
  iVar9 = 0;
  piVar3 = _malloc(0x400000);
  if (piVar3 == (int *)0x0) {
    FUN_00411b80(0,s_Out_Of_Memory_0042624c);
    return 0;
  }
  iVar5 = DAT_0043b428 * param_2 + param_1;
  cVar1 = *(char *)(DAT_0043bddc + iVar5);
  *piVar3 = iVar5;
  iVar4 = DAT_0043b494 * DAT_0043b428;
  iVar8 = 1;
  iVar5 = DAT_0043bddc;
  while( true ) {
    iVar6 = iVar8 + -1;
    iVar8 = iVar8 + -1;
    iVar6 = (piVar3[iVar6] - DAT_0043b428) + -1;
    param_1 = 3;
    do {
      _param_3 = 3;
      do {
        iVar7 = iVar6;
        if (((0 < iVar7) && (iVar7 < iVar4)) && (*(char *)(iVar5 + iVar7) == cVar1)) {
          *(undefined1 *)(iVar5 + iVar7) = uVar2;
          piVar3[iVar8] = iVar7;
          iVar8 = iVar8 + 1;
          iVar9 = iVar9 + 1;
          iVar5 = DAT_0043bddc;
        }
        _param_3 = _param_3 + -1;
        iVar6 = iVar7 + 1;
      } while (_param_3 != 0);
      iVar6 = iVar7 + -2 + DAT_0043b428;
      param_1 = param_1 + -1;
    } while (param_1 != 0);
    if (1000000 < iVar8) break;
    if (iVar8 < 1) {
      FUN_0041445b((undefined *)piVar3);
      return iVar9;
    }
  }
  return -1;
}



/* 004118a0 FUN_004118a0 undefined __stdcall FUN_004118a0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004118a0(void)

{
  float fVar1;
  float fVar2;
  float fVar3;
  float fVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  longlong lVar9;
  double dVar10;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_14;
  
  iVar5 = FUN_0040b580(200000);
  iVar6 = FUN_0040b580(200000);
  iVar7 = FUN_0040b580(200000);
  iVar8 = FUN_0040b580(200000);
  local_20 = (float)iVar5 * _DAT_00420658;
  local_1c = (float)iVar6 * _DAT_00420658;
  fVar2 = (float)iVar7 * _DAT_00420658;
  fVar3 = (float)iVar8 * _DAT_00420658;
  iVar5 = FUN_0040b580(200000);
  local_14 = 250000;
  fVar4 = (float)iVar5 * _DAT_00420658;
  do {
    dVar10 = __copysign((double)SQRT(ABS(fVar3 * local_20 - fVar4)),(double)local_20);
    iVar5 = DAT_0043b428;
    fVar1 = local_1c - (float)dVar10;
    local_1c = fVar2 - local_20;
    iVar7 = DAT_0043b428 / 2;
    lVar9 = __ftol();
    iVar6 = DAT_0043b494;
    iVar7 = iVar7 + (int)lVar9;
    iVar8 = DAT_0043b494 / 2;
    lVar9 = __ftol();
    iVar8 = iVar8 + (int)lVar9;
    if ((((0 < iVar7) && (0 < iVar8)) && (iVar7 < iVar5)) &&
       ((iVar8 < iVar6 && (iVar5 = iVar5 * iVar8, *(char *)(iVar5 + DAT_0043bddc + iVar7) == '\0')))
       ) {
      *(undefined1 *)(iVar5 + DAT_0043bdd4 + iVar7) = 0xdf;
    }
    local_14 = local_14 + -1;
    local_20 = fVar1;
  } while (local_14 != 0);
  return;
}



/* 00411a10 FUN_00411a10 undefined4 __stdcall FUN_00411a10(void) */

undefined4 FUN_00411a10(void)

{
  _OSVERSIONINFOA *p_Var1;
  int *piVar2;
  int iVar3;
  _OSVERSIONINFOA local_94;
  
  p_Var1 = &local_94;
  for (iVar3 = 0x25; iVar3 != 0; iVar3 = iVar3 + -1) {
    p_Var1->dwOSVersionInfoSize = 0;
    p_Var1 = (_OSVERSIONINFOA *)((int)p_Var1 + 4);
  }
  local_94.dwOSVersionInfoSize = 0x94;
  GetVersionExA(&local_94);
  piVar2 = DAT_004686e4;
  if (local_94.dwPlatformId == 0) {
    if (DAT_004686e4 != (int *)0x0) {
      piVar2 = (int *)FUN_004142de(DAT_004686e4,(byte *)s_Microsoft_Win32s__d__d__Build__d_0042630c)
      ;
    }
  }
  else if (local_94.dwPlatformId == 1) {
    if (local_94.dwMinorVersion == 0) {
      if (DAT_004686e4 != (int *)0x0) {
        iVar3 = FUN_004142de(DAT_004686e4,(byte *)s_Microsoft_Windows_95__d__d__Buil_00426360);
        return CONCAT31((int3)((uint)iVar3 >> 8),1);
      }
    }
    else if (DAT_004686e4 != (int *)0x0) {
      iVar3 = FUN_004142de(DAT_004686e4,(byte *)s_Microsoft_Windows_98__d__d__Buil_00426334);
      return CONCAT31((int3)((uint)iVar3 >> 8),1);
    }
  }
  else if (local_94.dwPlatformId == 2) {
    if (DAT_004686e4 != (int *)0x0) {
      iVar3 = FUN_004142de(DAT_004686e4,(byte *)s_Microsoft_Windows_NT__d__d__Buil_0042638c);
      return CONCAT31((int3)((uint)iVar3 >> 8),1);
    }
  }
  else if (DAT_004686e4 != (int *)0x0) {
    iVar3 = FUN_004142de(DAT_004686e4,(byte *)s_Unknown_Windows_Version___d__d___004263b8);
    return CONCAT31((int3)((uint)iVar3 >> 8),1);
  }
  return CONCAT31((int3)((uint)piVar2 >> 8),1);
}



/* 00411b70 FUN_00411b70 undefined __stdcall FUN_00411b70(void) */

void FUN_00411b70(void)

{
  return;
}



/* 00411b80 FUN_00411b80 undefined __cdecl FUN_00411b80(int param_1, char * param_2) */

void __cdecl FUN_00411b80(int param_1,char *param_2)

{
  char cVar1;
  int iVar2;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_0040abc0(param_1);
    FUN_004142de(DAT_004686e4,(byte *)s_____FATAL_ERROR____s____s______004263e8);
  }
  if (DAT_004688c4 == '\0') {
    PostMessageA(DAT_0043bcc4,0x10,0,0);
  }
  iVar2 = (int)&DAT_00429fb8 - (int)param_2;
  do {
    cVar1 = *param_2;
    param_2[iVar2] = cVar1;
    param_2 = param_2 + 1;
  } while (cVar1 != '\0');
  DAT_004688c4 = 1;
  return;
}



/* 00411bf0 FUN_00411bf0 undefined4 * __cdecl FUN_00411bf0(int * param_1) */

undefined4 * __cdecl FUN_00411bf0(int *param_1)

{
  int iVar1;
  int *piVar2;
  undefined4 *puVar3;
  uint uVar4;
  int iVar5;
  int *unaff_EDI;
  int iVar6;
  undefined4 *puVar7;
  undefined1 *puVar8;
  undefined4 local_10;
  undefined4 local_c;
  undefined1 local_8 [4];
  undefined1 local_4 [4];
  
  piVar2 = param_1;
  iVar5 = 0;
  local_10 = 0;
  local_c = 0;
  if (DAT_0046096c == '\0') {
    return (undefined4 *)0x0;
  }
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_LoadSoundBear___s__00426438);
  }
  puVar3 = (undefined4 *)FUN_004143d1((LPCSTR)piVar2,&DAT_00422514);
  if (puVar3 == (undefined4 *)0x0) {
    DAT_0046096c = '\0';
    wsprintfA(&DAT_0043ba98,s_Missing_file____s__00426424,piVar2);
    FUN_00411b80(0,&DAT_0043ba98);
    return (undefined4 *)0x0;
  }
  iVar6 = 0;
  while( true ) {
    iVar1 = puVar3[1];
    puVar3[1] = iVar1 + -1;
    if (iVar1 + -1 < 0) {
      uVar4 = FUN_00414a2c(puVar3);
    }
    else {
      uVar4 = (uint)*(byte *)*puVar3;
      *puVar3 = (byte *)*puVar3 + 1;
    }
    if ((*(byte *)(puVar3 + 3) & 0x10) != 0) break;
    if ((uVar4 & 0x80) == 0) {
      iVar5 = iVar5 + (uVar4 & 0x7f);
      *(byte *)(DAT_0043bddc + iVar6) = (byte)iVar5 ^ 0x80;
      iVar6 = iVar6 + 1;
    }
    else {
      iVar5 = iVar5 - (uVar4 & 0x7f);
      *(byte *)(DAT_0043bddc + iVar6) = (byte)iVar5 ^ 0x80;
      iVar6 = iVar6 + 1;
    }
  }
  FUN_00408c10(DAT_004687b8,&param_1,iVar6 * 2);
  puVar8 = local_8;
  puVar3 = &local_c;
  puVar7 = &local_10;
  DAT_0043bdd0 = (**(code **)(*param_1 + 0x2c))(param_1,0,0,puVar7,local_4,puVar3,puVar8,2);
  if (DAT_0043bdd0 < 0) {
    DAT_0046096c = '\0';
    FUN_00411b80(DAT_0043bdd0,s_Failed_to_upload_sound__0042640c);
    return (undefined4 *)0x0;
  }
  iVar5 = 0;
  if (0 < iVar6) {
    do {
      *(ushort *)((int)puVar7 + iVar5 * 2) = (ushort)*(byte *)(DAT_0043bddc + iVar5) << 8;
      iVar5 = iVar5 + 1;
    } while (iVar5 < iVar6);
  }
  DAT_0043bdd0 = (**(code **)(*unaff_EDI + 0x4c))(unaff_EDI,0,puVar8,0,puVar3);
  return puVar7;
}



/* 00411d80 FUN_00411d80 undefined __cdecl FUN_00411d80(int * param_1) */

void __cdecl FUN_00411d80(int *param_1)

{
  if (DAT_0046096c != '\0') {
    (**(code **)(*param_1 + 0x48))(param_1);
    (**(code **)(*param_1 + 0x3c))(param_1,((int)param_1 * 5 + -500) * 0x14);
    (**(code **)(*param_1 + 0x34))(param_1,0);
    (**(code **)(*param_1 + 0x30))(param_1,0,0,0);
  }
  return;
}



/* 00411dd0 FUN_00411dd0 undefined __cdecl FUN_00411dd0(int * param_1) */

void __cdecl FUN_00411dd0(int *param_1)

{
  if (DAT_0046096c != '\0') {
    (**(code **)(*param_1 + 0x48))(param_1);
    (**(code **)(*param_1 + 0x3c))(param_1,((int)param_1 * 5 + -500) * 0x14);
    (**(code **)(*param_1 + 0x34))(param_1,0);
    (**(code **)(*param_1 + 0x30))(param_1,0,0,1);
  }
  return;
}



/* 00411e20 FUN_00411e20 undefined __cdecl FUN_00411e20(int * param_1) */

void __cdecl FUN_00411e20(int *param_1)

{
  if (DAT_0046096c != '\0') {
    (**(code **)(*param_1 + 0x48))(param_1);
  }
  return;
}



/* 00411e40 FUN_00411e40 undefined __cdecl FUN_00411e40(int * param_1) */

void __cdecl FUN_00411e40(int *param_1)

{
  if (((DAT_0046096c != '\0') && (DAT_00430504 != '\0')) && (DAT_004220a5 != '\0')) {
    DAT_0043bdd0 = (**(code **)(*param_1 + 0x18))(param_1,9999);
    DAT_0043bdd0 = (**(code **)(*param_1 + 0x5c))(param_1,0,0x12000);
    DAT_0043bdd0 = (**(code **)(*DAT_00468830 + 0x10))(DAT_00468830,param_1,0x1000,0,0,0);
    if (DAT_0043bdd0 < 0) {
      FUN_00411b80(DAT_0043bdd0,s_Could_not_play_segment__0042644c);
    }
  }
  return;
}



/* 00411ec0 FUN_00411ec0 undefined __cdecl FUN_00411ec0(undefined4 param_1) */

void __cdecl FUN_00411ec0(undefined4 param_1)

{
  if ((DAT_0046096c != '\0') && (DAT_00430504 != '\0')) {
    DAT_0043bdd0 = (**(code **)(*DAT_00468830 + 0x14))(DAT_00468830,param_1,0,0,0x4000);
  }
  return;
}



/* 00411f00 FUN_00411f00 undefined __stdcall FUN_00411f00(void) */

void FUN_00411f00(void)

{
  int iVar1;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____updateClut_____00426464);
  }
  iVar1 = 100;
  DAT_0043bdd0 = (**(code **)(*DAT_00468750 + 0x58))(DAT_00468750,1,0);
  do {
    DAT_0043bdd0 = (**(code **)(*DAT_00468758 + 0x18))(DAT_00468758,0,0,0x100,&DAT_00460378);
    iVar1 = iVar1 + -1;
    if (DAT_0043bdd0 < 0) {
      Sleep(10);
    }
    if (DAT_004686e4 != (int *)0x0) {
      FUN_0040abc0(DAT_0043bdd0);
      FUN_004142de(DAT_004686e4,(byte *)s_SetEntries____s_00425bd8);
    }
  } while ((DAT_0043bdd0 < 0) && (iVar1 != 0));
  return;
}



/* 00411fa0 FUN_00411fa0 undefined __stdcall FUN_00411fa0(void) */

void FUN_00411fa0(void)

{
  HMODULE hModule;
  FARPROC pFVar1;
  
  hModule = LoadLibraryA(s_ddraw_dll_004264d8);
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_enumMultipleMonitors_____d__004264b8);
  }
  if (hModule != (HMODULE)0x0) {
    pFVar1 = GetProcAddress(hModule,s_DirectDrawEnumerateExA_004264a0);
    if (pFVar1 != (FARPROC)0x0) {
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_enumMultipleMonitors___Start_Cal_00426478);
      }
      (*pFVar1)(&LAB_00412010,0,3);
    }
    FreeLibrary(hModule);
  }
  return;
}



/* 00412080 FUN_00412080 undefined __stdcall FUN_00412080(void) */

void FUN_00412080(void)

{
  HRESULT HVar1;
  int iVar2;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____setupDMusic_____004265e8);
  }
  if (DAT_0046096c != '\0') {
    CoInitialize((LPVOID)0x0);
    HVar1 = CoCreateInstance((IID *)&DAT_00420810,(LPUNKNOWN)0x0,3,(IID *)&DAT_00420790,
                             (LPVOID *)&DAT_0046882c);
    if (HVar1 < 0) {
      if (DAT_004686e4 != (int *)0x0) {
        FUN_004142de(DAT_004686e4,(byte *)s_setupDMusic___Couldn_t_create_a_c_00426590);
        return;
      }
    }
    else {
      HVar1 = CoCreateInstance((IID *)&DAT_00420830,(LPUNKNOWN)0x0,3,(IID *)&DAT_004207a0,
                               &DAT_00468830);
      if (HVar1 < 0) {
        FUN_00411b80(0,s_Couldn_t_create_a_performance_ob_00426564);
        return;
      }
      iVar2 = (**(code **)(*DAT_00468830 + 0xc))(DAT_00468830);
      if (iVar2 < 0) {
        FUN_00411b80(0,s_Couldn_t_initialize_the_performa_00426540);
        return;
      }
      (**(code **)(*DAT_00468830 + 0x88))(DAT_00468830,&DAT_004207d0,&stack0xffffffec,4);
      DAT_0043bdd0 = (**(code **)(*DAT_00468830 + 0x60))(DAT_00468830,0);
      if (DAT_0043bdd0 < 0) {
        FUN_00411b80(DAT_0043bdd0,s_Could_not_add_port_to_performanc_0042651c);
        return;
      }
      DAT_00430504 = 1;
    }
  }
  return;
}



/* 004121a0 FUN_004121a0 undefined __stdcall FUN_004121a0(void) */

void FUN_004121a0(void)

{
  HRESULT HVar1;
  int iVar2;
  int *piStack_37c;
  undefined1 *puStack_378;
  int *piStack_36c;
  short asStack_244 [8];
  short asStack_234 [282];
  
  if ((DAT_0046096c != '\0') && (DAT_00430504 != '\0')) {
    DAT_00430504 = 0;
    HVar1 = CoCreateInstance((IID *)&DAT_00420800,(LPUNKNOWN)0x0,3,(IID *)&DAT_004207c0,
                             &DAT_00468838);
    if (HVar1 < 0) {
      FUN_00411b80(0,s_Couldn_t_create_a_loader_object_004266b4);
      return;
    }
    DAT_0043bdd0 = 0x80004005;
    DAT_0043bdd0 = (**(code **)(*DAT_00468838 + 0x14))();
    if (DAT_0043bdd0 < 0) {
      piStack_36c = (int *)0x41222f;
      FUN_00411b80(DAT_0043bdd0,s_Couldn_t_set_the_search_director_00426658);
      return;
    }
    piStack_36c = DAT_00468838;
    (**(code **)(*DAT_00468838 + 0x28))();
    piStack_36c = (int *)0x350;
    puStack_378 = (undefined1 *)0x41228b;
    FUN_004165d4(asStack_234,u_noControl2_sgt_00426638);
    piStack_37c = DAT_00468838;
    puStack_378 = (undefined1 *)&piStack_36c;
    DAT_0043bdd0 = (**(code **)(*DAT_00468838 + 0xc))();
    if (DAT_0043bdd0 < 0) {
      FUN_00411b80(DAT_0043bdd0,s_Couldn_t_load_music_segment_0042661c);
      return;
    }
    FUN_004165d4(asStack_244,u_noControl_dls_00426600);
    puStack_378 = (undefined1 *)0x12;
    piStack_37c = (int *)0x350;
    iVar2 = (**(code **)(*DAT_00468838 + 0xc))
                      (DAT_00468838,&piStack_37c,&DAT_00420840,&DAT_00460968);
    if (-1 < iVar2) {
      (**(code **)(*DAT_00460968 + 8))(DAT_00460968);
    }
    DAT_0043bdd0 = (**(code **)(*DAT_00468824 + 0x4c))
                             (DAT_00468824,&DAT_004207e0,0xffffffff,0,0,DAT_00460968);
    DAT_00430504 = '\x01';
  }
  return;
}



/* 00412380 FUN_00412380 undefined __stdcall FUN_00412380(void) */

void FUN_00412380(void)

{
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____shutdownDMusic_____004266d4);
  }
  if ((DAT_0046096c == '\x01') && (DAT_00430504 == '\x01')) {
    if (DAT_00468824 != (int *)0x0) {
      FUN_00411ec0(DAT_00468824);
      if (DAT_00468824 != (int *)0x0) {
        (**(code **)(*DAT_00468824 + 8))(DAT_00468824);
      }
    }
    if (DAT_00468830 != (int *)0x0) {
      (**(code **)(*DAT_00468830 + 0x14))(DAT_00468830,0,0,0,0);
      (**(code **)(*DAT_00468830 + 0x98))(DAT_00468830);
      (**(code **)(*DAT_00468830 + 8))(DAT_00468830);
    }
    if (DAT_00468838 != (int *)0x0) {
      (**(code **)(*DAT_00468838 + 0x24))(DAT_00468838,&DAT_004207f0);
      (**(code **)(*DAT_00468838 + 8))(DAT_00468838);
    }
    if (DAT_00468834 != (int *)0x0) {
      (**(code **)(*DAT_00468834 + 8))(DAT_00468834);
    }
                    /* WARNING: Could not recover jumptable at 0x00412432. Too many branches */
                    /* WARNING: Treating indirect jump as call */
    CoUninitialize();
    return;
  }
  return;
}



/* 00412440 FUN_00412440 undefined __stdcall FUN_00412440(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00412440(void)

{
  byte bVar1;
  float fVar2;
  bool bVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  float10 fVar8;
  longlong lVar9;
  float fStack00000004;
  char cStack0000000b;
  
  FUN_00415f90();
  iVar6 = 0;
  cStack0000000b = '\0';
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_fadeToWhite_004266f0);
  }
  iVar7 = 0;
  do {
    bVar1 = (&DAT_00460379)[iVar7];
    fStack00000004 = (float)(uint)(byte)(&DAT_0046037a)[iVar7];
    *(float *)(&stack0x00000014 + iVar7) = (float)(byte)(&DAT_00460378)[iVar7];
    iVar4 = iVar7 + 4;
    *(float *)(&stack0x00000414 + iVar7) = (float)bVar1;
    *(float *)(&stack0x00000814 + iVar7) = (float)(int)fStack00000004;
    iVar7 = iVar4;
  } while (iVar4 < 0x400);
  fVar2 = _DAT_00420648 / (_DAT_00420598 / _DAT_00422084);
  iVar7 = 0;
  do {
    iVar4 = iVar7 + 4;
    *(float *)(&stack0x00000c14 + iVar7) =
         (_DAT_00420784 - *(float *)(&stack0x00000014 + iVar7)) * fVar2;
    *(float *)(&stack0x00001014 + iVar7) =
         (_DAT_00420784 - *(float *)(&stack0x00000414 + iVar7)) * fVar2;
    *(float *)(&stack0x00001414 + iVar7) =
         (_DAT_00420784 - *(float *)(&stack0x00000814 + iVar7)) * fVar2;
    iVar7 = iVar4;
  } while (iVar4 < 0x400);
  do {
    DAT_0043bdd0 = (**(code **)(*DAT_00468750 + 0x58))();
    iVar6 = iVar6 + 1;
    if (600 < iVar6) {
      return;
    }
    bVar3 = false;
    iVar7 = 0;
    do {
      *(float *)(&stack0x00000014 + iVar7) =
           *(float *)(&stack0x00000c14 + iVar7) + *(float *)(&stack0x00000014 + iVar7);
      fStack00000004 = *(float *)(&stack0x00001014 + iVar7) + *(float *)(&stack0x00000414 + iVar7);
      *(float *)(&stack0x00000414 + iVar7) = fStack00000004;
      *(float *)(&stack0x00000814 + iVar7) =
           *(float *)(&stack0x00001414 + iVar7) + *(float *)(&stack0x00000814 + iVar7);
      lVar9 = __ftol();
      iVar4 = (int)lVar9;
      lVar9 = __ftol();
      fStack00000004 = (float)lVar9;
      lVar9 = __ftol();
      iVar5 = (int)lVar9;
      if (iVar4 < 0xff) {
        bVar3 = true;
      }
      if ((int)fStack00000004 < 0xff) {
        bVar3 = true;
      }
      if (iVar5 < 0xff) {
        bVar3 = true;
      }
      if (0xff < iVar4) {
        iVar4 = 0xff;
      }
      if (0xff < (int)fStack00000004) {
        fStack00000004 = 3.57331e-43;
      }
      if (0xff < iVar5) {
        iVar5 = 0xff;
      }
      (&DAT_00460378)[iVar7] = (char)iVar4;
      (&DAT_00460379)[iVar7] = SUB41(fStack00000004,0);
      (&DAT_0046037a)[iVar7] = (char)iVar5;
      iVar7 = iVar7 + 4;
    } while (iVar7 < 0x400);
    iVar7 = 100;
    do {
      DAT_0043bdd0 = (**(code **)(*DAT_00468758 + 0x18))();
      iVar7 = iVar7 + -1;
      if ((-1 < DAT_0043bdd0) || (Sleep(10), -1 < DAT_0043bdd0)) break;
    } while (iVar7 != 0);
    FUN_00408400();
    fVar8 = FUN_0040d260();
    if ((fVar8 == (float10)_DAT_0042062c) &&
       (fVar8 = (float10)FUN_0040d5c0(0), fVar8 == (float10)_DAT_0042062c)) {
      cStack0000000b = '\x01';
LAB_00412680:
      fVar8 = FUN_0040d260();
      if (fVar8 != (float10)_DAT_0042062c) {
        return;
      }
      fVar8 = (float10)FUN_0040d5c0(0);
      if (fVar8 != (float10)_DAT_0042062c) {
        return;
      }
    }
    else if (cStack0000000b != '\0') goto LAB_00412680;
    if (!bVar3) {
      return;
    }
  } while( true );
}



/* 004126c0 FUN_004126c0 undefined __stdcall FUN_004126c0(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004126c0(void)

{
  byte bVar1;
  float fVar2;
  bool bVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  float10 fVar8;
  longlong lVar9;
  float fStack00000004;
  char cStack0000000b;
  
  FUN_00415f90();
  iVar6 = 0;
  cStack0000000b = '\0';
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_fadeToBlack_00426700);
  }
  iVar7 = 0;
  do {
    bVar1 = (&DAT_00460379)[iVar7];
    fStack00000004 = (float)(uint)(byte)(&DAT_0046037a)[iVar7];
    *(float *)(&stack0x00000014 + iVar7) = (float)(byte)(&DAT_00460378)[iVar7];
    iVar4 = iVar7 + 4;
    *(float *)(&stack0x00000414 + iVar7) = (float)bVar1;
    *(float *)(&stack0x00000814 + iVar7) = (float)(int)fStack00000004;
    iVar7 = iVar4;
  } while (iVar4 < 0x400);
  fVar2 = _DAT_00420648 / (_DAT_00420788 / _DAT_00422084);
  iVar7 = 0;
  do {
    iVar4 = iVar7 + 4;
    *(float *)(&stack0x00000c14 + iVar7) = *(float *)(&stack0x00000014 + iVar7) * fVar2;
    *(float *)(&stack0x00001014 + iVar7) = *(float *)(&stack0x00000414 + iVar7) * fVar2;
    *(float *)(&stack0x00001414 + iVar7) = *(float *)(&stack0x00000814 + iVar7) * fVar2;
    iVar7 = iVar4;
  } while (iVar4 < 0x400);
  do {
    DAT_0043bdd0 = (**(code **)(*DAT_00468750 + 0x58))();
    iVar6 = iVar6 + 1;
    if (600 < iVar6) {
      return;
    }
    bVar3 = false;
    iVar7 = 0;
    do {
      *(float *)(&stack0x00000014 + iVar7) =
           *(float *)(&stack0x00000014 + iVar7) - *(float *)(&stack0x00000c14 + iVar7);
      fStack00000004 = *(float *)(&stack0x00000414 + iVar7) - *(float *)(&stack0x00001014 + iVar7);
      *(float *)(&stack0x00000414 + iVar7) = fStack00000004;
      *(float *)(&stack0x00000814 + iVar7) =
           *(float *)(&stack0x00000814 + iVar7) - *(float *)(&stack0x00001414 + iVar7);
      lVar9 = __ftol();
      iVar4 = (int)lVar9;
      lVar9 = __ftol();
      fStack00000004 = (float)lVar9;
      lVar9 = __ftol();
      iVar5 = (int)lVar9;
      if (0 < iVar4) {
        bVar3 = true;
      }
      if (0 < (int)fStack00000004) {
        bVar3 = true;
      }
      if (0 < iVar5) {
        bVar3 = true;
      }
      if (iVar4 < 0) {
        iVar4 = 0;
      }
      if ((int)fStack00000004 < 0) {
        fStack00000004 = 0.0;
      }
      if (iVar5 < 0) {
        iVar5 = 0;
      }
      (&DAT_00460378)[iVar7] = (char)iVar4;
      (&DAT_00460379)[iVar7] = SUB41(fStack00000004,0);
      (&DAT_0046037a)[iVar7] = (char)iVar5;
      iVar7 = iVar7 + 4;
    } while (iVar7 < 0x400);
    iVar7 = 100;
    do {
      DAT_0043bdd0 = (**(code **)(*DAT_00468758 + 0x18))();
      iVar7 = iVar7 + -1;
      if ((-1 < DAT_0043bdd0) || (Sleep(10), -1 < DAT_0043bdd0)) break;
    } while (iVar7 != 0);
    FUN_00408400();
    fVar8 = FUN_0040d260();
    if ((fVar8 == (float10)_DAT_0042062c) &&
       (fVar8 = (float10)FUN_0040d5c0(0), fVar8 == (float10)_DAT_0042062c)) {
      cStack0000000b = '\x01';
LAB_004128e6:
      fVar8 = FUN_0040d260();
      if (fVar8 != (float10)_DAT_0042062c) {
        return;
      }
      fVar8 = (float10)FUN_0040d5c0(0);
      if (fVar8 != (float10)_DAT_0042062c) {
        return;
      }
    }
    else if (cStack0000000b != '\0') goto LAB_004128e6;
    if (!bVar3) {
      return;
    }
  } while( true );
}



/* 00412930 FUN_00412930 undefined __stdcall FUN_00412930(void) */

void FUN_00412930(void)

{
  int iVar1;
  longlong lVar2;
  longlong lVar3;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____measureFPS_____00426770);
  }
  DAT_004686d0 = 1;
  iVar1 = 0x32;
  do {
    FUN_004038e0();
    iVar1 = iVar1 + -1;
  } while (iVar1 != 0);
  QueryPerformanceCounter((LARGE_INTEGER *)&DAT_004299a8);
  iVar1 = 0x32;
  do {
    FUN_004038e0();
    iVar1 = iVar1 + -1;
  } while (iVar1 != 0);
  QueryPerformanceCounter((LARGE_INTEGER *)&DAT_0043cf68);
  lVar2 = __ftol();
  DAT_004686d0 = 0;
  QueryPerformanceCounter((LARGE_INTEGER *)&DAT_004299a8);
  iVar1 = 0x32;
  do {
    FUN_004038e0();
    iVar1 = iVar1 + -1;
  } while (iVar1 != 0);
  QueryPerformanceCounter((LARGE_INTEGER *)&DAT_0043cf68);
  lVar3 = __ftol();
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_measureFPS___fps1__d_00426758);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_measureFPS___fps2__d_00426740);
    }
  }
  if (((int)lVar2 * 6 < (int)lVar3) && (DAT_004686d0 = 1, DAT_004686e4 != (int *)0x0)) {
    FUN_004142de(DAT_004686e4,(byte *)s_measureFPS___Failure_to_flip_on_V_00426710);
  }
  return;
}



/* 00412aa0 FUN_00412aa0 undefined __stdcall FUN_00412aa0(void) */

void FUN_00412aa0(void)

{
  if ((DAT_00468744 != '\0') && (1 < DAT_0043b42c)) {
    FUN_00412b70();
    FUN_00412af0();
    DAT_0043bdd0 = (**(code **)(*DAT_00468764 + 0x14))(DAT_00468764,0,DAT_0046876c,0,0x1000000,0);
    FUN_00403960();
    FUN_00412af0();
    return;
  }
  return;
}



/* 00412af0 FUN_00412af0 undefined __stdcall FUN_00412af0(void) */

void FUN_00412af0(void)

{
  byte *pbVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  
  FUN_004037a0();
  iVar4 = 0;
  iVar6 = DAT_004220a8;
  if (0 < DAT_004220ac) {
    do {
      iVar2 = DAT_00460988 * iVar4;
      iVar3 = 0;
      if (0 < iVar6) {
        iVar5 = DAT_00444c78 * iVar4 * 4;
        do {
          pbVar1 = (byte *)(DAT_0042990c + iVar2);
          iVar2 = iVar2 + 1;
          iVar3 = iVar3 + 1;
          *(undefined4 *)(iVar5 + DAT_00429950) = (&DAT_0043b698)[*pbVar1];
          iVar5 = iVar5 + 4;
          iVar6 = DAT_004220a8;
        } while (iVar3 < DAT_004220a8);
      }
      iVar4 = iVar4 + 1;
    } while (iVar4 < DAT_004220ac);
  }
  FUN_00403850();
  return;
}



/* 00412b70 FUN_00412b70 undefined __stdcall FUN_00412b70(void) */

void FUN_00412b70(void)

{
  int iVar1;
  int iVar2;
  
  iVar1 = 0;
  do {
    iVar2 = iVar1 + 4;
    *(uint *)((int)&DAT_0043b698 + iVar1) =
         (uint)CONCAT21(CONCAT11((&DAT_00460378)[iVar1],(&DAT_00460379)[iVar1]),
                        (&DAT_0046037a)[iVar1]);
    iVar1 = iVar2;
  } while (iVar2 < 0x400);
  return;
}



/* 00412ba0 FUN_00412ba0 undefined __stdcall FUN_00412ba0(void) */

void FUN_00412ba0(void)

{
  FILE *pFVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_____checkForNewLevels_______004267f4);
  }
  wsprintfA(&DAT_0043ba98,s_gameData_gfx_levelm99_bear_004267d8);
  pFVar1 = (FILE *)FUN_004143d1(&DAT_0043ba98,&DAT_00425f00);
  if (pFVar1 != (FILE *)0x0) {
    FUN_004146e3(pFVar1);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_Found_some_new_Levels__004267c0);
    }
    iVar4 = 0;
    do {
      wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02dt_bear_00425f04,iVar4);
      pFVar1 = (FILE *)FUN_004143d1(&DAT_0043ba98,&DAT_00425f00);
      if (pFVar1 == (FILE *)0x0) break;
      FUN_004146e3(pFVar1);
      iVar4 = iVar4 + 1;
    } while (iVar4 < 0x50);
    if (DAT_004686e4 != (int *)0x0) {
      FUN_004142de(DAT_004686e4,(byte *)s_Found__d_old_Level_s_____004267a4);
    }
    iVar3 = 99;
    if (iVar4 < 99) {
      do {
        wsprintfA(&DAT_0043ba98,s_gameData_gfx_levelm_02d_bear_00426784,iVar3);
        pFVar1 = (FILE *)FUN_004143d1(&DAT_0043ba98,&DAT_00425f00);
        if (pFVar1 == (FILE *)0x0) {
          return;
        }
        FUN_004146e3(pFVar1);
        wsprintfA(&DAT_0043ba98,s_gameData_gfx_levelm_02d_bear_00426784,iVar3);
        wsprintfA((LPSTR)&DAT_0043b598,s_gameData_gfx_levelm_02d_bear_00426784,iVar4);
        iVar2 = FUN_004165f9(&DAT_0043ba98,(LPCSTR)&DAT_0043b598);
        if (iVar2 == 0) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)&DAT_0043b598);
          }
        }
        else {
          FUN_00411b80(0,(char *)&DAT_0043b598);
        }
        wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02d_bear_0042294c,iVar3);
        wsprintfA((LPSTR)&DAT_0043b598,s_gameData_gfx_level_02d_bear_0042294c,iVar4);
        iVar2 = FUN_004165f9(&DAT_0043ba98,(LPCSTR)&DAT_0043b598);
        if (iVar2 == 0) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)&DAT_0043b598);
          }
        }
        else {
          FUN_00411b80(0,(char *)&DAT_0043b598);
        }
        wsprintfA(&DAT_0043ba98,s_gameData_gfx_level_02dt_bear_00425f04,iVar3);
        wsprintfA((LPSTR)&DAT_0043b598,s_gameData_gfx_level_02dt_bear_00425f04,iVar4);
        iVar2 = FUN_004165f9(&DAT_0043ba98,(LPCSTR)&DAT_0043b598);
        if (iVar2 == 0) {
          if (DAT_004686e4 != (int *)0x0) {
            FUN_004142de(DAT_004686e4,(byte *)&DAT_0043b598);
          }
        }
        else {
          FUN_00411b80(0,(char *)&DAT_0043b598);
        }
        iVar4 = iVar4 + 1;
        iVar3 = iVar3 + -1;
      } while (iVar4 < iVar3);
    }
  }
  return;
}



/* 00412da0 FUN_00412da0 undefined4 __cdecl FUN_00412da0(char param_1) */

undefined4 __cdecl FUN_00412da0(char param_1)

{
  int iVar1;
  
  iVar1 = 0;
  do {
    if ((&DAT_004220b8)[iVar1 * 2] == param_1) {
      return CONCAT31((int3)((uint)iVar1 >> 8),*(undefined1 *)(iVar1 * 2 + 0x4220b9));
    }
    iVar1 = iVar1 + 1;
  } while (iVar1 < 0x87);
  return CONCAT31((int3)((uint)iVar1 >> 8),0xff);
}



/* 00412dd0 FUN_00412dd0 undefined __stdcall FUN_00412dd0(void) */

void FUN_00412dd0(void)

{
  int iVar1;
  bool bVar2;
  int iVar3;
  int iVar4;
  int *local_8;
  undefined *local_4;
  
  if (DAT_004686e4 != (int *)0x0) {
    FUN_004142de(DAT_004686e4,(byte *)s_drawHighScoreMenu_00426840);
  }
  FUN_004037a0();
  FUN_004079b0(s_gameData_gfx_highScoreMenu_bear_00426820,DAT_0042990c,DAT_00460988,0);
  FUN_00411f00();
  iVar4 = 0xb9;
  local_4 = &DAT_00460230;
  local_8 = &DAT_0045fcc8;
  iVar3 = 1;
  do {
    iVar1 = local_8[-10];
    wsprintfA(&DAT_0043ba98,&DAT_0042681c,iVar3);
    FUN_0040a7b0(0x8c,iVar4,2,1,'\0','e','\0','\0');
    if (iVar1 < 1) {
      wsprintfA(&DAT_0043ba98,&DAT_00426814);
    }
    else {
      wsprintfA(&DAT_0043ba98,&DAT_0042614c,iVar1);
    }
    FUN_0040a7b0(0xb5,iVar4,2,1,'\0','e','\0','\0');
    if (0 < iVar1) {
      wsprintfA(&DAT_0043ba98,&DAT_00425f7c,local_4 + -0x140);
      FUN_0040a540(0xbe,iVar4,2,2,0,0x65,0,0,0);
    }
    iVar1 = *local_8;
    wsprintfA(&DAT_0043ba98,&DAT_0042681c,iVar3);
    FUN_0040a7b0(0x186,iVar4,2,1,'\0','e','\0','\0');
    if (iVar1 < 1) {
      wsprintfA(&DAT_0043ba98,&DAT_00426814);
    }
    else {
      wsprintfA(&DAT_0043ba98,&DAT_0042614c,iVar1);
    }
    FUN_0040a7b0(0x1af,iVar4,2,1,'\0','e','\0','\0');
    if (0 < iVar1) {
      wsprintfA(&DAT_0043ba98,&DAT_00425f7c,local_4);
      FUN_0040a540(0x1b8,iVar4,2,2,0,0x65,0,0,0);
    }
    local_8 = local_8 + 1;
    local_4 = local_4 + 0x20;
    iVar4 = iVar4 + 0x14;
    bVar2 = iVar3 < 10;
    iVar3 = iVar3 + 1;
  } while (bVar2);
  FUN_00403850();
  (**(code **)(*DAT_00468760 + 0x1c))(DAT_00468760,0,0,DAT_00468768,0,0x10);
  return;
}



/* 00412fd0 DirectDrawCreate undefined DirectDrawCreate(void) */

void DirectDrawCreate(void)

{
                    /* WARNING: Could not recover jumptable at 0x00412fd0. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  DirectDrawCreate();
  return;
}



/* 00413fe0 DirectInputCreateA undefined DirectInputCreateA(void) */

void DirectInputCreateA(void)

{
                    /* WARNING: Could not recover jumptable at 0x00413fe0. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  DirectInputCreateA();
  return;
}



/* 004142b0 Ordinal_1 undefined Ordinal_1(void) */

void Ordinal_1(void)

{
                    /* WARNING: Could not recover jumptable at 0x004142b0. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  Ordinal_1();
  return;
}



/* 004142b6 FUN_004142b6 undefined __cdecl FUN_004142b6(undefined4 param_1) */

void __cdecl FUN_004142b6(undefined4 param_1)

{
  DAT_00426854 = param_1;
  return;
}



/* 004142c0 FUN_004142c0 uint __stdcall FUN_004142c0(void) */

uint FUN_004142c0(void)

{
  DAT_00426854 = DAT_00426854 * 0x343fd + 0x269ec3;
  return DAT_00426854 >> 0x10 & 0x7fff;
}



/* 004142de FUN_004142de int __cdecl FUN_004142de(int * param_1, byte * param_2) */

int __cdecl FUN_004142de(int *param_1,byte *param_2)

{
  int iVar1;
  int iVar2;
  
  iVar1 = FUN_00416766(param_1);
  iVar2 = FUN_00416830(param_1,param_2,(undefined4 *)&stack0x0000000c);
  FUN_004167f3(iVar1,param_1);
  return iVar2;
}



/* 00414310 FUN_00414310 undefined4 __cdecl FUN_00414310(FILE * param_1, int * param_2, uint param_3, uint param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00414310(FILE *param_1,int *param_2,uint param_3,uint param_4)

{
  uint _Size;
  undefined4 local_8;
  
  local_8 = 0;
  if ((param_3 == 4) ||
     (((1 < param_4 && (param_4 < 0x80000000)) && ((param_3 == 0 || (param_3 == 0x40)))))) {
    _Size = param_4 & 0xfffffffe;
    FUN_004171b6((int *)param_1);
    __freebuf(param_1);
    *(ushort *)&param_1->_flag = (ushort)param_1->_flag & 0xc2f3;
    if ((param_3 & 4) == 0) {
      if (param_2 == (int *)0x0) {
        param_2 = _malloc(_Size);
        if (param_2 == (int *)0x0) {
          _DAT_004689bc = _DAT_004689bc + 1;
          return 0xffffffff;
        }
        *(ushort *)&param_1->_flag = (ushort)param_1->_flag | 0x408;
      }
      else {
        param_1->_flag = param_1->_flag | 0x500;
      }
    }
    else {
      param_1->_flag = param_1->_flag | 4;
      param_2 = &param_1->_charbuf;
      _Size = 2;
    }
    param_1->_cnt = 0;
    param_1->_bufsiz = _Size;
    param_1->_base = (char *)param_2;
    param_1->_ptr = (char *)param_2;
  }
  else {
    local_8 = 0xffffffff;
  }
  return local_8;
}



/* 004143b1 FUN_004143b1 undefined __cdecl FUN_004143b1(LPCSTR param_1, char * param_2, uint param_3) */

void __cdecl FUN_004143b1(LPCSTR param_1,char *param_2,uint param_3)

{
  undefined4 *puVar1;
  
  puVar1 = FUN_004173f8();
  if (puVar1 == (undefined4 *)0x0) {
    return;
  }
  FUN_00417288(param_1,param_2,param_3,puVar1);
  return;
}



/* 004143d1 FUN_004143d1 undefined __cdecl FUN_004143d1(LPCSTR param_1, char * param_2) */

void __cdecl FUN_004143d1(LPCSTR param_1,char *param_2)

{
  FUN_004143b1(param_1,param_2,0x40);
  return;
}



/* 004143e4 FUN_004143e4 undefined __stdcall FUN_004143e4(void) */

void FUN_004143e4(void)

{
  void *extraout_ECX;
  
  FUN_004143fc();
  DAT_004688cc = FUN_004174c0();
  FUN_00417470(extraout_ECX);
  return;
}



/* 004143fc FUN_004143fc undefined __stdcall FUN_004143fc(void) */

void FUN_004143fc(void)

{
  PTR_FUN_00426bf4 = &LAB_00417543;
  PTR_FUN_00426bf0 = __cfltcvt;
  PTR_FUN_00426bf8 = __fassign;
  PTR_FUN_00426bfc = FUN_004174e9;
  PTR_FUN_00426c00 = &LAB_00417591;
  PTR_FUN_00426c04 = __cfltcvt;
  return;
}



/* 00414434 __ftol longlong __stdcall __ftol(void) */

/* Library Function - Single Match
    __ftol
   
   Library: Visual Studio */

longlong __ftol(void)

{
  float10 in_ST0;
  
  return (longlong)ROUND(in_ST0);
}



/* 0041445b FUN_0041445b undefined __cdecl FUN_0041445b(undefined * param_1) */

void __cdecl FUN_0041445b(undefined *param_1)

{
  undefined *lpMem;
  uint *puVar1;
  byte *pbVar2;
  int local_8;
  
  lpMem = param_1;
  if (param_1 != (undefined *)0x0) {
    if (DAT_00468f44 == 3) {
      puVar1 = (uint *)FUN_00417b3e((int)param_1);
      if (puVar1 != (uint *)0x0) {
        FUN_00417b69(puVar1,(int)lpMem);
        return;
      }
    }
    else if ((DAT_00468f44 == 2) &&
            (pbVar2 = (byte *)FUN_00418899(param_1,&local_8,(uint *)&param_1), pbVar2 != (byte *)0x0
            )) {
      FUN_004188f0(local_8,(int)param_1,pbVar2);
      return;
    }
    HeapFree(DAT_00468f40,0,lpMem);
  }
  return;
}



/* 004144c4 FUN_004144c4 uint __cdecl FUN_004144c4(uint param_1, int * param_2) */

uint __cdecl FUN_004144c4(uint param_1,int *param_2)

{
  uint uVar1;
  uint uVar2;
  char *pcVar3;
  int *piVar4;
  byte bVar5;
  undefined3 extraout_var;
  undefined *puVar6;
  int *piVar7;
  
  piVar4 = param_2;
  uVar1 = param_2[3];
  uVar2 = param_2[4];
  if (((uVar1 & 0x82) == 0) || ((uVar1 & 0x40) != 0)) {
LAB_004145cd:
    param_2[3] = uVar1 | 0x20;
  }
  else {
    if ((uVar1 & 1) != 0) {
      param_2[1] = 0;
      if ((uVar1 & 0x10) == 0) goto LAB_004145cd;
      *param_2 = param_2[2];
      param_2[3] = uVar1 & 0xfffffffe;
    }
    uVar1 = param_2[3];
    param_2[1] = 0;
    param_2 = (int *)0x0;
    piVar4[3] = uVar1 & 0xffffffef | 2;
    if (((uVar1 & 0x10c) == 0) &&
       (((piVar4 != (int *)&DAT_00426990 && (piVar4 != (int *)&DAT_004269b0)) ||
        (bVar5 = FUN_00419140(uVar2), CONCAT31(extraout_var,bVar5) == 0)))) {
      FUN_004190fc(piVar4);
    }
    if ((*(ushort *)(piVar4 + 3) & 0x108) == 0) {
      piVar7 = (int *)0x1;
      param_2 = (int *)FUN_00418f4f(uVar2,(char *)&param_1,1);
    }
    else {
      pcVar3 = (char *)piVar4[2];
      piVar7 = (int *)(*piVar4 - (int)pcVar3);
      *piVar4 = (int)(pcVar3 + 1);
      piVar4[1] = piVar4[6] + -1;
      if ((int)piVar7 < 1) {
        if (uVar2 == 0xffffffff) {
          puVar6 = &DAT_00428c38;
        }
        else {
          puVar6 = (undefined *)((&DAT_00468e20)[(int)uVar2 >> 5] + (uVar2 & 0x1f) * 8);
        }
        if ((puVar6[4] & 0x20) != 0) {
          FUN_00418d0a(uVar2,0,2);
        }
      }
      else {
        param_2 = (int *)FUN_00418f4f(uVar2,pcVar3,(uint)piVar7);
      }
      *(undefined1 *)piVar4[2] = (undefined1)param_1;
    }
    if (param_2 == piVar7) {
      return param_1 & 0xff;
    }
    piVar4[3] = piVar4[3] | 0x20;
  }
  return 0xffffffff;
}



/* 004145d9 FUN_004145d9 uint __cdecl FUN_004145d9(char * param_1, uint param_2, uint param_3, int * param_4) */

uint __cdecl FUN_004145d9(char *param_1,uint param_2,uint param_3,int *param_4)

{
  int *piVar1;
  int iVar2;
  int *piVar3;
  uint uVar4;
  int *piVar5;
  int *piVar6;
  int *piVar7;
  
  piVar1 = param_4;
  piVar6 = (int *)(param_2 * param_3);
  if (piVar6 == (int *)0x0) {
    param_3 = 0;
  }
  else {
    piVar5 = piVar6;
    if ((*(ushort *)(param_4 + 3) & 0x10c) == 0) {
      param_4 = (int *)0x1000;
    }
    else {
      param_4 = (int *)param_4[6];
    }
    do {
      if (((piVar1[3] & 0x108U) == 0) || (piVar7 = (int *)piVar1[1], piVar7 == (int *)0x0)) {
        if (param_4 <= piVar5) {
          if (((piVar1[3] & 0x108U) != 0) && (iVar2 = FUN_004171b6(piVar1), iVar2 != 0)) {
LAB_004146da:
            return (uint)((int)piVar6 - (int)piVar5) / param_2;
          }
          piVar7 = piVar5;
          if (param_4 != (int *)0x0) {
            piVar7 = (int *)((int)piVar5 - (uint)piVar5 % (uint)param_4);
          }
          piVar3 = (int *)FUN_00418f4f(piVar1[4],param_1,(uint)piVar7);
          if ((piVar3 == (int *)0xffffffff) ||
             (piVar5 = (int *)((int)piVar5 - (int)piVar3), piVar3 < piVar7)) {
            piVar1[3] = piVar1[3] | 0x20;
            goto LAB_004146da;
          }
          goto LAB_00414691;
        }
        uVar4 = FUN_004144c4((int)*param_1,piVar1);
        if (uVar4 == 0xffffffff) goto LAB_004146da;
        param_1 = param_1 + 1;
        param_4 = (int *)piVar1[6];
        piVar5 = (int *)((int)piVar5 - 1);
        if ((int)param_4 < 1) {
          param_4 = (int *)0x1;
        }
      }
      else {
        piVar3 = piVar5;
        if (piVar7 <= piVar5) {
          piVar3 = piVar7;
        }
        FUN_00419170((undefined4 *)*piVar1,(undefined4 *)param_1,(uint)piVar3);
        piVar1[1] = piVar1[1] - (int)piVar3;
        *piVar1 = *piVar1 + (int)piVar3;
        piVar5 = (int *)((int)piVar5 - (int)piVar3);
LAB_00414691:
        param_1 = param_1 + (int)piVar3;
      }
    } while (piVar5 != (int *)0x0);
  }
  return param_3;
}



/* 004146e3 FUN_004146e3 undefined4 __cdecl FUN_004146e3(FILE * param_1) */

undefined4 __cdecl FUN_004146e3(FILE *param_1)

{
  int iVar1;
  undefined4 uVar2;
  
  uVar2 = 0xffffffff;
  if ((param_1->_flag & 0x40U) == 0) {
    if ((param_1->_flag & 0x83U) != 0) {
      uVar2 = FUN_004171b6((int *)param_1);
      __freebuf(param_1);
      iVar1 = FUN_00416072(param_1->_file);
      if (iVar1 < 0) {
        uVar2 = 0xffffffff;
      }
      else if (param_1->_tmpfname != (char *)0x0) {
        FUN_0041445b(param_1->_tmpfname);
        param_1->_tmpfname = (char *)0x0;
      }
    }
  }
  else {
    uVar2 = 0xffffffff;
  }
  param_1->_flag = 0;
  return uVar2;
}



/* 00414740 FUN_00414740 undefined __stdcall FUN_00414740(void) */

void FUN_00414740(void)

{
  float10 in_ST0;
  float10 in_ST1;
  
  FUN_00414762(SUB84((double)in_ST1,0),(uint)((ulonglong)(double)in_ST1 >> 0x20),
               SUB84((double)in_ST0,0),(uint)((ulonglong)(double)in_ST0 >> 0x20));
  return;
}



/* 00414762 FUN_00414762 undefined1[10] __cdecl FUN_00414762(int param_1, uint param_2, int param_3, uint param_4) */
/* DECOMPILAZIONE FALLITA: 
Low-level Error: Overlapping input varnodes */

/* 00414935 FUN_00414935 undefined __stdcall FUN_00414935(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_00414935(void)

{
  float10 in_ST0;
  
  if (ROUND(in_ST0) == in_ST0) {
    return;
  }
  return;
}



/* 0041495d FUN_0041495d float10 __cdecl FUN_0041495d(double param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0041495d(double param_1)

{
  double dVar1;
  uint uVar2;
  int iVar3;
  float10 fVar4;
  uint uVar5;
  
  uVar2 = FUN_0041a439();
  if ((param_1._6_2_ & 0x7ff0) == 0x7ff0) {
    iVar3 = FUN_0041a301(SUB84(param_1,0),(uint)((ulonglong)param_1 >> 0x20));
    if (0 < iVar3) {
      if (iVar3 < 3) {
        FUN_0041a439();
        return (float10)param_1;
      }
      if (iVar3 == 3) {
        fVar4 = FUN_00419c11(0xb,param_1);
        return fVar4;
      }
    }
    dVar1 = param_1 + _DAT_00420940;
    uVar5 = 8;
  }
  else {
    fVar4 = __frnd(param_1);
    dVar1 = (double)fVar4;
    if ((dVar1 == param_1) || ((uVar2 & 0x20) != 0)) {
      FUN_0041a439();
      return (float10)dVar1;
    }
    uVar5 = 0x10;
  }
  fVar4 = FUN_00419c64(uVar5,0xb,param_1,dVar1,uVar2);
  return fVar4;
}



/* 00414a2c FUN_00414a2c uint __cdecl FUN_00414a2c(undefined4 * param_1) */

uint __cdecl FUN_00414a2c(undefined4 *param_1)

{
  byte bVar1;
  uint uVar2;
  int iVar3;
  undefined *puVar4;
  
  uVar2 = param_1[3];
  if (((uVar2 & 0x83) != 0) && ((uVar2 & 0x40) == 0)) {
    if ((uVar2 & 2) == 0) {
      param_1[3] = uVar2 | 1;
      if ((uVar2 & 0x10c) == 0) {
        FUN_004190fc(param_1);
      }
      else {
        *param_1 = param_1[2];
      }
      iVar3 = FUN_00416125(param_1[4],(char *)param_1[2],(char *)param_1[6]);
      param_1[1] = iVar3;
      if ((iVar3 != 0) && (iVar3 != -1)) {
        if ((param_1[3] & 0x82) == 0) {
          uVar2 = param_1[4];
          if (uVar2 == 0xffffffff) {
            puVar4 = &DAT_00428c38;
          }
          else {
            puVar4 = (undefined *)((&DAT_00468e20)[(int)uVar2 >> 5] + (uVar2 & 0x1f) * 8);
          }
          if ((puVar4[4] & 0x82) == 0x82) {
            param_1[3] = param_1[3] | 0x2000;
          }
        }
        if (((param_1[6] == 0x200) && ((param_1[3] & 8) != 0)) && ((param_1[3] & 0x400) == 0)) {
          param_1[6] = 0x1000;
        }
        param_1[1] = iVar3 + -1;
        bVar1 = *(byte *)*param_1;
        *param_1 = (byte *)*param_1 + 1;
        return (uint)bVar1;
      }
      param_1[3] = param_1[3] | (-(uint)(iVar3 != 0) & 0x10) + 0x10;
      param_1[1] = 0;
    }
    else {
      param_1[3] = uVar2 | 0x20;
    }
  }
  return 0xffffffff;
}



/* 00414b05 _malloc void * __cdecl _malloc(size_t _Size) */

/* Library Function - Single Match
    _malloc
   
   Library: Visual Studio 2003 Release */

void * __cdecl _malloc(size_t _Size)

{
  void *pvVar1;
  
  pvVar1 = __nh_malloc(_Size,DAT_004689d4);
  return pvVar1;
}



/* 00414b17 __nh_malloc void * __cdecl __nh_malloc(size_t _Size, int _NhFlag) */

/* Library Function - Single Match
    __nh_malloc
   
   Library: Visual Studio 2003 Release */

void * __cdecl __nh_malloc(size_t _Size,int _NhFlag)

{
  void *pvVar1;
  int iVar2;
  
  if (_Size < 0xffffffe1) {
    do {
      pvVar1 = (void *)FUN_00414b43((uint *)_Size);
      if (pvVar1 != (void *)0x0) {
        return pvVar1;
      }
      if (_NhFlag == 0) {
        return (void *)0x0;
      }
      iVar2 = FUN_0041a4b2(_Size);
    } while (iVar2 != 0);
  }
  return (void *)0x0;
}



/* 00414b43 FUN_00414b43 undefined __cdecl FUN_00414b43(uint * param_1) */

void __cdecl FUN_00414b43(uint *param_1)

{
  int *piVar1;
  uint dwBytes;
  
  if (DAT_00468f44 == 3) {
    if ((param_1 <= DAT_00468f3c) && (piVar1 = FUN_00417e92(param_1), piVar1 != (int *)0x0)) {
      return;
    }
  }
  else if (DAT_00468f44 == 2) {
    if (param_1 == (uint *)0x0) {
      dwBytes = 0x10;
    }
    else {
      dwBytes = (int)param_1 + 0xfU & 0xfffffff0;
    }
    if ((dwBytes <= DAT_00428c34) && (piVar1 = FUN_00418935(dwBytes >> 4), piVar1 != (int *)0x0)) {
      return;
    }
    goto LAB_00414ba6;
  }
  if (param_1 == (uint *)0x0) {
    param_1 = (uint *)0x1;
  }
  dwBytes = (int)param_1 + 0xfU & 0xfffffff0;
LAB_00414ba6:
  HeapAlloc(DAT_00468f40,0,dwBytes);
  return;
}



/* 00414bb7 FUN_00414bb7 undefined __cdecl FUN_00414bb7(byte * param_1, uint param_2, byte * param_3, int * param_4) */

void __cdecl FUN_00414bb7(byte *param_1,uint param_2,byte *param_3,int *param_4)

{
  FUN_00414bd2(param_1,param_2,param_3,param_4,(undefined *)0x0);
  return;
}



/* 00414bd2 FUN_00414bd2 int __cdecl FUN_00414bd2(byte * param_1, uint param_2, byte * param_3, int * param_4, undefined * param_5) */

int __cdecl FUN_00414bd2(byte *param_1,uint param_2,byte *param_3,int *param_4,undefined *param_5)

{
  byte bVar1;
  undefined *puVar2;
  byte *pbVar3;
  byte *pbVar4;
  uint local_8;
  
  local_8 = param_2;
  puVar2 = param_5;
  if (param_5 == (undefined *)0x0) {
    puVar2 = PTR_PTR_00426880;
  }
  pbVar3 = param_3;
  if (param_2 != 0) {
    do {
      bVar1 = *pbVar3;
      if (bVar1 == 0) break;
      if (bVar1 == 0x25) {
        pbVar4 = pbVar3 + 1;
        bVar1 = *pbVar4;
        if (bVar1 == 0x23) {
          pbVar4 = pbVar3 + 2;
        }
        DAT_00469f68 = (uint)(bVar1 == 0x23);
        FUN_00414c82(*pbVar4,param_4,(byte *)&param_1,&local_8,(int)puVar2);
      }
      else {
        if (((PTR_DAT_00428e00[(uint)bVar1 * 2 + 1] & 0x80) != 0) && (1 < local_8)) {
          *param_1 = bVar1;
          param_1 = param_1 + 1;
          pbVar3 = pbVar3 + 1;
          local_8 = local_8 - 1;
        }
        *param_1 = *pbVar3;
        param_1 = param_1 + 1;
        local_8 = local_8 - 1;
        pbVar4 = pbVar3;
      }
      pbVar3 = pbVar4 + 1;
    } while (local_8 != 0);
    if (local_8 != 0) {
      *param_1 = 0;
      return param_2 - local_8;
    }
  }
  return 0;
}



/* 00414c82 FUN_00414c82 undefined __cdecl FUN_00414c82(char param_1, int * param_2, byte * param_3, uint * param_4, int param_5) */

void __cdecl FUN_00414c82(char param_1,int *param_2,byte *param_3,uint *param_4,int param_5)

{
  int iVar1;
  int iVar2;
  int iVar3;
  byte *pbVar4;
  uint uVar5;
  char *pcVar6;
  
  if (param_1 < '[') {
    if (param_1 != 'Z') {
      if ('M' < param_1) {
        if (param_1 == 'S') {
          uVar5 = 2;
          iVar2 = *param_2;
        }
        else {
          if (param_1 == 'U') {
            iVar3 = param_2[6];
          }
          else {
            if (param_1 != 'W') {
              if (param_1 == 'X') {
                DAT_00469f68 = 0;
                pbVar4 = *(byte **)(param_5 + 0xa8);
                goto LAB_00415008;
              }
              if (param_1 != 'Y') {
                return;
              }
              uVar5 = 4;
              iVar2 = (param_2[5] / 100 + 0x13) * 100 + param_2[5] % 100;
              goto LAB_00414dbe;
            }
            if (param_2[6] == 0) {
              iVar3 = 6;
            }
            else {
              iVar3 = param_2[6] + -1;
            }
          }
          iVar1 = param_2[7];
          if (iVar1 < iVar3) {
            iVar2 = 0;
          }
          else {
            iVar2 = iVar1 / 7;
            if (iVar3 <= iVar1 % 7) {
              iVar2 = iVar2 + 1;
            }
          }
          uVar5 = 2;
        }
        goto LAB_00414dbe;
      }
      if (param_1 == 'M') {
        uVar5 = 2;
        iVar2 = param_2[1];
        goto LAB_00414dbe;
      }
      if (param_1 == '%') {
        **(undefined1 **)param_3 = 0x25;
        *(int *)param_3 = *(int *)param_3 + 1;
        *param_4 = *param_4 - 1;
        return;
      }
      if (param_1 == 'A') {
        pcVar6 = *(char **)(param_5 + 0x1c + param_2[6] * 4);
        goto LAB_00415064;
      }
      if (param_1 == 'B') {
        pcVar6 = *(char **)(param_5 + 0x68 + param_2[4] * 4);
        goto LAB_00415064;
      }
      if (param_1 == 'H') {
        uVar5 = 2;
        iVar2 = param_2[2];
        goto LAB_00414dbe;
      }
      if (param_1 != 'I') {
        return;
      }
      iVar2 = param_2[2] % 0xc;
      if (iVar2 == 0) {
        iVar2 = 0xc;
      }
LAB_00414ceb:
      uVar5 = 2;
LAB_00414dbe:
      DAT_00469f6c = DAT_00469f68;
      FUN_00415098(iVar2,uVar5,(int *)param_3,param_4);
      return;
    }
  }
  else {
    if (param_1 < 'n') {
      if (param_1 == 'm') {
        iVar2 = param_2[4];
        uVar5 = 2;
      }
      else {
        if (param_1 == 'a') {
          pcVar6 = *(char **)(param_5 + param_2[6] * 4);
          goto LAB_00415064;
        }
        if (param_1 == 'b') {
          pcVar6 = *(char **)(param_5 + 0x38 + param_2[4] * 4);
          goto LAB_00415064;
        }
        if (param_1 == 'c') {
          if (DAT_00469f68 == 0) {
            pbVar4 = *(byte **)(param_5 + 0xa0);
          }
          else {
            DAT_00469f68 = 0;
            pbVar4 = *(byte **)(param_5 + 0xa4);
          }
          FUN_00415150(pbVar4,(int)param_2,param_3,param_4,param_5);
          if (*param_4 == 0) {
            return;
          }
          **(undefined1 **)param_3 = 0x20;
          *(int *)param_3 = *(int *)param_3 + 1;
          *param_4 = *param_4 - 1;
          pbVar4 = *(byte **)(param_5 + 0xa8);
          goto LAB_00415008;
        }
        if (param_1 == 'd') {
          uVar5 = 2;
          iVar2 = param_2[3];
          goto LAB_00414dbe;
        }
        if (param_1 != 'j') {
          return;
        }
        iVar2 = param_2[7];
        uVar5 = 3;
      }
      iVar2 = iVar2 + 1;
      goto LAB_00414dbe;
    }
    if (param_1 == 'p') {
      if (param_2[2] < 0xc) {
        pcVar6 = *(char **)(param_5 + 0x98);
      }
      else {
        pcVar6 = *(char **)(param_5 + 0x9c);
      }
      goto LAB_00415064;
    }
    if (param_1 == 'w') {
      uVar5 = 1;
      iVar2 = param_2[6];
      goto LAB_00414dbe;
    }
    if (param_1 == 'x') {
      if (DAT_00469f68 == 0) {
        pbVar4 = *(byte **)(param_5 + 0xa0);
      }
      else {
        DAT_00469f68 = 0;
        pbVar4 = *(byte **)(param_5 + 0xa4);
      }
LAB_00415008:
      FUN_00415150(pbVar4,(int)param_2,param_3,param_4,param_5);
      return;
    }
    if (param_1 == 'y') {
      iVar2 = param_2[5] % 100;
      goto LAB_00414ceb;
    }
    if (param_1 != 'z') {
      return;
    }
  }
  FUN_004155be();
  pcVar6 = (&PTR_DAT_00429098)[param_2[8] != 0];
LAB_00415064:
  FUN_00415071(pcVar6,(int *)param_3,(int *)param_4);
  return;
}



/* 00415071 FUN_00415071 undefined __cdecl FUN_00415071(char * param_1, int * param_2, int * param_3) */

void __cdecl FUN_00415071(char *param_1,int *param_2,int *param_3)

{
  int iVar1;
  
  iVar1 = *param_3;
  for (; (iVar1 != 0 && (*param_1 != '\0')); param_1 = param_1 + 1) {
    *(char *)*param_2 = *param_1;
    *param_2 = *param_2 + 1;
    *param_3 = *param_3 + -1;
    iVar1 = *param_3;
  }
  return;
}



/* 00415098 FUN_00415098 undefined __cdecl FUN_00415098(int param_1, uint param_2, int * param_3, uint * param_4) */

void __cdecl FUN_00415098(int param_1,uint param_2,int *param_3,uint *param_4)

{
  int iVar1;
  undefined4 local_8;
  
  local_8 = 0;
  if (DAT_00469f6c == 0) {
    if (param_2 < *param_4) {
      iVar1 = param_2 - 1;
      if (param_2 != 0) {
        do {
          *(char *)(*param_3 + iVar1) = (char)(param_1 % 10) + '0';
          param_1 = param_1 / 10;
          local_8 = local_8 + 1;
          iVar1 = iVar1 + -1;
        } while (iVar1 != -1);
      }
      *param_3 = *param_3 + local_8;
      *param_4 = *param_4 - local_8;
    }
    else {
      *param_4 = 0;
    }
  }
  else {
    FUN_00415107(param_1,param_3,param_4);
  }
  return;
}



/* 00415107 FUN_00415107 undefined __cdecl FUN_00415107(int param_1, int * param_2, uint * param_3) */

void __cdecl FUN_00415107(int param_1,int *param_2,uint *param_3)

{
  char cVar1;
  char *pcVar2;
  char *pcVar3;
  
  pcVar3 = (char *)*param_2;
  do {
    if (*param_3 < 2) break;
    *pcVar3 = (char)(param_1 % 10) + '0';
    pcVar3 = pcVar3 + 1;
    param_1 = param_1 / 10;
    *param_3 = *param_3 - 1;
  } while (0 < param_1);
  pcVar2 = (char *)*param_2;
  *param_2 = (int)pcVar3;
  pcVar3 = pcVar3 + -1;
  do {
    cVar1 = *pcVar3;
    *pcVar3 = *pcVar2;
    pcVar3 = pcVar3 + -1;
    *pcVar2 = cVar1;
    pcVar2 = pcVar2 + 1;
  } while (pcVar2 < pcVar3);
  return;
}



/* 00415150 FUN_00415150 undefined __cdecl FUN_00415150(byte * param_1, int param_2, byte * param_3, uint * param_4, int param_5) */

void __cdecl FUN_00415150(byte *param_1,int param_2,byte *param_3,uint *param_4,int param_5)

{
  byte bVar1;
  byte *pbVar2;
  uint *puVar3;
  int iVar4;
  byte *pbVar5;
  uint uVar6;
  uint uVar7;
  
  puVar3 = param_4;
  pbVar2 = param_3;
  bVar1 = *param_1;
  do {
    if ((bVar1 == 0) || (*puVar3 == 0)) {
      return;
    }
    DAT_00469f6c = 0;
    bVar1 = *param_1;
    uVar7 = 0;
    pbVar5 = param_1 + 1;
    do {
      param_3 = pbVar5;
      uVar6 = uVar7;
      uVar7 = uVar6 + 1;
      pbVar5 = param_3 + 1;
    } while (*param_3 == bVar1);
    if ((char)bVar1 < 'e') {
      if (bVar1 == 100) {
        if (uVar6 == 0) {
          DAT_00469f6c = 1;
        }
        else if (uVar6 != 1) {
          if (uVar6 == 2) {
            param_4._0_1_ = 'a';
          }
          else {
            if (uVar6 != 3) goto LAB_004151d1;
            param_4._0_1_ = 'A';
          }
          goto LAB_00415446;
        }
        param_4._0_1_ = 'd';
        goto LAB_00415446;
      }
      if (bVar1 != 0x27) {
        if (bVar1 != 0x41) {
          if (bVar1 == 0x48) {
            if (uVar6 == 0) {
              DAT_00469f6c = 1;
            }
            else if (uVar7 != 2) goto LAB_004151d1;
            param_4._0_1_ = 'H';
            goto LAB_00415446;
          }
          if (bVar1 == 0x4d) {
            if (uVar6 == 0) {
              DAT_00469f6c = 1;
            }
            else if (uVar6 != 1) {
              if (uVar6 == 2) {
                param_4._0_1_ = 'b';
              }
              else {
                if (uVar6 != 3) goto LAB_004151d1;
                param_4._0_1_ = 'B';
              }
              goto LAB_00415446;
            }
            param_4._0_1_ = 'm';
            goto LAB_00415446;
          }
          if (bVar1 != 0x61) goto LAB_004151d1;
        }
        iVar4 = __strcmpi((char *)param_1,"am/pm");
        if (iVar4 == 0) {
          param_3 = param_1 + 5;
        }
        else {
          iVar4 = __strcmpi((char *)param_1,"a/p");
          if (iVar4 == 0) {
            param_3 = param_1 + 3;
          }
        }
        param_4._0_1_ = 'p';
        goto LAB_00415446;
      }
      if ((uVar7 & 1) == 0) {
        param_3 = param_1 + uVar7;
      }
      else {
        param_3 = param_1 + uVar7;
        while( true ) {
          bVar1 = *param_3;
          if ((bVar1 == 0) || (*puVar3 == 0)) goto LAB_004151f7;
          if (bVar1 == 0x27) break;
          if (((PTR_DAT_00428e00[(uint)bVar1 * 2 + 1] & 0x80) != 0) && (1 < *puVar3)) {
            **(byte **)pbVar2 = bVar1;
            *(int *)pbVar2 = *(int *)pbVar2 + 1;
            param_3 = param_3 + 1;
            *puVar3 = *puVar3 - 1;
          }
          **(byte **)pbVar2 = *param_3;
          *(int *)pbVar2 = *(int *)pbVar2 + 1;
          param_3 = param_3 + 1;
          *puVar3 = *puVar3 - 1;
        }
        param_3 = param_3 + 1;
      }
    }
    else {
      if (bVar1 == 0x68) {
        if (uVar6 == 0) {
          DAT_00469f6c = 1;
        }
        else if (uVar7 != 2) goto LAB_004151d1;
        param_4._0_1_ = 'I';
      }
      else if (bVar1 == 0x6d) {
        if (uVar6 == 0) {
          DAT_00469f6c = 1;
        }
        else if (uVar7 != 2) goto LAB_004151d1;
        param_4._0_1_ = 'M';
      }
      else if (bVar1 == 0x73) {
        if (uVar6 == 0) {
          DAT_00469f6c = 1;
        }
        else if (uVar7 != 2) goto LAB_004151d1;
        param_4._0_1_ = 'S';
      }
      else {
        if (bVar1 == 0x74) {
          if (*(int *)(param_2 + 8) < 0xc) {
            pbVar5 = *(byte **)(param_5 + 0x98);
          }
          else {
            pbVar5 = *(byte **)(param_5 + 0x9c);
          }
          if ((uVar7 == 1) && (*puVar3 != 0)) {
            if (((PTR_DAT_00428e00[(uint)*pbVar5 * 2 + 1] & 0x80) != 0) && (1 < *puVar3)) {
              **(byte **)pbVar2 = *pbVar5;
              *(int *)pbVar2 = *(int *)pbVar2 + 1;
              pbVar5 = pbVar5 + 1;
              *puVar3 = *puVar3 - 1;
            }
            **(byte **)pbVar2 = *pbVar5;
            *(int *)pbVar2 = *(int *)pbVar2 + 1;
            *puVar3 = *puVar3 - 1;
          }
          else {
            while ((bVar1 = *pbVar5, bVar1 != 0 && (*puVar3 != 0))) {
              if (((PTR_DAT_00428e00[(uint)bVar1 * 2 + 1] & 0x80) != 0) && (1 < *puVar3)) {
                **(byte **)pbVar2 = bVar1;
                *(int *)pbVar2 = *(int *)pbVar2 + 1;
                pbVar5 = pbVar5 + 1;
                *puVar3 = *puVar3 - 1;
              }
              **(byte **)pbVar2 = *pbVar5;
              *(int *)pbVar2 = *(int *)pbVar2 + 1;
              pbVar5 = pbVar5 + 1;
              *puVar3 = *puVar3 - 1;
            }
          }
          goto LAB_004151f7;
        }
        if (bVar1 != 0x79) {
LAB_004151d1:
          if ((PTR_DAT_00428e00[(uint)bVar1 * 2 + 1] & 0x80) != 0) {
            **(byte **)pbVar2 = bVar1;
            *(int *)pbVar2 = *(int *)pbVar2 + 1;
            *puVar3 = *puVar3 - 1;
            param_1 = param_1 + 1;
          }
          **(byte **)pbVar2 = *param_1;
          *(int *)pbVar2 = *(int *)pbVar2 + 1;
          param_3 = param_1 + 1;
          *puVar3 = *puVar3 - 1;
          goto LAB_004151f7;
        }
        if (uVar6 == 1) {
          param_4._0_1_ = 'y';
        }
        else {
          if (uVar6 != 3) goto LAB_004151d1;
          param_4._0_1_ = 'Y';
        }
      }
LAB_00415446:
      FUN_00414c82((char)param_4,(int *)param_2,pbVar2,puVar3,param_5);
    }
LAB_004151f7:
    bVar1 = *param_3;
    param_1 = param_3;
  } while( true );
}



/* 0041545e FUN_0041545e int * __cdecl FUN_0041545e(int * param_1) */

int * __cdecl FUN_0041545e(int *param_1)

{
  bool bVar1;
  int *piVar2;
  undefined3 extraout_var;
  undefined3 extraout_var_00;
  int iVar3;
  
  piVar2 = param_1;
  if (*param_1 < 0) {
    piVar2 = (int *)0x0;
  }
  else {
    FUN_004155be();
    iVar3 = *piVar2;
    if ((iVar3 < 0x3f481) || (0x7ffc0b7e < iVar3)) {
      piVar2 = (int *)FUN_0041a6cc(piVar2);
      bVar1 = FUN_00415831(piVar2);
      iVar3 = *piVar2;
      if (CONCAT31(extraout_var_00,bVar1) != 0) {
        iVar3 = iVar3 - DAT_00429014;
      }
      param_1 = (int *)(iVar3 - DAT_0042900c);
      iVar3 = (int)param_1 % 0x3c;
      *piVar2 = iVar3;
      if (iVar3 < 0) {
        *piVar2 = iVar3 + 0x3c;
        param_1 = param_1 + -0xf;
      }
      param_1 = (int *)((int)param_1 / 0x3c + piVar2[1]);
      iVar3 = (int)param_1 % 0x3c;
      piVar2[1] = iVar3;
      if (iVar3 < 0) {
        piVar2[1] = iVar3 + 0x3c;
        param_1 = param_1 + -0xf;
      }
      param_1 = (int *)((int)param_1 / 0x3c + piVar2[2]);
      iVar3 = (int)param_1 % 0x18;
      piVar2[2] = iVar3;
      if (iVar3 < 0) {
        piVar2[2] = iVar3 + 0x18;
        param_1 = param_1 + -6;
      }
      iVar3 = (int)param_1 / 0x18;
      if (iVar3 < 1) {
        if (-1 < iVar3) {
          return piVar2;
        }
        piVar2[6] = (piVar2[6] + 7 + iVar3) % 7;
        piVar2[3] = piVar2[3] + iVar3;
        if (piVar2[3] < 1) {
          piVar2[5] = piVar2[5] + -1;
          piVar2[3] = piVar2[3] + 0x1f;
          piVar2[7] = 0x16c;
          piVar2[4] = 0xb;
          return piVar2;
        }
      }
      else {
        piVar2[6] = (piVar2[6] + iVar3) % 7;
        piVar2[3] = piVar2[3] + iVar3;
      }
      piVar2[7] = piVar2[7] + iVar3;
    }
    else {
      param_1 = (int *)(iVar3 - DAT_0042900c);
      piVar2 = (int *)FUN_0041a6cc((int *)&param_1);
      if ((DAT_00429010 != 0) && (bVar1 = FUN_00415831(piVar2), CONCAT31(extraout_var,bVar1) != 0))
      {
        param_1 = (int *)((int)param_1 - DAT_00429014);
        piVar2 = (int *)FUN_0041a6cc((int *)&param_1);
        piVar2[8] = 1;
      }
    }
  }
  return piVar2;
}



/* 004155be FUN_004155be undefined __stdcall FUN_004155be(void) */

void FUN_004155be(void)

{
  if (DAT_00468988 == 0) {
    FUN_004155d3();
    DAT_00468988 = DAT_00468988 + 1;
  }
  return;
}



/* 004155d3 FUN_004155d3 undefined __stdcall FUN_004155d3(void) */

void FUN_004155d3(void)

{
  char cVar1;
  char cVar2;
  uint *_Str1;
  DWORD DVar3;
  int iVar4;
  size_t sVar5;
  void *this;
  uint *_Source;
  int local_4;
  
  DAT_004688d0 = 0;
  DAT_00426948 = 0xffffffff;
  DAT_00426938 = 0xffffffff;
  _Str1 = (uint *)FUN_0041a9d4("TZ");
  if (_Str1 == (uint *)0x0) {
    DVar3 = GetTimeZoneInformation((LPTIME_ZONE_INFORMATION)&DAT_004688d8);
    if (DVar3 == 0xffffffff) {
      return;
    }
    DAT_0042900c = (void *)(DAT_004688d8 * 0x3c);
    DAT_004688d0 = 1;
    if (DAT_0046891e != 0) {
      DAT_0042900c = (void *)((int)DAT_0042900c + DAT_0046892c * 0x3c);
    }
    if ((DAT_00468972 == 0) || (DAT_00468980 == 0)) {
      DAT_00429010 = 0;
      DAT_00429014 = 0;
    }
    else {
      DAT_00429010 = 1;
      DAT_00429014 = (DAT_00468980 - DAT_0046892c) * 0x3c;
    }
    iVar4 = WideCharToMultiByte(DAT_00468a1c,0x220,(LPCWSTR)&DAT_004688dc,-1,PTR_DAT_00429098,0x3f,
                                (LPCSTR)0x0,&local_4);
    if ((iVar4 == 0) || (local_4 != 0)) {
      *PTR_DAT_00429098 = 0;
    }
    else {
      PTR_DAT_00429098[0x3f] = 0;
    }
    iVar4 = WideCharToMultiByte(DAT_00468a1c,0x220,(LPCWSTR)&DAT_00468930,-1,PTR_DAT_0042909c,0x3f,
                                (LPCSTR)0x0,&local_4);
    if ((iVar4 != 0) && (local_4 == 0)) {
      PTR_DAT_0042909c[0x3f] = 0;
      return;
    }
  }
  else {
    if ((char)*_Str1 == '\0') {
      return;
    }
    if ((DAT_00468984 != (uint *)0x0) &&
       (iVar4 = _strcmp((char *)_Str1,(char *)DAT_00468984), iVar4 == 0)) {
      return;
    }
    FUN_0041445b((undefined *)DAT_00468984);
    sVar5 = _strlen((char *)_Str1);
    DAT_00468984 = _malloc(sVar5 + 1);
    if (DAT_00468984 == (uint *)0x0) {
      return;
    }
    FUN_0041a4d0(DAT_00468984,_Str1);
    _strncpy(PTR_DAT_00429098,(char *)_Str1,3);
    _Source = (uint *)((int)_Str1 + 3);
    PTR_DAT_00429098[3] = 0;
    cVar1 = *(char *)_Source;
    if (cVar1 == '-') {
      _Source = _Str1 + 1;
    }
    iVar4 = FUN_0041a7c5(this,(byte *)_Source);
    DAT_0042900c = (void *)(iVar4 * 0xe10);
    for (; (cVar2 = (char)*_Source, cVar2 == '+' || (('/' < cVar2 && (cVar2 < ':'))));
        _Source = (uint *)((int)_Source + 1)) {
    }
    if ((char)*_Source == ':') {
      _Source = (uint *)((int)_Source + 1);
      iVar4 = FUN_0041a7c5(DAT_0042900c,(byte *)_Source);
      DAT_0042900c = (void *)((int)DAT_0042900c + iVar4 * 0x3c);
      for (; ('/' < (char)*_Source && ((char)*_Source < ':')); _Source = (uint *)((int)_Source + 1))
      {
      }
      if ((char)*_Source == ':') {
        _Source = (uint *)((int)_Source + 1);
        iVar4 = FUN_0041a7c5(DAT_0042900c,(byte *)_Source);
        DAT_0042900c = (void *)((int)DAT_0042900c + iVar4);
        for (; ('/' < (char)*_Source && ((char)*_Source < ':'));
            _Source = (uint *)((int)_Source + 1)) {
        }
      }
    }
    if (cVar1 == '-') {
      DAT_0042900c = (void *)-(int)DAT_0042900c;
    }
    DAT_00429010 = (int)(char)*_Source;
    if (DAT_00429010 != 0) {
      _strncpy(PTR_DAT_0042909c,(char *)_Source,3);
      PTR_DAT_0042909c[3] = 0;
      return;
    }
  }
  *PTR_DAT_0042909c = 0;
  return;
}



/* 00415831 FUN_00415831 bool __cdecl FUN_00415831(int * param_1) */

bool __cdecl FUN_00415831(int *param_1)

{
  int iVar1;
  int iVar2;
  uint uVar3;
  uint uVar4;
  uint uVar5;
  uint uVar6;
  
  if (DAT_00429010 != 0) {
    uVar5 = param_1[5];
    if ((uVar5 != DAT_00426938) || (uVar5 != DAT_00426948)) {
      if (DAT_004688d0 == 0) {
        FUN_004159dd(1,1,uVar5,4,1,0,0,2,0,0,0);
        FUN_004159dd(0,1,param_1[5],10,5,0,0,2,0,0,0);
      }
      else {
        if (DAT_00468970 != 0) {
          uVar6 = (uint)DAT_00468976;
          uVar3 = 0;
          uVar4 = 0;
        }
        else {
          uVar3 = (uint)DAT_00468974;
          uVar6 = 0;
          uVar4 = (uint)DAT_00468976;
        }
        FUN_004159dd(1,(uint)(DAT_00468970 == 0),uVar5,(uint)DAT_00468972,uVar4,uVar3,uVar6,
                     (uint)DAT_00468978,(uint)DAT_0046897a,(uint)DAT_0046897c,(uint)DAT_0046897e);
        if (DAT_0046891c != 0) {
          uVar6 = (uint)DAT_00468922;
          uVar3 = 0;
          uVar4 = 0;
          uVar5 = param_1[5];
        }
        else {
          uVar3 = (uint)DAT_00468920;
          uVar6 = 0;
          uVar4 = (uint)DAT_00468922;
          uVar5 = param_1[5];
        }
        FUN_004159dd(0,(uint)(DAT_0046891c == 0),uVar5,(uint)DAT_0046891e,uVar4,uVar3,uVar6,
                     (uint)DAT_00468924,(uint)DAT_00468926,(uint)DAT_00468928,(uint)DAT_0046892a);
      }
    }
    iVar1 = param_1[7];
    if (DAT_0042693c < DAT_0042694c) {
      if ((DAT_0042693c <= iVar1) && (iVar1 <= DAT_0042694c)) {
        if ((DAT_0042693c < iVar1) && (iVar1 < DAT_0042694c)) {
          return true;
        }
LAB_004159a9:
        iVar2 = ((param_1[2] * 0x3c + param_1[1]) * 0x3c + *param_1) * 1000;
        if (iVar1 == DAT_0042693c) {
          return DAT_00426940 <= iVar2;
        }
        return iVar2 < DAT_00426950;
      }
    }
    else {
      if (iVar1 < DAT_0042694c) {
        return true;
      }
      if (DAT_0042693c < iVar1) {
        return true;
      }
      if ((iVar1 <= DAT_0042694c) || (DAT_0042693c <= iVar1)) goto LAB_004159a9;
    }
  }
  return false;
}



/* 004159dd FUN_004159dd undefined __cdecl FUN_004159dd(int param_1, int param_2, uint param_3, int param_4, int param_5, int param_6, int param_7, int param_8, int param_9, int param_10, int param_11) */

void __cdecl
FUN_004159dd(int param_1,int param_2,uint param_3,int param_4,int param_5,int param_6,int param_7,
            int param_8,int param_9,int param_10,int param_11)

{
  undefined *puVar1;
  int iVar2;
  
  if (param_2 == 1) {
    if ((param_3 & 3) == 0) {
      puVar1 = (&PTR_DAT_0042909c)[param_4];
    }
    else {
      puVar1 = *(undefined **)(&DAT_004290d0 + param_4 * 4);
    }
    iVar2 = (int)(puVar1 + param_3 * 0x16d + ((int)(param_3 - 1) >> 2) + -0x63da) % 7;
    if (param_6 < iVar2) {
      iVar2 = (param_5 * 7 - iVar2) + param_6 + 1;
    }
    else {
      iVar2 = (param_5 * 7 - iVar2) + param_6 + -6;
    }
    puVar1 = puVar1 + iVar2;
    if (param_5 == 5) {
      if ((param_3 & 3) == 0) {
        iVar2 = *(int *)(&DAT_004290a0 + param_4 * 4);
      }
      else {
        iVar2 = *(int *)(&DAT_004290d4 + param_4 * 4);
      }
      if (iVar2 < (int)puVar1) {
        puVar1 = puVar1 + -7;
      }
    }
  }
  else {
    if ((param_3 & 3) == 0) {
      puVar1 = (&PTR_DAT_0042909c)[param_4];
    }
    else {
      puVar1 = *(undefined **)(&DAT_004290d0 + param_4 * 4);
    }
    puVar1 = puVar1 + param_7;
  }
  if (param_1 == 1) {
    DAT_00426938 = param_3;
    DAT_00426940 = ((param_8 * 0x3c + param_9) * 0x3c + param_10) * 1000 + param_11;
    DAT_0042693c = puVar1;
  }
  else {
    DAT_00426950 = ((param_8 * 0x3c + param_9) * 0x3c + DAT_00429014 + param_10) * 1000 + param_11;
    if (DAT_00426950 < 0) {
      DAT_00426950 = DAT_00426950 + 86400000;
      DAT_0042694c = puVar1 + -1;
    }
    else {
      DAT_0042694c = puVar1;
      if (86399999 < DAT_00426950) {
        DAT_00426950 = DAT_00426950 + -86400000;
        DAT_0042694c = puVar1 + 1;
      }
    }
    DAT_00426948 = param_3;
  }
  return;
}



/* 00415b1d FUN_00415b1d undefined __cdecl FUN_00415b1d(int * param_1) */

void __cdecl FUN_00415b1d(int *param_1)

{
  DWORD DVar1;
  int iVar2;
  _TIME_ZONE_INFORMATION local_d0;
  _SYSTEMTIME local_24;
  _SYSTEMTIME local_14;
  
  GetLocalTime(&local_14);
  GetSystemTime(&local_24);
  if (local_24.wMinute == DAT_004689a0._2_2_) {
    if (local_24.wHour == (WORD)DAT_004689a0) {
      if (local_24.wDay == DAT_0046899c._2_2_) {
        if (local_24.wMonth == DAT_00468998._2_2_) {
          if (local_24.wYear == (WORD)DAT_00468998) goto LAB_00415bc7;
        }
      }
    }
  }
  DVar1 = GetTimeZoneInformation(&local_d0);
  if (DVar1 == 0xffffffff) {
    DAT_00468990 = -1;
  }
  else if (((DVar1 == 2) && (local_d0.DaylightDate.wMonth != 0)) && (local_d0.DaylightBias != 0)) {
    DAT_00468990 = 1;
  }
  else {
    DAT_00468990 = 0;
  }
  DAT_00468998._0_2_ = local_24.wYear;
  DAT_00468998._2_2_ = local_24.wMonth;
  DAT_0046899c._0_2_ = local_24.wDayOfWeek;
  DAT_0046899c._2_2_ = local_24.wDay;
  DAT_004689a0._0_2_ = local_24.wHour;
  DAT_004689a0._2_2_ = local_24.wMinute;
  DAT_004689a4._0_2_ = local_24.wSecond;
  DAT_004689a4._2_2_ = local_24.wMilliseconds;
LAB_00415bc7:
  iVar2 = FUN_0041aa51((uint)local_14.wYear,(uint)local_14.wMonth,(uint)local_14.wDay,
                       (uint)local_14.wHour,(uint)local_14.wMinute,(uint)local_14.wSecond,
                       DAT_00468990);
  if (param_1 != (int *)0x0) {
    *param_1 = iVar2;
  }
  return;
}



/* 00415bf9 FUN_00415bf9 uint __cdecl FUN_00415bf9(char * param_1, uint param_2, uint param_3, int * param_4) */

uint __cdecl FUN_00415bf9(char *param_1,uint param_2,uint param_3,int *param_4)

{
  int *piVar1;
  char *pcVar2;
  int iVar3;
  uint uVar4;
  char *pcVar5;
  char *pcVar6;
  char *pcVar7;
  
  piVar1 = param_4;
  pcVar6 = (char *)(param_2 * param_3);
  if (pcVar6 == (char *)0x0) {
    param_3 = 0;
  }
  else {
    pcVar5 = param_1;
    param_1 = pcVar6;
    if ((*(ushort *)(param_4 + 3) & 0x10c) == 0) {
      param_4 = (int *)0x1000;
    }
    else {
      param_4 = (int *)param_4[6];
    }
    do {
      if (((*(ushort *)(piVar1 + 3) & 0x10c) == 0) ||
         (pcVar2 = (char *)piVar1[1], pcVar2 == (char *)0x0)) {
        if (param_1 < param_4) {
          uVar4 = FUN_00414a2c(piVar1);
          if (uVar4 == 0xffffffff) goto LAB_00415cd5;
          *pcVar5 = (char)uVar4;
          param_4 = (int *)piVar1[6];
          pcVar5 = pcVar5 + 1;
          param_1 = param_1 + -1;
        }
        else {
          pcVar2 = param_1;
          if (param_4 != (int *)0x0) {
            pcVar2 = param_1 + -((uint)param_1 % (uint)param_4);
          }
          iVar3 = FUN_00416125(piVar1[4],pcVar5,pcVar2);
          if (iVar3 == 0) {
            piVar1[3] = piVar1[3] | 0x10;
LAB_00415cd5:
            return (uint)((int)pcVar6 - (int)param_1) / param_2;
          }
          if (iVar3 == -1) {
            piVar1[3] = piVar1[3] | 0x20;
            goto LAB_00415cd5;
          }
          param_1 = param_1 + -iVar3;
          pcVar5 = pcVar5 + iVar3;
        }
      }
      else {
        pcVar7 = param_1;
        if (pcVar2 <= param_1) {
          pcVar7 = pcVar2;
        }
        FUN_00419170((undefined4 *)pcVar5,(undefined4 *)*piVar1,(uint)pcVar7);
        param_1 = param_1 + -(int)pcVar7;
        piVar1[1] = piVar1[1] - (int)pcVar7;
        *piVar1 = (int)(pcVar7 + *piVar1);
        pcVar5 = pcVar5 + (int)pcVar7;
      }
    } while (param_1 != (char *)0x0);
  }
  return param_3;
}



/* 00415ce1 FUN_00415ce1 int * __thiscall FUN_00415ce1(void * this, int * param_1, uint * param_2) */

int * __thiscall FUN_00415ce1(void *this,int *param_1,uint *param_2)

{
  int *piVar1;
  uint *puVar2;
  int iVar3;
  uint *puVar4;
  byte *pbVar5;
  uint *puVar6;
  void *local_8;
  
  local_8 = this;
  if (param_1 == (int *)0x0) {
    piVar1 = _malloc((size_t)param_2);
  }
  else {
    if (param_2 == (uint *)0x0) {
      FUN_0041445b((undefined *)param_1);
    }
    else {
      puVar6 = param_2;
      if (DAT_00468f44 == 3) {
        do {
          if (puVar6 < (uint *)0xffffffe1) {
            puVar2 = (uint *)FUN_00417b3e((int)param_1);
            if (puVar2 == (uint *)0x0) {
LAB_00415dd8:
              if (puVar6 == (uint *)0x0) {
                puVar6 = (uint *)0x1;
              }
              puVar6 = (uint *)((int)puVar6 + 0xfU & 0xfffffff0);
              piVar1 = HeapReAlloc(DAT_00468f40,0,param_1,(SIZE_T)puVar6);
            }
            else {
              if (DAT_00468f3c < puVar6) {
LAB_00415d91:
                if (puVar6 == (uint *)0x0) {
                  puVar6 = (uint *)0x1;
                }
                puVar6 = (uint *)((int)puVar6 + 0xfU & 0xfffffff0);
                piVar1 = HeapAlloc(DAT_00468f40,0,(SIZE_T)puVar6);
                if (piVar1 != (int *)0x0) {
                  puVar4 = (uint *)(param_1[-1] - 1U);
                  if (puVar6 <= (uint *)(param_1[-1] - 1U)) {
                    puVar4 = puVar6;
                  }
                  FUN_00419170(piVar1,param_1,(uint)puVar4);
                  FUN_00417b69(puVar2,(int)param_1);
                }
              }
              else {
                iVar3 = FUN_00418347(puVar2,(int)param_1,(int)puVar6);
                piVar1 = param_1;
                if (iVar3 == 0) {
                  piVar1 = FUN_00417e92(puVar6);
                  if (piVar1 == (int *)0x0) goto LAB_00415d91;
                  puVar2 = (uint *)(param_1[-1] - 1U);
                  if (puVar6 <= (uint *)(param_1[-1] - 1U)) {
                    puVar2 = puVar6;
                  }
                  FUN_00419170(piVar1,param_1,(uint)puVar2);
                  puVar2 = (uint *)FUN_00417b3e((int)param_1);
                  FUN_00417b69(puVar2,(int)param_1);
                }
                if (piVar1 == (int *)0x0) goto LAB_00415d91;
              }
              if (puVar2 == (uint *)0x0) goto LAB_00415dd8;
            }
            if (piVar1 != (int *)0x0) {
              return piVar1;
            }
          }
          if (DAT_004689d4 == 0) {
            return (int *)0x0;
          }
          iVar3 = FUN_0041a4b2(puVar6);
        } while (iVar3 != 0);
      }
      else if (DAT_00468f44 == 2) {
        if (param_2 < (uint *)0xffffffe1) {
          if (param_2 == (uint *)0x0) {
            puVar6 = (uint *)0x10;
          }
          else {
            puVar6 = (uint *)((int)param_2 + 0xfU & 0xfffffff0);
          }
        }
        do {
          if (puVar6 < (uint *)0xffffffe1) {
            pbVar5 = (byte *)FUN_00418899((undefined *)param_1,&local_8,(uint *)&param_2);
            if (pbVar5 == (byte *)0x0) {
              piVar1 = HeapReAlloc(DAT_00468f40,0,param_1,(SIZE_T)puVar6);
            }
            else {
              if (puVar6 < DAT_00428c34) {
                iVar3 = FUN_00418c61((int)local_8,(int *)param_2,pbVar5,(uint)puVar6 >> 4);
                piVar1 = param_1;
                if (iVar3 == 0) {
                  piVar1 = FUN_00418935((uint)puVar6 >> 4);
                  if (piVar1 == (int *)0x0) goto LAB_00415ec6;
                  puVar2 = (uint *)((uint)*pbVar5 << 4);
                  if (puVar6 <= (uint *)((uint)*pbVar5 << 4)) {
                    puVar2 = puVar6;
                  }
                  FUN_00419170(piVar1,param_1,(uint)puVar2);
                  FUN_004188f0((int)local_8,(int)param_2,pbVar5);
                }
                if (piVar1 != (int *)0x0) {
                  return piVar1;
                }
              }
LAB_00415ec6:
              piVar1 = HeapAlloc(DAT_00468f40,0,(SIZE_T)puVar6);
              if (piVar1 == (int *)0x0) goto LAB_00415f1e;
              puVar2 = (uint *)((uint)*pbVar5 << 4);
              if (puVar6 <= (uint *)((uint)*pbVar5 << 4)) {
                puVar2 = puVar6;
              }
              FUN_00419170(piVar1,param_1,(uint)puVar2);
              FUN_004188f0((int)local_8,(int)param_2,pbVar5);
            }
            if (piVar1 != (int *)0x0) {
              return piVar1;
            }
          }
LAB_00415f1e:
          if (DAT_004689d4 == 0) {
            return (int *)0x0;
          }
          iVar3 = FUN_0041a4b2(puVar6);
        } while (iVar3 != 0);
      }
      else {
        do {
          if (puVar6 < (uint *)0xffffffe1) {
            if (puVar6 == (uint *)0x0) {
              puVar6 = (uint *)0x1;
            }
            puVar6 = (uint *)((int)puVar6 + 0xfU & 0xfffffff0);
            piVar1 = HeapReAlloc(DAT_00468f40,0,param_1,(SIZE_T)puVar6);
            if (piVar1 != (int *)0x0) {
              return piVar1;
            }
          }
          if (DAT_004689d4 == 0) {
            return (int *)0x0;
          }
          iVar3 = FUN_0041a4b2(puVar6);
        } while (iVar3 != 0);
      }
    }
    piVar1 = (int *)0x0;
  }
  return piVar1;
}



/* 00415f90 FUN_00415f90 undefined __stdcall FUN_00415f90(void) */

/* WARNING: Unable to track spacebase fully for stack */

void FUN_00415f90(void)

{
  uint in_EAX;
  undefined1 *puVar1;
  undefined4 unaff_retaddr;
  
  puVar1 = &stack0x00000004;
  for (; 0xfff < in_EAX; in_EAX = in_EAX - 0x1000) {
    puVar1 = puVar1 + -0x1000;
  }
  *(undefined4 *)(puVar1 + (-4 - in_EAX)) = unaff_retaddr;
  return;
}



/* 00415fbf __copysign double __cdecl __copysign(double _Number, double _Sign) */

/* Library Function - Single Match
    __copysign
   
   Libraries: Visual Studio 2003 Release, Visual Studio 2019 Release */

double __cdecl __copysign(double _Number,double _Sign)

{
  return (double)CONCAT44((_Sign._4_4_ ^ _Number._4_4_) & 0x7fffffff ^ _Sign._4_4_,_Number._0_4_);
}



/* 00415fe0 FUN_00415fe0 int __cdecl FUN_00415fe0(int param_1, uint param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_00415fe0(int param_1,uint param_2)

{
  int iVar1;
  
  if ((param_2._2_2_ & 0x7ff0) == 0x7ff0) {
    iVar1 = FUN_0041a301(param_1,(uint)(CONCAT26(param_2._2_2_,CONCAT24((undefined2)param_2,param_1)
                                                ) >> 0x20));
    if (iVar1 != 1) {
      if (iVar1 == 2) {
        iVar1 = 4;
      }
      else if (iVar1 == 3) {
        iVar1 = 2;
      }
      else {
        iVar1 = 1;
      }
      return iVar1;
    }
    return 0x200;
  }
  if (((param_2 & 0x7ff00000) == 0) && (((param_2 & 0xfffff) != 0 || (param_1 != 0)))) {
    return (-(uint)((param_2 & 0x80000000) != 0) & 0xffffff90) + 0x80;
  }
  if ((double)CONCAT26(param_2._2_2_,CONCAT24((undefined2)param_2,param_1)) == _DAT_00420a80) {
    return (-(uint)((param_2 & 0x80000000) != 0) & 0xffffffe0) + 0x40;
  }
  return (-(uint)((param_2 & 0x80000000) != 0) & 0xffffff08) + 0x100;
}



/* 00416072 FUN_00416072 undefined4 __cdecl FUN_00416072(uint param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00416072(uint param_1)

{
  int iVar1;
  int iVar2;
  HANDLE hObject;
  BOOL BVar3;
  DWORD DVar4;
  int iVar5;
  
  if (DAT_00468f20 <= param_1) {
    DAT_00468a28 = 0;
    _DAT_00468a24 = 9;
    return 0xffffffff;
  }
  iVar5 = (param_1 & 0x1f) * 8;
  if ((*(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + iVar5) & 1) == 0) {
    _DAT_00468a24 = 9;
    DAT_00468a28 = 0;
    return 0xffffffff;
  }
  iVar1 = FUN_0041ae02(param_1);
  if (iVar1 != -1) {
    if ((param_1 == 1) || (param_1 == 2)) {
      iVar1 = FUN_0041ae02(2);
      iVar2 = FUN_0041ae02(1);
      if (iVar2 == iVar1) goto LAB_004160eb;
    }
    hObject = (HANDLE)FUN_0041ae02(param_1);
    BVar3 = CloseHandle(hObject);
    if (BVar3 == 0) {
      DVar4 = GetLastError();
      goto LAB_004160ed;
    }
  }
LAB_004160eb:
  DVar4 = 0;
LAB_004160ed:
  FUN_0041ad88(param_1);
  *(undefined1 *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + iVar5) = 0;
  if (DVar4 == 0) {
    return 0;
  }
  FUN_0041ac15(DVar4);
  return 0xffffffff;
}



/* 00416125 FUN_00416125 int __cdecl FUN_00416125(uint param_1, char * param_2, char * param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_00416125(uint param_1,char *param_2,char *param_3)

{
  int *piVar1;
  byte *pbVar2;
  char cVar3;
  byte bVar4;
  BOOL BVar5;
  DWORD DVar6;
  int iVar7;
  char *pcVar8;
  DWORD local_10;
  char *local_c;
  char local_5;
  
  if (param_1 < DAT_00468f20) {
    iVar7 = (param_1 & 0x1f) * 8;
    piVar1 = &DAT_00468e20 + ((int)param_1 >> 5);
    bVar4 = *(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar7 + 4);
    if ((bVar4 & 1) != 0) {
      local_c = (char *)0x0;
      if ((param_3 == (char *)0x0) || ((bVar4 & 2) != 0)) {
        return 0;
      }
      pcVar8 = param_2;
      if (((bVar4 & 0x48) != 0) &&
         (cVar3 = *(char *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar7 + 5), cVar3 != '\n')) {
        param_3 = param_3 + -1;
        *param_2 = cVar3;
        pcVar8 = param_2 + 1;
        local_c = (char *)0x1;
        *(undefined1 *)(*piVar1 + 5 + iVar7) = 10;
      }
      BVar5 = ReadFile(*(HANDLE *)(*piVar1 + iVar7),pcVar8,(DWORD)param_3,&local_10,
                       (LPOVERLAPPED)0x0);
      if (BVar5 == 0) {
        DVar6 = GetLastError();
        if (DVar6 == 5) {
          _DAT_00468a24 = 9;
          DAT_00468a28 = 5;
          return -1;
        }
        if (DVar6 != 0x6d) {
          FUN_0041ac15(DVar6);
          return -1;
        }
        return 0;
      }
      bVar4 = *(byte *)(*piVar1 + 4 + iVar7);
      if ((bVar4 & 0x80) == 0) {
        return (int)local_c + local_10;
      }
      if ((local_10 == 0) || (*param_2 != '\n')) {
        bVar4 = bVar4 & 0xfb;
      }
      else {
        bVar4 = bVar4 | 4;
      }
      *(byte *)(*piVar1 + 4 + iVar7) = bVar4;
      param_3 = param_2;
      local_c = param_2 + (int)local_c + local_10;
      pcVar8 = param_2;
      if (param_2 < local_c) {
        do {
          cVar3 = *param_3;
          if (cVar3 == '\x1a') {
            pbVar2 = (byte *)(*piVar1 + 4 + iVar7);
            bVar4 = *pbVar2;
            if ((bVar4 & 0x40) == 0) {
              *pbVar2 = bVar4 | 2;
            }
            break;
          }
          if (cVar3 == '\r') {
            if (param_3 < local_c + -1) {
              if (param_3[1] == '\n') {
                param_3 = param_3 + 2;
                goto LAB_004162bb;
              }
              *pcVar8 = '\r';
              pcVar8 = pcVar8 + 1;
              param_3 = param_3 + 1;
            }
            else {
              param_3 = param_3 + 1;
              BVar5 = ReadFile(*(HANDLE *)(*piVar1 + iVar7),&local_5,1,&local_10,(LPOVERLAPPED)0x0);
              if (((BVar5 == 0) && (DVar6 = GetLastError(), DVar6 != 0)) || (local_10 == 0)) {
LAB_004162d5:
                *pcVar8 = '\r';
LAB_004162d8:
                pcVar8 = pcVar8 + 1;
              }
              else if ((*(byte *)(*piVar1 + 4 + iVar7) & 0x48) == 0) {
                if ((pcVar8 == param_2) && (local_5 == '\n')) {
LAB_004162bb:
                  *pcVar8 = '\n';
                  goto LAB_004162d8;
                }
                FUN_00418d0a(param_1,-1,1);
                if (local_5 != '\n') goto LAB_004162d5;
              }
              else {
                if (local_5 == '\n') goto LAB_004162bb;
                *pcVar8 = '\r';
                pcVar8 = pcVar8 + 1;
                *(char *)(*piVar1 + 5 + iVar7) = local_5;
              }
            }
          }
          else {
            *pcVar8 = cVar3;
            pcVar8 = pcVar8 + 1;
            param_3 = param_3 + 1;
          }
        } while (param_3 < local_c);
      }
      return (int)pcVar8 - (int)param_2;
    }
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return -1;
}



/* 0041631b FUN_0041631b uint __cdecl FUN_0041631b(LPCSTR param_1, uint param_2, uint param_3, uint param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint __cdecl FUN_0041631b(LPCSTR param_1,uint param_2,uint param_3,uint param_4)

{
  byte *pbVar1;
  uint uVar2;
  uint uVar3;
  HANDLE hFile;
  DWORD DVar4;
  int iVar5;
  int iVar6;
  bool bVar7;
  _SECURITY_ATTRIBUTES local_20;
  DWORD local_14;
  DWORD local_10;
  DWORD local_c;
  byte local_5;
  
  bVar7 = (param_2 & 0x80) == 0;
  local_20.nLength = 0xc;
  local_20.lpSecurityDescriptor = (LPVOID)0x0;
  if (bVar7) {
    local_5 = 0;
  }
  else {
    local_5 = 0x10;
  }
  local_20.bInheritHandle = (BOOL)bVar7;
  if (((param_2 & 0x8000) == 0) && (((param_2 & 0x4000) != 0 || (DAT_00468a70 != 0x8000)))) {
    local_5 = local_5 | 0x80;
  }
  uVar2 = param_2 & 3;
  if (uVar2 == 0) {
    local_10 = 0x80000000;
  }
  else if (uVar2 == 1) {
    local_10 = 0x40000000;
  }
  else {
    if (uVar2 != 2) {
      _DAT_00468a24 = 0x16;
      DAT_00468a28 = 0;
      return 0xffffffff;
    }
    local_10 = 0xc0000000;
  }
  if (param_3 == 0x10) {
    local_14 = 0;
  }
  else if (param_3 == 0x20) {
    local_14 = 1;
  }
  else if (param_3 == 0x30) {
    local_14 = 2;
  }
  else {
    if (param_3 != 0x40) {
      _DAT_00468a24 = 0x16;
      DAT_00468a28 = 0;
      return 0xffffffff;
    }
    local_14 = 3;
  }
  uVar2 = param_2 & 0x700;
  if (uVar2 < 0x401) {
    if ((uVar2 == 0x400) || (uVar2 == 0)) {
      local_c = 3;
    }
    else if (uVar2 == 0x100) {
      local_c = 4;
    }
    else {
      if (uVar2 == 0x200) goto LAB_00416439;
      if (uVar2 != 0x300) {
        _DAT_00468a24 = 0x16;
        DAT_00468a28 = 0;
        return 0xffffffff;
      }
      local_c = 2;
    }
  }
  else {
    if (uVar2 != 0x500) {
      if (uVar2 == 0x600) {
LAB_00416439:
        local_c = 5;
        goto LAB_00416449;
      }
      if (uVar2 != 0x700) {
        _DAT_00468a24 = 0x16;
        DAT_00468a28 = 0;
        return 0xffffffff;
      }
    }
    local_c = 1;
  }
LAB_00416449:
  uVar2 = 0x80;
  if (((param_2 & 0x100) != 0) && ((~DAT_00468a2c & param_4 & 0x80) == 0)) {
    uVar2 = 1;
  }
  if ((param_2 & 0x40) != 0) {
    uVar2 = uVar2 | 0x4000000;
    local_10 = CONCAT13(local_10._3_1_,0x10000);
  }
  if ((param_2 & 0x1000) != 0) {
    uVar2 = uVar2 | 0x100;
  }
  if ((param_2 & 0x20) == 0) {
    if ((param_2 & 0x10) != 0) {
      uVar2 = uVar2 | 0x10000000;
    }
  }
  else {
    uVar2 = uVar2 | 0x8000000;
  }
  uVar3 = FUN_0041ac7c();
  if (uVar3 == 0xffffffff) {
    DAT_00468a28 = 0;
    _DAT_00468a24 = 0x18;
  }
  else {
    hFile = CreateFileA(param_1,local_10,local_14,&local_20,local_c,uVar2,(HANDLE)0x0);
    if (hFile != (HANDLE)0xffffffff) {
      DVar4 = GetFileType(hFile);
      if (DVar4 != 0) {
        if (DVar4 == 2) {
          local_5 = local_5 | 0x40;
        }
        else if (DVar4 == 3) {
          local_5 = local_5 | 8;
        }
        FUN_0041ad11(uVar3,hFile);
        iVar6 = (uVar3 & 0x1f) * 8;
        param_1._3_1_ = local_5 & 0x48;
        *(byte *)((&DAT_00468e20)[(int)uVar3 >> 5] + 4 + iVar6) = local_5 | 1;
        if ((((local_5 & 0x48) == 0) && ((local_5 & 0x80) != 0)) && ((param_2 & 2) != 0)) {
          local_14 = FUN_00418d0a(uVar3,-1,2);
          if (local_14 == 0xffffffff) {
            if (DAT_00468a28 != 0x83) {
LAB_004165aa:
              FUN_00416072(uVar3);
              return 0xffffffff;
            }
          }
          else {
            param_3 = param_3 & 0xffffff;
            iVar5 = FUN_00416125(uVar3,(char *)((int)&param_3 + 3),(char *)0x1);
            if ((((iVar5 == 0) && (param_3._3_1_ == '\x1a')) &&
                (iVar5 = FUN_0041ae3f(uVar3,local_14), iVar5 == -1)) ||
               (DVar4 = FUN_00418d0a(uVar3,0,0), DVar4 == 0xffffffff)) goto LAB_004165aa;
          }
        }
        if (param_1._3_1_ != 0) {
          return uVar3;
        }
        if ((param_2 & 8) != 0) {
          pbVar1 = (byte *)((&DAT_00468e20)[(int)uVar3 >> 5] + 4 + iVar6);
          *pbVar1 = *pbVar1 | 0x20;
          return uVar3;
        }
        return uVar3;
      }
      CloseHandle(hFile);
    }
    DVar4 = GetLastError();
    FUN_0041ac15(DVar4);
  }
  return 0xffffffff;
}



/* 004165d4 FUN_004165d4 undefined __cdecl FUN_004165d4(short * param_1, short * param_2) */

void __cdecl FUN_004165d4(short *param_1,short *param_2)

{
  short sVar1;
  
  sVar1 = *param_2;
  *param_1 = sVar1;
  while( true ) {
    param_1 = param_1 + 1;
    param_2 = param_2 + 1;
    if (sVar1 == 0) break;
    sVar1 = *param_2;
    *param_1 = sVar1;
  }
  return;
}



/* 004165f9 FUN_004165f9 undefined4 __cdecl FUN_004165f9(LPCSTR param_1, LPCSTR param_2) */

undefined4 __cdecl FUN_004165f9(LPCSTR param_1,LPCSTR param_2)

{
  BOOL BVar1;
  uint uVar2;
  
  BVar1 = MoveFileA(param_1,param_2);
  if (BVar1 == 0) {
    uVar2 = GetLastError();
  }
  else {
    uVar2 = 0;
  }
  if (uVar2 != 0) {
    FUN_0041ac15(uVar2);
    return 0xffffffff;
  }
  return 0;
}



/* 00416627 entry undefined __stdcall entry(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void entry(void)

{
  DWORD DVar1;
  int iVar2;
  byte *pbVar3;
  uint uVar4;
  HMODULE pHVar5;
  UINT UVar6;
  undefined4 uVar7;
  _STARTUPINFOA local_60;
  undefined1 *local_1c;
  _EXCEPTION_POINTERS *local_18;
  void *pvStack_14;
  undefined1 *puStack_10;
  undefined *puStack_c;
  undefined4 local_8;
  
  local_8 = 0xffffffff;
  puStack_c = &DAT_00420a88;
  puStack_10 = &LAB_0041b694;
  pvStack_14 = ExceptionList;
  local_1c = &stack0xffffff88;
  ExceptionList = &pvStack_14;
  DVar1 = GetVersion();
  _DAT_00468a3c = DVar1 >> 8 & 0xff;
  _DAT_00468a38 = DVar1 & 0xff;
  _DAT_00468a34 = _DAT_00468a38 * 0x100 + _DAT_00468a3c;
  _DAT_00468a30 = DVar1 >> 0x10;
  iVar2 = FUN_00417a99(0);
  if (iVar2 == 0) {
    FUN_00416742(0x1c);
  }
  local_8 = 0;
  FUN_00418da4();
  DAT_00469f64 = GetCommandLineA();
  DAT_004689a8 = FUN_0041b467();
  FUN_0041b21a();
  FUN_0041b161();
  FUN_0041ab13();
  local_60.dwFlags = 0;
  GetStartupInfoA(&local_60);
  pbVar3 = FUN_0041b109();
  if ((local_60.dwFlags & 1) == 0) {
    uVar4 = 10;
  }
  else {
    uVar4 = (uint)local_60.wShowWindow;
  }
  uVar7 = 0;
  pHVar5 = GetModuleHandleA((LPCSTR)0x0);
  UVar6 = FUN_00401000((float)pHVar5,uVar7,pbVar3,uVar4);
  FUN_0041ab40(UVar6);
  FUN_0041af85(local_18->ExceptionRecord->ExceptionCode,local_18);
  return;
}



/* 0041671d __amsg_exit void __cdecl __amsg_exit(int param_1) */

/* Library Function - Single Match
    __amsg_exit
   
   Library: Visual Studio 2003 Release */

void __cdecl __amsg_exit(int param_1)

{
  if (DAT_004689b0 == 1) {
    FUN_0041b76c();
  }
  FUN_0041b7a5(param_1);
  (*(code *)PTR___exit_00426960)(0xff);
  return;
}



/* 00416742 FUN_00416742 undefined __cdecl FUN_00416742(DWORD param_1) */

void __cdecl FUN_00416742(DWORD param_1)

{
  if (DAT_004689b0 == 1) {
    FUN_0041b76c();
  }
  FUN_0041b7a5(param_1);
                    /* WARNING: Subroutine does not return */
  ExitProcess(0xff);
}



/* 00416766 FUN_00416766 undefined4 __cdecl FUN_00416766(undefined4 * param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00416766(undefined4 *param_1)

{
  undefined4 uVar1;
  byte bVar2;
  undefined3 extraout_var;
  int iVar3;
  void *pvVar4;
  
  bVar2 = FUN_00419140(param_1[4]);
  if (CONCAT31(extraout_var,bVar2) == 0) {
    return 0;
  }
  if (param_1 == (undefined4 *)&DAT_00426990) {
    iVar3 = 0;
  }
  else {
    if (param_1 != (undefined4 *)&DAT_004269b0) {
      return 0;
    }
    iVar3 = 1;
  }
  _DAT_004689bc = _DAT_004689bc + 1;
  if ((*(ushort *)(param_1 + 3) & 0x10c) != 0) {
    return 0;
  }
  if ((&DAT_004689b4)[iVar3] == 0) {
    pvVar4 = _malloc(0x1000);
    (&DAT_004689b4)[iVar3] = pvVar4;
    if (pvVar4 == (void *)0x0) {
      param_1[2] = param_1 + 5;
      *param_1 = param_1 + 5;
      param_1[6] = 2;
      param_1[1] = 2;
      goto LAB_004167e2;
    }
  }
  uVar1 = (&DAT_004689b4)[iVar3];
  param_1[6] = 0x1000;
  param_1[2] = uVar1;
  *param_1 = uVar1;
  param_1[1] = 0x1000;
LAB_004167e2:
  *(ushort *)(param_1 + 3) = *(ushort *)(param_1 + 3) | 0x1102;
  return 1;
}



/* 004167f3 FUN_004167f3 undefined __cdecl FUN_004167f3(int param_1, int * param_2) */

void __cdecl FUN_004167f3(int param_1,int *param_2)

{
  if (param_1 == 0) {
    if ((*(byte *)((int)param_2 + 0xd) & 0x10) != 0) {
      FUN_004171b6(param_2);
    }
  }
  else if ((*(byte *)((int)param_2 + 0xd) & 0x10) != 0) {
    FUN_004171b6(param_2);
    *(byte *)((int)param_2 + 0xd) = *(byte *)((int)param_2 + 0xd) & 0xee;
    param_2[6] = 0;
    *param_2 = 0;
    param_2[2] = 0;
    return;
  }
  return;
}



/* 00416830 FUN_00416830 int __cdecl FUN_00416830(int * param_1, byte * param_2, undefined4 * param_3) */

int __cdecl FUN_00416830(int *param_1,byte *param_2,undefined4 *param_3)

{
  byte *pbVar1;
  uint uVar2;
  WCHAR *pWVar3;
  undefined4 uVar4;
  short *psVar5;
  int *piVar6;
  int iVar7;
  byte bVar8;
  int iVar9;
  WCHAR *pWVar10;
  undefined1 *puVar11;
  undefined8 uVar12;
  WCHAR local_250 [255];
  undefined1 local_51;
  undefined4 local_50;
  undefined4 local_4c;
  CHAR local_48 [4];
  undefined4 local_44;
  int local_40;
  int local_3c;
  int local_38;
  WCHAR *local_34;
  int local_30;
  int local_2c;
  int local_28;
  undefined8 local_24;
  char local_1a;
  char local_19;
  int local_18;
  undefined1 *local_14;
  WCHAR *local_10;
  int local_c;
  uint local_8;
  
  local_40 = 0;
  local_14 = (undefined1 *)0x0;
  bVar8 = *param_2;
  local_18 = 0;
  local_34 = (WCHAR *)0x0;
  pbVar1 = param_2;
  do {
    if ((bVar8 == 0) || (param_2 = pbVar1 + 1, local_18 < 0)) {
      return local_18;
    }
    if (((char)bVar8 < ' ') || ('x' < (char)bVar8)) {
      uVar2 = 0;
    }
    else {
      uVar2 = (byte)(&DAT_00420a74)[(char)bVar8] & 0xf;
    }
    local_40 = (int)(char)(&DAT_00420a94)[uVar2 * 8 + local_40] >> 4;
    switch(local_40) {
    case 0:
switchD_004168ac_caseD_0:
      local_30 = 0;
      if ((PTR_DAT_00428e00[(uint)bVar8 * 2 + 1] & 0x80) != 0) {
        FUN_00416fce((int)(char)bVar8,param_1,&local_18);
        bVar8 = *param_2;
        param_2 = pbVar1 + 2;
      }
      FUN_00416fce((int)(char)bVar8,param_1,&local_18);
      break;
    case 1:
      local_c = -1;
      local_44 = 0;
      local_3c = 0;
      local_2c = 0;
      local_28 = 0;
      local_8 = 0;
      local_30 = 0;
      break;
    case 2:
      if (bVar8 == 0x20) {
        local_8 = local_8 | 2;
      }
      else if (bVar8 == 0x23) {
        local_8 = local_8 | 0x80;
      }
      else if (bVar8 == 0x2b) {
        local_8 = local_8 | 1;
      }
      else if (bVar8 == 0x2d) {
        local_8 = local_8 | 4;
      }
      else if (bVar8 == 0x30) {
        local_8 = local_8 | 8;
      }
      break;
    case 3:
      if (bVar8 == 0x2a) {
        local_2c = FUN_0041706c((int *)&param_3);
        if (local_2c < 0) {
          local_8 = local_8 | 4;
          local_2c = -local_2c;
        }
      }
      else {
        local_2c = (char)bVar8 + -0x30 + local_2c * 10;
      }
      break;
    case 4:
      local_c = 0;
      break;
    case 5:
      if (bVar8 == 0x2a) {
        local_c = FUN_0041706c((int *)&param_3);
        if (local_c < 0) {
          local_c = -1;
        }
      }
      else {
        local_c = (char)bVar8 + -0x30 + local_c * 10;
      }
      break;
    case 6:
      if (bVar8 == 0x49) {
        if ((*param_2 != 0x36) || (pbVar1[2] != 0x34)) {
          local_40 = 0;
          goto switchD_004168ac_caseD_0;
        }
        param_2 = pbVar1 + 3;
        local_8 = local_8 | 0x8000;
      }
      else if (bVar8 == 0x68) {
        local_8 = local_8 | 0x20;
      }
      else if (bVar8 == 0x6c) {
        local_8 = local_8 | 0x10;
      }
      else if (bVar8 == 0x77) {
        local_8 = local_8 | 0x800;
      }
      break;
    case 7:
      pWVar10 = local_10;
      if ((char)bVar8 < 'h') {
        if ((char)bVar8 < 'e') {
          if ((char)bVar8 < 'Y') {
            if (bVar8 != 0x58) {
              if (bVar8 == 0x43) {
                if ((local_8 & 0x830) == 0) {
                  local_8 = local_8 | 0x800;
                }
                goto LAB_00416b01;
              }
              if ((bVar8 != 0x45) && (bVar8 != 0x47)) {
                if (bVar8 == 0x53) {
                  if ((local_8 & 0x830) == 0) {
                    local_8 = local_8 | 0x800;
                  }
                  goto LAB_00416a71;
                }
                goto LAB_00416e84;
              }
              local_44 = 1;
              bVar8 = bVar8 + 0x20;
              goto LAB_00416ad3;
            }
LAB_00416ce0:
            local_38 = 7;
LAB_00416ce7:
            local_14 = (undefined1 *)0x10;
            if ((local_8 & 0x80) != 0) {
              local_1a = '0';
              local_19 = (char)local_38 + 'Q';
              local_28 = 2;
            }
            goto LAB_00416d50;
          }
          if (bVar8 == 0x5a) {
            psVar5 = (short *)FUN_0041706c((int *)&param_3);
            if ((psVar5 == (short *)0x0) ||
               (pWVar10 = *(WCHAR **)(psVar5 + 2), pWVar10 == (WCHAR *)0x0)) {
              local_10 = (WCHAR *)PTR_DAT_00426968;
              pWVar10 = (WCHAR *)PTR_DAT_00426968;
              goto LAB_00416c61;
            }
            if ((local_8 & 0x800) == 0) {
              local_30 = 0;
              local_14 = (undefined1 *)(int)*psVar5;
            }
            else {
              local_30 = 1;
              local_14 = (undefined1 *)((uint)(int)*psVar5 >> 1);
            }
          }
          else if (bVar8 == 99) {
LAB_00416b01:
            if ((local_8 & 0x810) == 0) {
              uVar4 = FUN_0041706c((int *)&param_3);
              local_250[0]._0_1_ = (undefined1)uVar4;
              local_14 = (undefined1 *)0x1;
            }
            else {
              uVar4 = FUN_00417089((int *)&param_3);
              local_14 = (undefined1 *)FUN_0041b8f8((LPSTR)local_250,(WCHAR)uVar4);
              if ((int)local_14 < 0) {
                local_3c = 1;
              }
            }
            pWVar10 = local_250;
          }
          else if (bVar8 == 100) goto LAB_00416d45;
        }
        else {
LAB_00416ad3:
          local_8 = local_8 | 0x40;
          pWVar10 = local_250;
          pWVar3 = local_250;
          if (local_c < 0) {
            local_c = 6;
          }
          else if (local_c == 0) {
            if (bVar8 == 0x67) {
              local_c = 1;
            }
          }
          else {
            if (0x200 < local_c) {
              local_c = 0x200;
            }
            if ((0xa3 < local_c) &&
               (local_10 = local_250, local_34 = _malloc(local_c + 0x15d), pWVar10 = local_34,
               pWVar3 = local_34, local_34 == (WCHAR *)0x0)) {
              local_c = 0xa3;
              pWVar10 = local_250;
              pWVar3 = local_10;
            }
          }
          local_10 = pWVar3;
          local_50 = *param_3;
          local_4c = param_3[1];
          param_3 = param_3 + 2;
          (*(code *)PTR_FUN_00426bf0)(&local_50,pWVar10,(int)(char)bVar8,local_c,local_44);
          uVar2 = local_8 & 0x80;
          if ((uVar2 != 0) && (local_c == 0)) {
            (*(code *)PTR_FUN_00426bfc)(pWVar10);
          }
          if ((bVar8 == 0x67) && (uVar2 == 0)) {
            (*(code *)PTR_FUN_00426bf4)(pWVar10);
          }
          if ((char)*pWVar10 == '-') {
            local_8 = local_8 | 0x100;
            pWVar10 = (WCHAR *)((int)pWVar10 + 1);
            local_10 = pWVar10;
          }
LAB_00416c61:
          local_14 = (undefined1 *)_strlen((char *)pWVar10);
          pWVar10 = local_10;
        }
LAB_00416e84:
        local_10 = pWVar10;
        uVar2 = local_8;
        if (local_3c == 0) {
          if ((local_8 & 0x40) != 0) {
            if ((local_8 & 0x100) == 0) {
              if ((local_8 & 1) == 0) {
                if ((local_8 & 2) == 0) goto LAB_00416ebc;
                local_1a = ' ';
              }
              else {
                local_1a = '+';
              }
            }
            else {
              local_1a = '-';
            }
            local_28 = 1;
          }
LAB_00416ebc:
          iVar9 = (local_2c - local_28) - (int)local_14;
          if ((local_8 & 0xc) == 0) {
            FUN_00417003(0x20,iVar9,param_1,&local_18);
          }
          FUN_00417034(&local_1a,local_28,param_1,&local_18);
          if (((uVar2 & 8) != 0) && ((uVar2 & 4) == 0)) {
            FUN_00417003(0x30,iVar9,param_1,&local_18);
          }
          if ((local_30 == 0) || (puVar11 = local_14, pWVar10 = local_10, (int)local_14 < 1)) {
            FUN_00417034((char *)local_10,(int)local_14,param_1,&local_18);
          }
          else {
            do {
              puVar11 = puVar11 + -1;
              iVar7 = FUN_0041b8f8(local_48,*pWVar10);
              if (iVar7 < 1) break;
              FUN_00417034(local_48,iVar7,param_1,&local_18);
              pWVar10 = pWVar10 + 1;
            } while (puVar11 != (undefined1 *)0x0);
          }
          if ((local_8 & 4) != 0) {
            FUN_00417003(0x20,iVar9,param_1,&local_18);
          }
        }
      }
      else {
        if (bVar8 == 0x69) {
LAB_00416d45:
          local_8 = local_8 | 0x40;
LAB_00416d49:
          local_14 = (undefined1 *)0xa;
LAB_00416d50:
          if ((local_8 & 0x8000) == 0) {
            if ((local_8 & 0x20) == 0) {
              if ((local_8 & 0x40) == 0) {
                uVar2 = FUN_0041706c((int *)&param_3);
                local_24 = (ulonglong)uVar2;
                goto LAB_00416da3;
              }
              uVar2 = FUN_0041706c((int *)&param_3);
            }
            else if ((local_8 & 0x40) == 0) {
              uVar2 = FUN_0041706c((int *)&param_3);
              uVar2 = uVar2 & 0xffff;
            }
            else {
              uVar4 = FUN_0041706c((int *)&param_3);
              uVar2 = (uint)(short)uVar4;
            }
            local_24 = (ulonglong)(int)uVar2;
          }
          else {
            local_24 = FUN_00417079((int *)&param_3);
          }
LAB_00416da3:
          iVar9 = (int)(local_24 >> 0x20);
          if ((((local_8 & 0x40) != 0) && (iVar9 == 0 || (longlong)local_24 < 0)) &&
             ((longlong)local_24 < 0)) {
            local_8 = local_8 | 0x100;
            local_24 = CONCAT44(-(iVar9 + (uint)((int)local_24 != 0)),-(int)local_24);
          }
          if ((local_8 & 0x8000) == 0) {
            local_24 = local_24 & 0xffffffff;
          }
          if (local_c < 0) {
            local_c = 1;
          }
          else {
            local_8 = local_8 & 0xfffffff7;
            if (0x200 < local_c) {
              local_c = 0x200;
            }
          }
          if ((uint)local_24 == 0 && local_24._4_4_ == 0) {
            local_28 = 0;
          }
          local_10 = (WCHAR *)&local_51;
          while( true ) {
            puVar11 = local_14;
            iVar9 = local_c + -1;
            if ((local_c < 1) && ((uint)local_24 == 0 && local_24._4_4_ == 0)) break;
            uVar2 = (int)local_14 >> 0x1f;
            local_c = iVar9;
            uVar12 = __aullrem((uint)local_24,local_24._4_4_,(uint)local_14,uVar2);
            iVar9 = (int)uVar12 + 0x30;
            local_24 = __aulldiv((uint)local_24,local_24._4_4_,(uint)puVar11,uVar2);
            if (0x39 < iVar9) {
              iVar9 = iVar9 + local_38;
            }
            pWVar10 = (WCHAR *)((int)local_10 + -1);
            *(char *)local_10 = (char)iVar9;
            local_10 = pWVar10;
          }
          iVar7 = -(int)local_10;
          local_14 = &local_51 + iVar7;
          pWVar10 = (WCHAR *)((int)local_10 + 1);
          local_c = iVar9;
          if (((local_8 & 0x200) != 0) &&
             ((*(char *)pWVar10 != '0' || (local_14 == (undefined1 *)0x0)))) {
            *(char *)local_10 = '0';
            local_14 = (undefined1 *)((int)&local_50 + iVar7);
            pWVar10 = local_10;
          }
          goto LAB_00416e84;
        }
        if (bVar8 != 0x6e) {
          if (bVar8 == 0x6f) {
            local_14 = (undefined1 *)0x8;
            if ((local_8 & 0x80) != 0) {
              local_8 = local_8 | 0x200;
            }
            goto LAB_00416d50;
          }
          if (bVar8 == 0x70) {
            local_c = 8;
            goto LAB_00416ce0;
          }
          if (bVar8 == 0x73) {
LAB_00416a71:
            iVar9 = 0x7fffffff;
            if (local_c != -1) {
              iVar9 = local_c;
            }
            pWVar3 = (WCHAR *)FUN_0041706c((int *)&param_3);
            if ((local_8 & 0x810) == 0) {
              pWVar10 = pWVar3;
              if (pWVar3 == (WCHAR *)0x0) {
                pWVar3 = (WCHAR *)PTR_DAT_00426968;
                pWVar10 = (WCHAR *)PTR_DAT_00426968;
              }
              for (; (iVar9 != 0 && ((char)*pWVar3 != '\0')); pWVar3 = (WCHAR *)((int)pWVar3 + 1)) {
                iVar9 = iVar9 + -1;
              }
              local_14 = (undefined1 *)((int)pWVar3 - (int)pWVar10);
            }
            else {
              if (pWVar3 == (WCHAR *)0x0) {
                pWVar3 = (WCHAR *)PTR_DAT_0042696c;
              }
              local_30 = 1;
              for (pWVar10 = pWVar3; (iVar9 != 0 && (*pWVar10 != L'\0')); pWVar10 = pWVar10 + 1) {
                iVar9 = iVar9 + -1;
              }
              local_14 = (undefined1 *)((int)pWVar10 - (int)pWVar3 >> 1);
              pWVar10 = pWVar3;
            }
            goto LAB_00416e84;
          }
          if (bVar8 != 0x75) {
            if (bVar8 != 0x78) goto LAB_00416e84;
            local_38 = 0x27;
            goto LAB_00416ce7;
          }
          goto LAB_00416d49;
        }
        piVar6 = (int *)FUN_0041706c((int *)&param_3);
        if ((local_8 & 0x20) == 0) {
          *piVar6 = local_18;
        }
        else {
          *(undefined2 *)piVar6 = (undefined2)local_18;
        }
        local_3c = 1;
      }
      if (local_34 != (WCHAR *)0x0) {
        FUN_0041445b((undefined *)local_34);
        local_34 = (WCHAR *)0x0;
      }
    }
    bVar8 = *param_2;
    pbVar1 = param_2;
  } while( true );
}



/* 00416fce FUN_00416fce undefined __cdecl FUN_00416fce(uint param_1, int * param_2, int * param_3) */

void __cdecl FUN_00416fce(uint param_1,int *param_2,int *param_3)

{
  int *piVar1;
  uint uVar2;
  
  piVar1 = param_2 + 1;
  *piVar1 = *piVar1 + -1;
  if (*piVar1 < 0) {
    uVar2 = FUN_004144c4(param_1,param_2);
  }
  else {
    *(undefined1 *)*param_2 = (undefined1)param_1;
    *param_2 = *param_2 + 1;
    uVar2 = param_1 & 0xff;
  }
  if (uVar2 == 0xffffffff) {
    *param_3 = -1;
    return;
  }
  *param_3 = *param_3 + 1;
  return;
}



/* 00417003 FUN_00417003 undefined __cdecl FUN_00417003(uint param_1, int param_2, int * param_3, int * param_4) */

void __cdecl FUN_00417003(uint param_1,int param_2,int *param_3,int *param_4)

{
  do {
    if (param_2 < 1) {
      return;
    }
    param_2 = param_2 + -1;
    FUN_00416fce(param_1,param_3,param_4);
  } while (*param_4 != -1);
  return;
}



/* 00417034 FUN_00417034 undefined __cdecl FUN_00417034(char * param_1, int param_2, int * param_3, int * param_4) */

void __cdecl FUN_00417034(char *param_1,int param_2,int *param_3,int *param_4)

{
  char cVar1;
  
  do {
    if (param_2 < 1) {
      return;
    }
    param_2 = param_2 + -1;
    cVar1 = *param_1;
    param_1 = param_1 + 1;
    FUN_00416fce((int)cVar1,param_3,param_4);
  } while (*param_4 != -1);
  return;
}



/* 0041706c FUN_0041706c undefined4 __cdecl FUN_0041706c(int * param_1) */

undefined4 __cdecl FUN_0041706c(int *param_1)

{
  *param_1 = *param_1 + 4;
  return *(undefined4 *)(*param_1 + -4);
}



/* 00417079 FUN_00417079 undefined8 __cdecl FUN_00417079(int * param_1) */

undefined8 __cdecl FUN_00417079(int *param_1)

{
  *param_1 = *param_1 + 8;
  return *(undefined8 *)(*param_1 + -8);
}



/* 00417089 FUN_00417089 undefined4 __cdecl FUN_00417089(int * param_1) */

undefined4 __cdecl FUN_00417089(int *param_1)

{
  *param_1 = *param_1 + 4;
  return CONCAT22((short)((uint)*param_1 >> 0x10),*(undefined2 *)(*param_1 + -4));
}



/* 00417150 __freebuf void __cdecl __freebuf(FILE * _File) */

/* Library Function - Single Match
    __freebuf
   
   Library: Visual Studio 2003 Release */

void __cdecl __freebuf(FILE *_File)

{
  if (((_File->_flag & 0x83U) != 0) && ((_File->_flag & 8U) != 0)) {
    FUN_0041445b(_File->_base);
    *(ushort *)&_File->_flag = (ushort)_File->_flag & 0xfbf7;
    _File->_ptr = (char *)0x0;
    _File->_base = (char *)0x0;
    _File->_cnt = 0;
  }
  return;
}



/* 0041717b FUN_0041717b int __cdecl FUN_0041717b(int * param_1) */

int __cdecl FUN_0041717b(int *param_1)

{
  int iVar1;
  
  if (param_1 == (int *)0x0) {
    iVar1 = flsall(0);
    return iVar1;
  }
  iVar1 = FUN_004171b6(param_1);
  if (iVar1 != 0) {
    return -1;
  }
  if ((*(byte *)((int)param_1 + 0xd) & 0x40) != 0) {
    iVar1 = FUN_0041bb4e(param_1[4]);
    return -(uint)(iVar1 != 0);
  }
  return 0;
}



/* 004171b6 FUN_004171b6 undefined4 __cdecl FUN_004171b6(int * param_1) */

undefined4 __cdecl FUN_004171b6(int *param_1)

{
  uint uVar1;
  undefined4 uVar2;
  uint uVar3;
  
  uVar2 = 0;
  if ((((byte)param_1[3] & 3) == 2) && ((param_1[3] & 0x108U) != 0)) {
    uVar3 = *param_1 - param_1[2];
    if (0 < (int)uVar3) {
      uVar1 = FUN_00418f4f(param_1[4],(char *)param_1[2],uVar3);
      if (uVar1 == uVar3) {
        if ((param_1[3] & 0x80U) != 0) {
          param_1[3] = param_1[3] & 0xfffffffd;
        }
      }
      else {
        param_1[3] = param_1[3] | 0x20;
        uVar2 = 0xffffffff;
      }
    }
  }
  param_1[1] = 0;
  *param_1 = param_1[2];
  return uVar2;
}



/* 0041721b flsall int __cdecl flsall(int param_1) */

/* Library Function - Single Match
    _flsall
   
   Library: Visual Studio 2003 Release */

int __cdecl flsall(int param_1)

{
  int *piVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  
  iVar4 = 0;
  iVar3 = 0;
  iVar5 = 0;
  if (0 < DAT_00469f60) {
    do {
      piVar1 = *(int **)(DAT_00468f48 + iVar4 * 4);
      if ((piVar1 != (int *)0x0) && ((piVar1[3] & 0x83U) != 0)) {
        if (param_1 == 1) {
          iVar2 = FUN_0041717b(piVar1);
          if (iVar2 != -1) {
            iVar3 = iVar3 + 1;
          }
        }
        else if ((param_1 == 0) && ((piVar1[3] & 2U) != 0)) {
          iVar2 = FUN_0041717b(piVar1);
          if (iVar2 == -1) {
            iVar5 = -1;
          }
        }
      }
      iVar4 = iVar4 + 1;
    } while (iVar4 < DAT_00469f60);
  }
  if (param_1 != 1) {
    iVar3 = iVar5;
  }
  return iVar3;
}



/* 00417288 FUN_00417288 undefined4 * __cdecl FUN_00417288(LPCSTR param_1, char * param_2, uint param_3, undefined4 * param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 * __cdecl FUN_00417288(LPCSTR param_1,char *param_2,uint param_3,undefined4 *param_4)

{
  char cVar1;
  bool bVar2;
  bool bVar3;
  bool bVar4;
  uint uVar5;
  uint uVar6;
  
  bVar4 = false;
  bVar3 = false;
  cVar1 = *param_2;
  if (cVar1 == 'a') {
    uVar5 = 0x109;
  }
  else {
    if (cVar1 == 'r') {
      uVar5 = 0;
      uVar6 = DAT_00468b84 | 1;
      goto LAB_004172c9;
    }
    if (cVar1 != 'w') {
      return (undefined4 *)0x0;
    }
    uVar5 = 0x301;
  }
  uVar6 = DAT_00468b84 | 2;
LAB_004172c9:
  bVar2 = true;
LAB_004172cc:
  cVar1 = param_2[1];
  param_2 = param_2 + 1;
  if ((cVar1 == '\0') || (!bVar2)) {
    uVar5 = FUN_0041631b(param_1,uVar5,param_3,0x1a4);
    if ((int)uVar5 < 0) {
      return (undefined4 *)0x0;
    }
    _DAT_004689bc = _DAT_004689bc + 1;
    param_4[3] = uVar6;
    param_4[1] = 0;
    *param_4 = 0;
    param_4[2] = 0;
    param_4[7] = 0;
    param_4[4] = uVar5;
    return param_4;
  }
  if (cVar1 < 'U') {
    if (cVar1 == 'T') {
      if ((uVar5 & 0x1000) == 0) {
        uVar5 = uVar5 | 0x1000;
        goto LAB_004172cc;
      }
    }
    else if (cVar1 == '+') {
      if ((uVar5 & 2) == 0) {
        uVar5 = uVar5 & 0xfffffffe | 2;
        uVar6 = uVar6 & 0xfffffffc | 0x80;
        goto LAB_004172cc;
      }
    }
    else if (cVar1 == 'D') {
      if ((uVar5 & 0x40) == 0) {
        uVar5 = uVar5 | 0x40;
        goto LAB_004172cc;
      }
    }
    else if (cVar1 == 'R') {
      if (!bVar3) {
        bVar3 = true;
        uVar5 = uVar5 | 0x10;
        goto LAB_004172cc;
      }
    }
    else if ((cVar1 == 'S') && (!bVar3)) {
      bVar3 = true;
      uVar5 = uVar5 | 0x20;
      goto LAB_004172cc;
    }
  }
  else {
    if (cVar1 == 'b') {
      if ((uVar5 & 0xc000) != 0) goto LAB_004173ac;
      uVar5 = uVar5 | 0x8000;
      goto LAB_004172cc;
    }
    if (cVar1 == 'c') {
      if (!bVar4) {
        bVar4 = true;
        uVar6 = uVar6 | 0x4000;
        goto LAB_004172cc;
      }
    }
    else {
      if (cVar1 != 'n') {
        if ((cVar1 != 't') || ((uVar5 & 0xc000) != 0)) goto LAB_004173ac;
        uVar5 = uVar5 | 0x4000;
        goto LAB_004172cc;
      }
      if (!bVar4) {
        bVar4 = true;
        uVar6 = uVar6 & 0xffffbfff;
        goto LAB_004172cc;
      }
    }
  }
LAB_004173ac:
  bVar2 = false;
  goto LAB_004172cc;
}



/* 004173f8 FUN_004173f8 undefined4 * __stdcall FUN_004173f8(void) */

undefined4 * FUN_004173f8(void)

{
  int iVar1;
  void *pvVar2;
  undefined4 *puVar3;
  int *piVar4;
  
  iVar1 = 0;
  piVar4 = DAT_00468f48;
  if (0 < DAT_00469f60) {
    do {
      if (*piVar4 == 0) {
        pvVar2 = _malloc(0x20);
        DAT_00468f48[iVar1] = (int)pvVar2;
        puVar3 = (undefined4 *)DAT_00468f48[iVar1];
        if (puVar3 == (undefined4 *)0x0) {
          return (undefined4 *)0x0;
        }
LAB_00417453:
        if (puVar3 == (undefined4 *)0x0) {
          return (undefined4 *)0x0;
        }
        puVar3[4] = 0xffffffff;
        puVar3[1] = 0;
        puVar3[3] = 0;
        puVar3[2] = 0;
        *puVar3 = 0;
        puVar3[7] = 0;
        return puVar3;
      }
      if ((*(byte *)(*piVar4 + 0xc) & 0x83) == 0) {
        puVar3 = (undefined4 *)DAT_00468f48[iVar1];
        goto LAB_00417453;
      }
      iVar1 = iVar1 + 1;
      piVar4 = piVar4 + 1;
    } while (iVar1 < DAT_00469f60);
  }
  return (undefined4 *)0x0;
}



/* 00417470 FUN_00417470 undefined __fastcall FUN_00417470(void * param_1) */

void __fastcall FUN_00417470(void *param_1)

{
  FUN_0041bbda(param_1,0x10000,0x30000);
  return;
}



/* 00417482 FUN_00417482 undefined4 __stdcall FUN_00417482(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_00417482(void)

{
  if (_DAT_00420940 < _DAT_00420b08 - (_DAT_00420b08 / _DAT_00420b10) * _DAT_00420b10) {
    return 1;
  }
  return 0;
}



/* 004174c0 FUN_004174c0 undefined __stdcall FUN_004174c0(void) */

void FUN_004174c0(void)

{
  HMODULE hModule;
  FARPROC pFVar1;
  
  hModule = GetModuleHandleA("KERNEL32");
  if (hModule != (HMODULE)0x0) {
    pFVar1 = GetProcAddress(hModule,"IsProcessorFeaturePresent");
    if (pFVar1 != (FARPROC)0x0) {
      (*pFVar1)(0);
      return;
    }
  }
  FUN_00417482();
  return;
}



/* 004174e9 FUN_004174e9 undefined __thiscall FUN_004174e9(void * this, char * param_1) */

void __thiscall FUN_004174e9(void *this,char *param_1)

{
  char cVar1;
  char cVar2;
  undefined *this_00;
  uint uVar3;
  undefined *puVar4;
  
  this_00 = (undefined *)(int)*param_1;
  uVar3 = FUN_0041bd80(this,(uint)this_00);
  if (uVar3 != 0x65) {
    do {
      param_1 = param_1 + 1;
      if (DAT_004293a0 < 2) {
        uVar3 = (byte)PTR_DAT_00428e00[*param_1 * 2] & 4;
        this_00 = PTR_DAT_00428e00;
      }
      else {
        puVar4 = (undefined *)0x4;
        uVar3 = FUN_0041bd0b(this_00,(int)*param_1,4);
        this_00 = puVar4;
      }
    } while (uVar3 != 0);
  }
  cVar2 = *param_1;
  *param_1 = DAT_004293a4;
  do {
    param_1 = param_1 + 1;
    cVar1 = *param_1;
    *param_1 = cVar2;
    cVar2 = cVar1;
  } while (*param_1 != '\0');
  return;
}



/* 004175a9 __fassign void __cdecl __fassign(int flag, char * argument, char * number) */

/* Library Function - Single Match
    __fassign
   
   Library: Visual Studio 2003 Release */

void __cdecl __fassign(int flag,char *argument,char *number)

{
  void *in_ECX;
  void *local_c;
  void *local_8;
  
  if (flag != 0) {
    local_c = in_ECX;
    local_8 = in_ECX;
    FUN_0041c1dd(in_ECX,(uint *)&local_c,(byte *)number);
    *(void **)argument = local_c;
    *(void **)(argument + 4) = local_8;
    return;
  }
  FUN_0041c20a(in_ECX,(uint *)&number,(byte *)number);
  *(char **)argument = number;
  return;
}



/* 004175e7 FUN_004175e7 undefined1 * __cdecl FUN_004175e7(undefined4 param_1, undefined1 * param_2, int param_3, int param_4) */

undefined1 * __cdecl FUN_004175e7(undefined4 param_1,undefined1 *param_2,int param_3,int param_4)

{
  int *piVar1;
  undefined1 *puVar2;
  undefined1 *puVar3;
  uint *puVar4;
  int iVar5;
  
  piVar1 = DAT_004689c0;
  if (DAT_004689c4 == '\0') {
    piVar1 = (int *)FUN_0041c2ae();
    FUN_0041c237(param_2 + (uint)(0 < param_3) + (uint)(*piVar1 == 0x2d),param_3 + 1,(int)piVar1);
  }
  else {
    FUN_004178ff(param_2 + (*DAT_004689c0 == 0x2d),(uint)(0 < param_3));
  }
  puVar2 = param_2;
  if (*piVar1 == 0x2d) {
    *param_2 = 0x2d;
    puVar2 = param_2 + 1;
  }
  puVar3 = puVar2;
  if (0 < param_3) {
    puVar3 = puVar2 + 1;
    *puVar2 = puVar2[1];
    *puVar3 = DAT_004293a4;
  }
  puVar4 = FUN_0041a4d0((uint *)(puVar3 + param_3 + (uint)(DAT_004689c4 == '\0')),(uint *)"e+000");
  if (param_4 != 0) {
    *(undefined1 *)puVar4 = 0x45;
  }
  if (*(char *)piVar1[3] != '0') {
    iVar5 = piVar1[1] + -1;
    if (iVar5 < 0) {
      iVar5 = -iVar5;
      *(undefined1 *)((int)puVar4 + 1) = 0x2d;
    }
    if (99 < iVar5) {
      *(char *)((int)puVar4 + 2) = *(char *)((int)puVar4 + 2) + (char)(iVar5 / 100);
      iVar5 = iVar5 % 100;
    }
    if (9 < iVar5) {
      *(char *)((int)puVar4 + 3) = *(char *)((int)puVar4 + 3) + (char)(iVar5 / 10);
      iVar5 = iVar5 % 10;
    }
    *(char *)(puVar4 + 1) = (char)puVar4[1] + (char)iVar5;
  }
  return param_2;
}



/* 004176eb FUN_004176eb char * __cdecl FUN_004176eb(undefined4 param_1, char * param_2, size_t param_3) */

char * __cdecl FUN_004176eb(undefined4 param_1,char *param_2,size_t param_3)

{
  int *piVar1;
  int iVar2;
  char *pcVar3;
  
  piVar1 = DAT_004689c0;
  if (DAT_004689c4 == '\0') {
    piVar1 = (int *)FUN_0041c2ae();
    FUN_0041c237(param_2 + (*piVar1 == 0x2d),piVar1[1] + param_3,(int)piVar1);
  }
  else if (DAT_004689c8 == param_3) {
    iVar2 = (*DAT_004689c0 == 0x2d) + DAT_004689c8;
    param_2[iVar2] = '0';
    (param_2 + iVar2)[1] = '\0';
  }
  pcVar3 = param_2;
  if (*piVar1 == 0x2d) {
    *param_2 = '-';
    pcVar3 = param_2 + 1;
  }
  if (piVar1[1] < 1) {
    FUN_004178ff(pcVar3,1);
    *pcVar3 = '0';
    pcVar3 = pcVar3 + 1;
  }
  else {
    pcVar3 = pcVar3 + piVar1[1];
  }
  if (0 < (int)param_3) {
    FUN_004178ff(pcVar3,1);
    *pcVar3 = DAT_004293a4;
    iVar2 = piVar1[1];
    if (iVar2 < 0) {
      if ((DAT_004689c4 != '\0') || (-iVar2 <= (int)param_3)) {
        param_3 = -iVar2;
      }
      FUN_004178ff(pcVar3 + 1,param_3);
      _memset(pcVar3 + 1,0x30,param_3);
    }
  }
  return param_2;
}



/* 004177c9 FUN_004177c9 undefined __cdecl FUN_004177c9(undefined4 param_1, char * param_2, size_t param_3, int param_4) */

void __cdecl FUN_004177c9(undefined4 param_1,char *param_2,size_t param_3,int param_4)

{
  int iVar1;
  char *pcVar2;
  char *pcVar3;
  
  DAT_004689c0 = (int *)FUN_0041c2ae();
  DAT_004689c8 = DAT_004689c0[1] + -1;
  iVar1 = *DAT_004689c0;
  FUN_0041c237(param_2 + (iVar1 == 0x2d),param_3,(int)DAT_004689c0);
  DAT_004689cc = DAT_004689c8 < DAT_004689c0[1] + -1;
  DAT_004689c8 = DAT_004689c0[1] + -1;
  if ((DAT_004689c8 < -4) || ((int)param_3 <= DAT_004689c8)) {
    FUN_00417864(param_1,param_2,param_3,param_4);
  }
  else {
    pcVar2 = param_2 + (iVar1 == 0x2d);
    if ((bool)DAT_004689cc) {
      do {
        pcVar3 = pcVar2;
        pcVar2 = pcVar3 + 1;
      } while (*pcVar3 != '\0');
      pcVar3[-1] = '\0';
    }
    FUN_0041788b(param_1,param_2,param_3);
  }
  return;
}



/* 00417864 FUN_00417864 undefined __cdecl FUN_00417864(undefined4 param_1, undefined1 * param_2, int param_3, int param_4) */

void __cdecl FUN_00417864(undefined4 param_1,undefined1 *param_2,int param_3,int param_4)

{
  DAT_004689c4 = 1;
  FUN_004175e7(param_1,param_2,param_3,param_4);
  DAT_004689c4 = 0;
  return;
}



/* 0041788b FUN_0041788b undefined __cdecl FUN_0041788b(undefined4 param_1, char * param_2, size_t param_3) */

void __cdecl FUN_0041788b(undefined4 param_1,char *param_2,size_t param_3)

{
  DAT_004689c4 = 1;
  FUN_004176eb(param_1,param_2,param_3);
  DAT_004689c4 = 0;
  return;
}



/* 004178ae __cfltcvt errno_t __cdecl __cfltcvt(double * arg, char * buffer, size_t sizeInBytes, int format, int precision, int caps) */

/* Library Function - Single Match
    __cfltcvt
   
   Library: Visual Studio 2003 Release */

errno_t __cdecl
__cfltcvt(double *arg,char *buffer,size_t sizeInBytes,int format,int precision,int caps)

{
  char *pcVar1;
  undefined1 *puVar2;
  
  if ((sizeInBytes == 0x65) || (sizeInBytes == 0x45)) {
    puVar2 = FUN_004175e7(arg,buffer,format,precision);
  }
  else {
    if (sizeInBytes == 0x66) {
      pcVar1 = FUN_004176eb(arg,buffer,format);
      return (errno_t)pcVar1;
    }
    puVar2 = (undefined1 *)FUN_004177c9(arg,buffer,format,precision);
  }
  return (errno_t)puVar2;
}



/* 004178ff FUN_004178ff undefined __cdecl FUN_004178ff(char * param_1, int param_2) */

void __cdecl FUN_004178ff(char *param_1,int param_2)

{
  size_t sVar1;
  
  if (param_2 != 0) {
    sVar1 = _strlen(param_1);
    FUN_0041c430((undefined4 *)(param_1 + param_2),(undefined4 *)param_1,sVar1 + 1);
  }
  return;
}



/* 00417924 FUN_00417924 undefined __cdecl FUN_00417924(undefined4 * param_1) */

void __cdecl FUN_00417924(undefined4 *param_1)

{
  int iVar1;
  HMODULE pHVar2;
  
  *param_1 = 0;
  pHVar2 = GetModuleHandleA((LPCSTR)0x0);
  if (((short)pHVar2->unused == 0x5a4d) && (iVar1 = pHVar2[0xf].unused, iVar1 != 0)) {
    *(undefined1 *)param_1 = *(undefined1 *)((int)&pHVar2[6].unused + iVar1 + 2);
    *(undefined1 *)((int)param_1 + 1) = *(undefined1 *)((int)&pHVar2[6].unused + iVar1 + 3);
  }
  return;
}



/* 00417951 FUN_00417951 int __stdcall FUN_00417951(void) */

int FUN_00417951(void)

{
  char cVar1;
  byte bVar2;
  BOOL BVar3;
  DWORD DVar4;
  int iVar5;
  byte *pbVar6;
  char *pcVar7;
  byte *this;
  byte unaff_BL;
  char local_1230 [4240];
  char local_1a0 [260];
  DWORD local_9c;
  uint local_98;
  DWORD local_8c;
  CHAR aCStackY_18 [4];
  
  FUN_00415f90();
  local_9c = 0x94;
  BVar3 = GetVersionExA((LPOSVERSIONINFOA)&local_9c);
  if (((BVar3 == 0) || (local_8c != 2)) || (local_98 < 5)) {
    aCStackY_18[0] = -0x55;
    aCStackY_18[1] = 'y';
    aCStackY_18[2] = 'A';
    aCStackY_18[3] = '\0';
    DVar4 = GetEnvironmentVariableA("__MSVCRT_HEAP_SELECT",local_1230,0x1090);
    if (DVar4 != 0) {
      pcVar7 = local_1230;
      while (local_1230[0] != '\0') {
        cVar1 = *pcVar7;
        if (('`' < cVar1) && (cVar1 < '{')) {
          *pcVar7 = cVar1 + -0x20;
        }
        pcVar7 = pcVar7 + 1;
        local_1230[0] = *pcVar7;
      }
      aCStackY_18[0] = -0x17;
      aCStackY_18[1] = 'y';
      aCStackY_18[2] = 'A';
      aCStackY_18[3] = '\0';
      iVar5 = _strncmp("__GLOBAL_HEAP_SELECTED",local_1230,0x16);
      if (iVar5 == 0) {
        pcVar7 = local_1230;
      }
      else {
        builtin_memcpy(aCStackY_18,"\vzA",4);
        GetModuleFileNameA((HMODULE)0x0,local_1a0,0x104);
        pcVar7 = local_1a0;
        while (local_1a0[0] != '\0') {
          cVar1 = *pcVar7;
          if (('`' < cVar1) && (cVar1 < '{')) {
            *pcVar7 = cVar1 + -0x20;
          }
          pcVar7 = pcVar7 + 1;
          local_1a0[0] = *pcVar7;
        }
        pcVar7 = _strstr(local_1230,local_1a0);
      }
      if ((pcVar7 != (char *)0x0) && (pcVar7 = _strchr(pcVar7,0x2c), pcVar7 != (char *)0x0)) {
        pbVar6 = (byte *)(pcVar7 + 1);
        bVar2 = *pbVar6;
        this = pbVar6;
        while (bVar2 != 0) {
          if (*this == 0x3b) {
            *this = 0;
          }
          else {
            this = this + 1;
          }
          bVar2 = *this;
        }
        builtin_memcpy(aCStackY_18,"qzA",4);
        iVar5 = FUN_0041c76e(this,pbVar6,(int *)0x0,(void *)0xa);
        if (iVar5 == 2) {
          return 2;
        }
        if (iVar5 == 3) {
          return 3;
        }
        if (iVar5 == 1) {
          return 1;
        }
      }
    }
    FUN_00417924((undefined4 *)&stack0xfffffff8);
    iVar5 = 3 - (uint)(unaff_BL < 6);
  }
  else {
    iVar5 = 1;
  }
  return iVar5;
}



/* 00417a99 FUN_00417a99 undefined4 __cdecl FUN_00417a99(int param_1) */

undefined4 __cdecl FUN_00417a99(int param_1)

{
  undefined **ppuVar1;
  
  DAT_00468f40 = HeapCreate((uint)(param_1 == 0),0x1000,0);
  if (DAT_00468f40 != (HANDLE)0x0) {
    DAT_00468f44 = FUN_00417951();
    if (DAT_00468f44 == 3) {
      ppuVar1 = (undefined **)FUN_00417af6(0x3f8);
    }
    else {
      if (DAT_00468f44 != 2) {
        return 1;
      }
      ppuVar1 = FUN_0041863d();
    }
    if (ppuVar1 != (undefined **)0x0) {
      return 1;
    }
    HeapDestroy(DAT_00468f40);
  }
  return 0;
}



/* 00417af6 FUN_00417af6 undefined4 __cdecl FUN_00417af6(undefined4 param_1) */

undefined4 __cdecl FUN_00417af6(undefined4 param_1)

{
  DAT_00468f38 = HeapAlloc(DAT_00468f40,0,0x140);
  if (DAT_00468f38 == (LPVOID)0x0) {
    return 0;
  }
  DAT_00468f30 = 0;
  DAT_00468f34 = 0;
  DAT_00468f2c = DAT_00468f38;
  DAT_00468f3c = param_1;
  DAT_00468f24 = 0x10;
  return 1;
}



/* 00417b3e FUN_00417b3e uint __cdecl FUN_00417b3e(int param_1) */

uint __cdecl FUN_00417b3e(int param_1)

{
  uint uVar1;
  
  uVar1 = DAT_00468f38;
  while( true ) {
    if (DAT_00468f38 + DAT_00468f34 * 0x14 <= uVar1) {
      return 0;
    }
    if ((uint)(param_1 - *(int *)(uVar1 + 0xc)) < 0x100000) break;
    uVar1 = uVar1 + 0x14;
  }
  return uVar1;
}



/* 00417b69 FUN_00417b69 undefined __cdecl FUN_00417b69(uint * param_1, int param_2) */

void __cdecl FUN_00417b69(uint *param_1,int param_2)

{
  char *pcVar1;
  uint *puVar2;
  int *piVar3;
  char cVar4;
  uint uVar5;
  uint uVar6;
  uint uVar7;
  byte bVar8;
  uint uVar9;
  uint *puVar10;
  uint *puVar11;
  uint *puVar12;
  uint uVar13;
  uint uVar14;
  uint local_8;
  
  uVar5 = param_1[4];
  puVar12 = (uint *)(param_2 + -4);
  uVar14 = param_2 - param_1[3] >> 0xf;
  piVar3 = (int *)(uVar14 * 0x204 + 0x144 + uVar5);
  uVar13 = *puVar12;
  local_8 = uVar13 - 1;
  if ((local_8 & 1) == 0) {
    uVar6 = *(uint *)(local_8 + (int)puVar12);
    uVar7 = *(uint *)(param_2 + -8);
    if ((uVar6 & 1) == 0) {
      uVar9 = ((int)uVar6 >> 4) - 1;
      if (0x3f < uVar9) {
        uVar9 = 0x3f;
      }
      if (*(int *)((int)puVar12 + uVar13 + 3) == *(int *)((int)puVar12 + uVar13 + 7)) {
        if (uVar9 < 0x20) {
          pcVar1 = (char *)(uVar9 + 4 + uVar5);
          uVar9 = ~(0x80000000U >> ((byte)uVar9 & 0x1f));
          puVar10 = (uint *)(uVar5 + 0x44 + uVar14 * 4);
          *puVar10 = *puVar10 & uVar9;
          *pcVar1 = *pcVar1 + -1;
          if (*pcVar1 == '\0') {
            *param_1 = *param_1 & uVar9;
          }
        }
        else {
          pcVar1 = (char *)(uVar9 + 4 + uVar5);
          uVar9 = ~(0x80000000U >> ((byte)uVar9 - 0x20 & 0x1f));
          puVar10 = (uint *)(uVar5 + 0xc4 + uVar14 * 4);
          *puVar10 = *puVar10 & uVar9;
          *pcVar1 = *pcVar1 + -1;
          if (*pcVar1 == '\0') {
            param_1[1] = param_1[1] & uVar9;
          }
        }
      }
      local_8 = local_8 + uVar6;
      *(undefined4 *)(*(int *)((int)puVar12 + uVar13 + 7) + 4) =
           *(undefined4 *)((int)puVar12 + uVar13 + 3);
      *(undefined4 *)(*(int *)((int)puVar12 + uVar13 + 3) + 8) =
           *(undefined4 *)((int)puVar12 + uVar13 + 7);
    }
    puVar10 = (uint *)(((int)local_8 >> 4) - 1);
    if ((uint *)0x3f < puVar10) {
      puVar10 = (uint *)0x3f;
    }
    puVar11 = param_1;
    if ((uVar7 & 1) == 0) {
      puVar12 = (uint *)((int)puVar12 - uVar7);
      puVar11 = (uint *)(((int)uVar7 >> 4) - 1);
      if ((uint *)0x3f < puVar11) {
        puVar11 = (uint *)0x3f;
      }
      local_8 = local_8 + uVar7;
      puVar10 = (uint *)(((int)local_8 >> 4) - 1);
      if ((uint *)0x3f < puVar10) {
        puVar10 = (uint *)0x3f;
      }
      if (puVar11 != puVar10) {
        if (puVar12[1] == puVar12[2]) {
          if (puVar11 < (uint *)0x20) {
            uVar13 = ~(0x80000000U >> ((byte)puVar11 & 0x1f));
            puVar2 = (uint *)(uVar5 + 0x44 + uVar14 * 4);
            *puVar2 = *puVar2 & uVar13;
            pcVar1 = (char *)((int)puVar11 + uVar5 + 4);
            *pcVar1 = *pcVar1 + -1;
            if (*pcVar1 == '\0') {
              *param_1 = *param_1 & uVar13;
            }
          }
          else {
            uVar13 = ~(0x80000000U >> ((byte)puVar11 - 0x20 & 0x1f));
            puVar2 = (uint *)(uVar5 + 0xc4 + uVar14 * 4);
            *puVar2 = *puVar2 & uVar13;
            pcVar1 = (char *)((int)puVar11 + uVar5 + 4);
            *pcVar1 = *pcVar1 + -1;
            if (*pcVar1 == '\0') {
              param_1[1] = param_1[1] & uVar13;
            }
          }
        }
        *(uint *)(puVar12[2] + 4) = puVar12[1];
        *(uint *)(puVar12[1] + 8) = puVar12[2];
      }
    }
    if (((uVar7 & 1) != 0) || (puVar11 != puVar10)) {
      puVar12[1] = piVar3[(int)puVar10 * 2 + 1];
      puVar12[2] = (uint)(piVar3 + (int)puVar10 * 2);
      (piVar3 + (int)puVar10 * 2)[1] = (int)puVar12;
      *(uint **)(puVar12[1] + 8) = puVar12;
      if (puVar12[1] == puVar12[2]) {
        cVar4 = *(char *)((int)puVar10 + uVar5 + 4);
        *(char *)((int)puVar10 + uVar5 + 4) = cVar4 + '\x01';
        bVar8 = (byte)puVar10;
        if (puVar10 < (uint *)0x20) {
          if (cVar4 == '\0') {
            *param_1 = *param_1 | 0x80000000U >> (bVar8 & 0x1f);
          }
          puVar10 = (uint *)(uVar5 + 0x44 + uVar14 * 4);
          *puVar10 = *puVar10 | 0x80000000U >> (bVar8 & 0x1f);
        }
        else {
          if (cVar4 == '\0') {
            param_1[1] = param_1[1] | 0x80000000U >> (bVar8 - 0x20 & 0x1f);
          }
          puVar10 = (uint *)(uVar5 + 0xc4 + uVar14 * 4);
          *puVar10 = *puVar10 | 0x80000000U >> (bVar8 - 0x20 & 0x1f);
        }
      }
    }
    *puVar12 = local_8;
    *(uint *)((local_8 - 4) + (int)puVar12) = local_8;
    *piVar3 = *piVar3 + -1;
    if (*piVar3 == 0) {
      if (DAT_00468f30 != (uint *)0x0) {
        VirtualFree((LPVOID)(DAT_00468f28 * 0x8000 + DAT_00468f30[3]),0x8000,0x4000);
        DAT_00468f30[2] = DAT_00468f30[2] | 0x80000000U >> ((byte)DAT_00468f28 & 0x1f);
        *(undefined4 *)(DAT_00468f30[4] + 0xc4 + DAT_00468f28 * 4) = 0;
        *(char *)(DAT_00468f30[4] + 0x43) = *(char *)(DAT_00468f30[4] + 0x43) + -1;
        if (*(char *)(DAT_00468f30[4] + 0x43) == '\0') {
          DAT_00468f30[1] = DAT_00468f30[1] & 0xfffffffe;
        }
        if (DAT_00468f30[2] == 0xffffffff) {
          VirtualFree((LPVOID)DAT_00468f30[3],0,0x8000);
          HeapFree(DAT_00468f40,0,(LPVOID)DAT_00468f30[4]);
          FUN_0041c430(DAT_00468f30,DAT_00468f30 + 5,
                       (DAT_00468f34 * 0x14 - (int)DAT_00468f30) + -0x14 + DAT_00468f38);
          DAT_00468f34 = DAT_00468f34 + -1;
          if (DAT_00468f30 < param_1) {
            param_1 = param_1 + -5;
          }
          DAT_00468f2c = DAT_00468f38;
        }
      }
      DAT_00468f30 = param_1;
      DAT_00468f28 = uVar14;
    }
  }
  return;
}



/* 00417e92 FUN_00417e92 int * __cdecl FUN_00417e92(uint * param_1) */

int * __cdecl FUN_00417e92(uint *param_1)

{
  char *pcVar1;
  int *piVar2;
  char cVar3;
  int *piVar4;
  byte bVar5;
  uint uVar6;
  int iVar7;
  uint *puVar8;
  int iVar9;
  int *piVar10;
  uint *puVar11;
  uint *puVar12;
  uint uVar13;
  int iVar14;
  uint local_10;
  uint local_c;
  int local_8;
  
  puVar8 = DAT_00468f38 + DAT_00468f34 * 5;
  uVar6 = (int)param_1 + 0x17U & 0xfffffff0;
  iVar7 = ((int)((int)param_1 + 0x17U) >> 4) + -1;
  bVar5 = (byte)iVar7;
  param_1 = DAT_00468f2c;
  if (iVar7 < 0x20) {
    local_10 = 0xffffffff >> (bVar5 & 0x1f);
    local_c = 0xffffffff;
  }
  else {
    local_c = 0xffffffff >> (bVar5 - 0x20 & 0x1f);
    local_10 = 0;
  }
  for (; (param_1 < puVar8 && ((param_1[1] & local_c) == 0 && (*param_1 & local_10) == 0));
      param_1 = param_1 + 5) {
  }
  puVar11 = DAT_00468f38;
  if (param_1 == puVar8) {
    for (; (puVar11 < DAT_00468f2c && ((puVar11[1] & local_c) == 0 && (*puVar11 & local_10) == 0));
        puVar11 = puVar11 + 5) {
    }
    param_1 = puVar11;
    if (puVar11 == DAT_00468f2c) {
      for (; (puVar11 < puVar8 && (puVar11[2] == 0)); puVar11 = puVar11 + 5) {
      }
      puVar12 = DAT_00468f38;
      param_1 = puVar11;
      if (puVar11 == puVar8) {
        for (; (puVar12 < DAT_00468f2c && (puVar12[2] == 0)); puVar12 = puVar12 + 5) {
        }
        param_1 = puVar12;
        if ((puVar12 == DAT_00468f2c) && (param_1 = FUN_0041819b(), param_1 == (uint *)0x0)) {
          return (int *)0x0;
        }
      }
      iVar7 = FUN_0041824c((int)param_1);
      *(int *)param_1[4] = iVar7;
      if (*(int *)param_1[4] == -1) {
        return (int *)0x0;
      }
    }
  }
  piVar4 = (int *)param_1[4];
  local_8 = *piVar4;
  if ((local_8 == -1) ||
     ((piVar4[local_8 + 0x31] & local_c) == 0 && (piVar4[local_8 + 0x11] & local_10) == 0)) {
    local_8 = 0;
    puVar8 = (uint *)(piVar4 + 0x11);
    if ((piVar4[0x31] & local_c) == 0 && (piVar4[0x11] & local_10) == 0) {
      do {
        puVar11 = puVar8 + 0x21;
        local_8 = local_8 + 1;
        puVar8 = puVar8 + 1;
      } while ((*puVar11 & local_c) == 0 && (local_10 & *puVar8) == 0);
    }
  }
  iVar7 = 0;
  piVar2 = piVar4 + local_8 * 0x81 + 0x51;
  local_10 = piVar4[local_8 + 0x11] & local_10;
  if (local_10 == 0) {
    local_10 = piVar4[local_8 + 0x31] & local_c;
    iVar7 = 0x20;
  }
  for (; -1 < (int)local_10; local_10 = local_10 << 1) {
    iVar7 = iVar7 + 1;
  }
  piVar10 = (int *)piVar2[iVar7 * 2 + 1];
  iVar9 = *piVar10 - uVar6;
  iVar14 = (iVar9 >> 4) + -1;
  if (0x3f < iVar14) {
    iVar14 = 0x3f;
  }
  DAT_00468f2c = param_1;
  if (iVar14 != iVar7) {
    if (piVar10[1] == piVar10[2]) {
      if (iVar7 < 0x20) {
        pcVar1 = (char *)((int)piVar4 + iVar7 + 4);
        uVar13 = ~(0x80000000U >> ((byte)iVar7 & 0x1f));
        piVar4[local_8 + 0x11] = uVar13 & piVar4[local_8 + 0x11];
        *pcVar1 = *pcVar1 + -1;
        if (*pcVar1 == '\0') {
          *param_1 = *param_1 & uVar13;
        }
      }
      else {
        pcVar1 = (char *)((int)piVar4 + iVar7 + 4);
        uVar13 = ~(0x80000000U >> ((byte)iVar7 - 0x20 & 0x1f));
        piVar4[local_8 + 0x31] = piVar4[local_8 + 0x31] & uVar13;
        *pcVar1 = *pcVar1 + -1;
        if (*pcVar1 == '\0') {
          param_1[1] = param_1[1] & uVar13;
        }
      }
    }
    *(int *)(piVar10[2] + 4) = piVar10[1];
    *(int *)(piVar10[1] + 8) = piVar10[2];
    if (iVar9 == 0) goto LAB_00418158;
    piVar10[1] = piVar2[iVar14 * 2 + 1];
    piVar10[2] = (int)(piVar2 + iVar14 * 2);
    (piVar2 + iVar14 * 2)[1] = (int)piVar10;
    *(int **)(piVar10[1] + 8) = piVar10;
    if (piVar10[1] == piVar10[2]) {
      cVar3 = *(char *)(iVar14 + 4 + (int)piVar4);
      bVar5 = (byte)iVar14;
      if (iVar14 < 0x20) {
        *(char *)(iVar14 + 4 + (int)piVar4) = cVar3 + '\x01';
        if (cVar3 == '\0') {
          *param_1 = *param_1 | 0x80000000U >> (bVar5 & 0x1f);
        }
        piVar4[local_8 + 0x11] = piVar4[local_8 + 0x11] | 0x80000000U >> (bVar5 & 0x1f);
      }
      else {
        *(char *)(iVar14 + 4 + (int)piVar4) = cVar3 + '\x01';
        if (cVar3 == '\0') {
          param_1[1] = param_1[1] | 0x80000000U >> (bVar5 - 0x20 & 0x1f);
        }
        piVar4[local_8 + 0x31] = piVar4[local_8 + 0x31] | 0x80000000U >> (bVar5 - 0x20 & 0x1f);
      }
    }
  }
  if (iVar9 != 0) {
    *piVar10 = iVar9;
    *(int *)(iVar9 + -4 + (int)piVar10) = iVar9;
  }
LAB_00418158:
  piVar10 = (int *)((int)piVar10 + iVar9);
  *piVar10 = uVar6 + 1;
  *(uint *)((int)piVar10 + (uVar6 - 4)) = uVar6 + 1;
  iVar7 = *piVar2;
  *piVar2 = iVar7 + 1;
  if (((iVar7 == 0) && (param_1 == DAT_00468f30)) && (local_8 == DAT_00468f28)) {
    DAT_00468f30 = (uint *)0x0;
  }
  *piVar4 = local_8;
  return piVar10 + 1;
}



/* 0041819b FUN_0041819b undefined4 * __stdcall FUN_0041819b(void) */

undefined4 * FUN_0041819b(void)

{
  undefined4 *puVar1;
  LPVOID pvVar2;
  
  if (DAT_00468f34 == DAT_00468f24) {
    pvVar2 = HeapReAlloc(DAT_00468f40,0,DAT_00468f38,(DAT_00468f24 * 5 + 0x50) * 4);
    if (pvVar2 == (LPVOID)0x0) {
      return (undefined4 *)0x0;
    }
    DAT_00468f24 = DAT_00468f24 + 0x10;
    DAT_00468f38 = pvVar2;
  }
  puVar1 = (undefined4 *)((int)DAT_00468f38 + DAT_00468f34 * 0x14);
  pvVar2 = HeapAlloc(DAT_00468f40,8,0x41c4);
  puVar1[4] = pvVar2;
  if (pvVar2 != (LPVOID)0x0) {
    pvVar2 = VirtualAlloc((LPVOID)0x0,0x100000,0x2000,4);
    puVar1[3] = pvVar2;
    if (pvVar2 != (LPVOID)0x0) {
      puVar1[2] = 0xffffffff;
      *puVar1 = 0;
      puVar1[1] = 0;
      DAT_00468f34 = DAT_00468f34 + 1;
      *(undefined4 *)puVar1[4] = 0xffffffff;
      return puVar1;
    }
    HeapFree(DAT_00468f40,0,(LPVOID)puVar1[4]);
  }
  return (undefined4 *)0x0;
}



/* 0041824c FUN_0041824c int __cdecl FUN_0041824c(int param_1) */

int __cdecl FUN_0041824c(int param_1)

{
  int *piVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  LPVOID pvVar6;
  int *piVar7;
  int iVar8;
  int iVar9;
  int *lpAddress;
  
  iVar3 = *(int *)(param_1 + 0x10);
  iVar9 = 0;
  for (iVar4 = *(int *)(param_1 + 8); -1 < iVar4; iVar4 = iVar4 << 1) {
    iVar9 = iVar9 + 1;
  }
  iVar8 = 0x3f;
  iVar4 = iVar9 * 0x204 + 0x144 + iVar3;
  iVar5 = iVar4;
  do {
    *(int *)(iVar5 + 8) = iVar5;
    *(int *)(iVar5 + 4) = iVar5;
    iVar5 = iVar5 + 8;
    iVar8 = iVar8 + -1;
  } while (iVar8 != 0);
  lpAddress = (int *)(iVar9 * 0x8000 + *(int *)(param_1 + 0xc));
  pvVar6 = VirtualAlloc(lpAddress,0x8000,0x1000,4);
  if (pvVar6 == (LPVOID)0x0) {
    iVar9 = -1;
  }
  else {
    if (lpAddress <= lpAddress + 0x1c00) {
      piVar7 = lpAddress + 4;
      do {
        piVar7[-2] = -1;
        piVar7[0x3fb] = -1;
        piVar7[-1] = 0xff0;
        *piVar7 = (int)(piVar7 + 0x3ff);
        piVar7[1] = (int)(piVar7 + -0x401);
        piVar7[0x3fa] = 0xff0;
        piVar1 = piVar7 + 0x3fc;
        piVar7 = piVar7 + 0x400;
      } while (piVar1 <= lpAddress + 0x1c00);
    }
    *(int **)(iVar4 + 0x1fc) = lpAddress + 3;
    lpAddress[5] = iVar4 + 0x1f8;
    *(int **)(iVar4 + 0x200) = lpAddress + 0x1c03;
    lpAddress[0x1c04] = iVar4 + 0x1f8;
    *(undefined4 *)(iVar3 + 0x44 + iVar9 * 4) = 0;
    *(undefined4 *)(iVar3 + 0xc4 + iVar9 * 4) = 1;
    cVar2 = *(char *)(iVar3 + 0x43);
    *(char *)(iVar3 + 0x43) = cVar2 + '\x01';
    if (cVar2 == '\0') {
      *(uint *)(param_1 + 4) = *(uint *)(param_1 + 4) | 1;
    }
    *(uint *)(param_1 + 8) = *(uint *)(param_1 + 8) & ~(0x80000000U >> ((byte)iVar9 & 0x1f));
  }
  return iVar9;
}



/* 00418347 FUN_00418347 undefined4 __cdecl FUN_00418347(uint * param_1, int param_2, int param_3) */

undefined4 __cdecl FUN_00418347(uint *param_1,int param_2,int param_3)

{
  char *pcVar1;
  int *piVar2;
  int iVar3;
  char cVar4;
  uint uVar5;
  int iVar6;
  uint *puVar7;
  byte bVar8;
  int iVar9;
  uint uVar10;
  uint uVar11;
  uint uVar12;
  uint uVar13;
  uint local_c;
  
  uVar5 = param_1[4];
  uVar12 = param_3 + 0x17U & 0xfffffff0;
  uVar10 = param_2 - param_1[3] >> 0xf;
  iVar3 = uVar10 * 0x204 + 0x144 + uVar5;
  iVar6 = *(int *)(param_2 + -4);
  iVar9 = iVar6 + -1;
  uVar13 = *(uint *)(iVar6 + -5 + param_2);
  iVar6 = iVar6 + -5 + param_2;
  if (iVar9 < (int)uVar12) {
    if (((uVar13 & 1) != 0) || ((int)(uVar13 + iVar9) < (int)uVar12)) {
      return 0;
    }
    local_c = ((int)uVar13 >> 4) - 1;
    if (0x3f < local_c) {
      local_c = 0x3f;
    }
    if (*(int *)(iVar6 + 4) == *(int *)(iVar6 + 8)) {
      if (local_c < 0x20) {
        pcVar1 = (char *)(local_c + 4 + uVar5);
        uVar11 = ~(0x80000000U >> ((byte)local_c & 0x1f));
        puVar7 = (uint *)(uVar5 + 0x44 + uVar10 * 4);
        *puVar7 = *puVar7 & uVar11;
        *pcVar1 = *pcVar1 + -1;
        if (*pcVar1 == '\0') {
          *param_1 = *param_1 & uVar11;
        }
      }
      else {
        pcVar1 = (char *)(local_c + 4 + uVar5);
        uVar11 = ~(0x80000000U >> ((byte)local_c - 0x20 & 0x1f));
        puVar7 = (uint *)(uVar5 + 0xc4 + uVar10 * 4);
        *puVar7 = *puVar7 & uVar11;
        *pcVar1 = *pcVar1 + -1;
        if (*pcVar1 == '\0') {
          param_1[1] = param_1[1] & uVar11;
        }
      }
    }
    *(undefined4 *)(*(int *)(iVar6 + 8) + 4) = *(undefined4 *)(iVar6 + 4);
    *(undefined4 *)(*(int *)(iVar6 + 4) + 8) = *(undefined4 *)(iVar6 + 8);
    iVar6 = uVar13 + (iVar9 - uVar12);
    if (0 < iVar6) {
      uVar13 = (iVar6 >> 4) - 1;
      iVar9 = param_2 + -4 + uVar12;
      if (0x3f < uVar13) {
        uVar13 = 0x3f;
      }
      iVar3 = iVar3 + uVar13 * 8;
      *(undefined4 *)(iVar9 + 4) = *(undefined4 *)(iVar3 + 4);
      *(int *)(iVar9 + 8) = iVar3;
      *(int *)(iVar3 + 4) = iVar9;
      *(int *)(*(int *)(iVar9 + 4) + 8) = iVar9;
      if (*(int *)(iVar9 + 4) == *(int *)(iVar9 + 8)) {
        cVar4 = *(char *)(uVar13 + 4 + uVar5);
        *(char *)(uVar13 + 4 + uVar5) = cVar4 + '\x01';
        bVar8 = (byte)uVar13;
        if (uVar13 < 0x20) {
          if (cVar4 == '\0') {
            *param_1 = *param_1 | 0x80000000U >> (bVar8 & 0x1f);
          }
          puVar7 = (uint *)(uVar5 + 0x44 + uVar10 * 4);
        }
        else {
          if (cVar4 == '\0') {
            param_1[1] = param_1[1] | 0x80000000U >> (bVar8 - 0x20 & 0x1f);
          }
          puVar7 = (uint *)(uVar5 + 0xc4 + uVar10 * 4);
          bVar8 = bVar8 - 0x20;
        }
        *puVar7 = *puVar7 | 0x80000000U >> (bVar8 & 0x1f);
      }
      piVar2 = (int *)(param_2 + -4 + uVar12);
      *piVar2 = iVar6;
      *(int *)(iVar6 + -4 + (int)piVar2) = iVar6;
    }
    *(uint *)(param_2 + -4) = uVar12 + 1;
    *(uint *)(param_2 + -8 + uVar12) = uVar12 + 1;
  }
  else if ((int)uVar12 < iVar9) {
    param_3 = iVar9 - uVar12;
    *(uint *)(param_2 + -4) = uVar12 + 1;
    piVar2 = (int *)(param_2 + -4 + uVar12);
    uVar11 = (param_3 >> 4) - 1;
    piVar2[-1] = uVar12 + 1;
    if (0x3f < uVar11) {
      uVar11 = 0x3f;
    }
    if ((uVar13 & 1) == 0) {
      uVar12 = ((int)uVar13 >> 4) - 1;
      if (0x3f < uVar12) {
        uVar12 = 0x3f;
      }
      if (*(int *)(iVar6 + 4) == *(int *)(iVar6 + 8)) {
        if (uVar12 < 0x20) {
          pcVar1 = (char *)(uVar12 + 4 + uVar5);
          uVar12 = ~(0x80000000U >> ((byte)uVar12 & 0x1f));
          puVar7 = (uint *)(uVar5 + 0x44 + uVar10 * 4);
          *puVar7 = *puVar7 & uVar12;
          *pcVar1 = *pcVar1 + -1;
          if (*pcVar1 == '\0') {
            *param_1 = *param_1 & uVar12;
          }
        }
        else {
          pcVar1 = (char *)(uVar12 + 4 + uVar5);
          uVar12 = ~(0x80000000U >> ((byte)uVar12 - 0x20 & 0x1f));
          puVar7 = (uint *)(uVar5 + 0xc4 + uVar10 * 4);
          *puVar7 = *puVar7 & uVar12;
          *pcVar1 = *pcVar1 + -1;
          if (*pcVar1 == '\0') {
            param_1[1] = param_1[1] & uVar12;
          }
        }
      }
      *(undefined4 *)(*(int *)(iVar6 + 8) + 4) = *(undefined4 *)(iVar6 + 4);
      *(undefined4 *)(*(int *)(iVar6 + 4) + 8) = *(undefined4 *)(iVar6 + 8);
      param_3 = param_3 + uVar13;
      uVar11 = (param_3 >> 4) - 1;
      if (0x3f < uVar11) {
        uVar11 = 0x3f;
      }
    }
    iVar6 = iVar3 + uVar11 * 8;
    piVar2[1] = *(int *)(iVar3 + 4 + uVar11 * 8);
    piVar2[2] = iVar6;
    *(int **)(iVar6 + 4) = piVar2;
    *(int **)(piVar2[1] + 8) = piVar2;
    if (piVar2[1] == piVar2[2]) {
      cVar4 = *(char *)(uVar11 + 4 + uVar5);
      *(char *)(uVar11 + 4 + uVar5) = cVar4 + '\x01';
      bVar8 = (byte)uVar11;
      if (uVar11 < 0x20) {
        if (cVar4 == '\0') {
          *param_1 = *param_1 | 0x80000000U >> (bVar8 & 0x1f);
        }
        puVar7 = (uint *)(uVar5 + 0x44 + uVar10 * 4);
      }
      else {
        if (cVar4 == '\0') {
          param_1[1] = param_1[1] | 0x80000000U >> (bVar8 - 0x20 & 0x1f);
        }
        puVar7 = (uint *)(uVar5 + 0xc4 + uVar10 * 4);
        bVar8 = bVar8 - 0x20;
      }
      *puVar7 = *puVar7 | 0x80000000U >> (bVar8 & 0x1f);
    }
    *piVar2 = param_3;
    *(int *)(param_3 + -4 + (int)piVar2) = param_3;
  }
  return 1;
}



/* 0041863d FUN_0041863d undefined * * __stdcall FUN_0041863d(void) */

undefined ** FUN_0041863d(void)

{
  bool bVar1;
  int *lpAddress;
  LPVOID pvVar2;
  undefined **ppuVar3;
  int iVar4;
  undefined **lpMem;
  
  if (DAT_00426c20 == -1) {
    lpMem = &PTR_LOOP_00426c10;
  }
  else {
    lpMem = HeapAlloc(DAT_00468f40,0,0x2020);
    if (lpMem == (undefined **)0x0) {
      return (undefined **)0x0;
    }
  }
  lpAddress = VirtualAlloc((LPVOID)0x0,0x400000,0x2000,4);
  if (lpAddress != (int *)0x0) {
    pvVar2 = VirtualAlloc(lpAddress,0x10000,0x1000,4);
    if (pvVar2 != (LPVOID)0x0) {
      if (lpMem == &PTR_LOOP_00426c10) {
        if (PTR_LOOP_00426c10 == (undefined *)0x0) {
          PTR_LOOP_00426c10 = (undefined *)&PTR_LOOP_00426c10;
        }
        if (PTR_LOOP_00426c14 == (undefined *)0x0) {
          PTR_LOOP_00426c14 = (undefined *)&PTR_LOOP_00426c10;
        }
      }
      else {
        *lpMem = (undefined *)&PTR_LOOP_00426c10;
        lpMem[1] = PTR_LOOP_00426c14;
        PTR_LOOP_00426c14 = (undefined *)lpMem;
        *(undefined ***)lpMem[1] = lpMem;
      }
      lpMem[5] = (undefined *)(lpAddress + 0x100000);
      ppuVar3 = lpMem + 6;
      lpMem[3] = (undefined *)(lpMem + 0x26);
      lpMem[4] = (undefined *)lpAddress;
      lpMem[2] = (undefined *)ppuVar3;
      iVar4 = 0;
      do {
        bVar1 = 0xf < iVar4;
        iVar4 = iVar4 + 1;
        *ppuVar3 = (undefined *)((bVar1 - 1 & 0xf1) - 1);
        ppuVar3[1] = (undefined *)0xf1;
        ppuVar3 = ppuVar3 + 2;
      } while (iVar4 < 0x400);
      _memset(lpAddress,0,0x10000);
      for (; lpAddress < lpMem[4] + 0x10000; lpAddress = lpAddress + 0x400) {
        *(undefined1 *)(lpAddress + 0x3e) = 0xff;
        *lpAddress = (int)(lpAddress + 2);
        lpAddress[1] = 0xf0;
      }
      return lpMem;
    }
    VirtualFree(lpAddress,0,0x8000);
  }
  if (lpMem != &PTR_LOOP_00426c10) {
    HeapFree(DAT_00468f40,0,lpMem);
  }
  return (undefined **)0x0;
}



/* 00418781 FUN_00418781 undefined __cdecl FUN_00418781(undefined * * param_1) */

void __cdecl FUN_00418781(undefined **param_1)

{
  VirtualFree(param_1[4],0,0x8000);
  if ((undefined **)PTR_LOOP_00428c30 == param_1) {
    PTR_LOOP_00428c30 = param_1[1];
  }
  if (param_1 != &PTR_LOOP_00426c10) {
    *(undefined **)param_1[1] = *param_1;
    *(undefined **)(*param_1 + 4) = param_1[1];
    HeapFree(DAT_00468f40,0,param_1);
    return;
  }
  DAT_00426c20 = 0xffffffff;
  return;
}



/* 004187d7 FUN_004187d7 undefined __cdecl FUN_004187d7(int param_1) */

void __cdecl FUN_004187d7(int param_1)

{
  BOOL BVar1;
  undefined **ppuVar2;
  int iVar3;
  undefined **ppuVar4;
  undefined **ppuVar5;
  int local_8;
  
  ppuVar4 = (undefined **)PTR_LOOP_00426c14;
  do {
    ppuVar5 = ppuVar4;
    if (ppuVar4[4] != (undefined *)0xffffffff) {
      local_8 = 0;
      ppuVar5 = ppuVar4 + 0x804;
      iVar3 = 0x3ff000;
      do {
        if (*ppuVar5 == (undefined *)0xf0) {
          BVar1 = VirtualFree(ppuVar4[4] + iVar3,0x1000,0x4000);
          if (BVar1 != 0) {
            *ppuVar5 = (undefined *)0xffffffff;
            DAT_004689d0 = DAT_004689d0 + -1;
            if (((undefined **)ppuVar4[3] == (undefined **)0x0) || (ppuVar5 < ppuVar4[3])) {
              ppuVar4[3] = (undefined *)ppuVar5;
            }
            local_8 = local_8 + 1;
            param_1 = param_1 + -1;
            if (param_1 == 0) break;
          }
        }
        iVar3 = iVar3 + -0x1000;
        ppuVar5 = ppuVar5 + -2;
      } while (-1 < iVar3);
      ppuVar5 = (undefined **)ppuVar4[1];
      if ((local_8 != 0) && (ppuVar4[6] == (undefined *)0xffffffff)) {
        ppuVar2 = ppuVar4 + 8;
        iVar3 = 1;
        do {
          if (*ppuVar2 != (undefined *)0xffffffff) break;
          iVar3 = iVar3 + 1;
          ppuVar2 = ppuVar2 + 2;
        } while (iVar3 < 0x400);
        if (iVar3 == 0x400) {
          FUN_00418781(ppuVar4);
        }
      }
    }
    if ((ppuVar5 == (undefined **)PTR_LOOP_00426c14) || (ppuVar4 = ppuVar5, param_1 < 1)) {
      return;
    }
  } while( true );
}



/* 00418899 FUN_00418899 int __cdecl FUN_00418899(undefined * param_1, undefined4 * param_2, uint * param_3) */

int __cdecl FUN_00418899(undefined *param_1,undefined4 *param_2,uint *param_3)

{
  undefined **ppuVar1;
  uint uVar2;
  
  ppuVar1 = &PTR_LOOP_00426c10;
  while ((param_1 <= ppuVar1[4] || (ppuVar1[5] <= param_1))) {
    ppuVar1 = (undefined **)*ppuVar1;
    if (ppuVar1 == &PTR_LOOP_00426c10) {
      return 0;
    }
  }
  if (((uint)param_1 & 0xf) != 0) {
    return 0;
  }
  if (((uint)param_1 & 0xfff) < 0x100) {
    return 0;
  }
  *param_2 = ppuVar1;
  uVar2 = (uint)param_1 & 0xfffff000;
  *param_3 = uVar2;
  return ((int)(param_1 + (-0x100 - uVar2)) >> 4) + 8 + uVar2;
}



/* 004188f0 FUN_004188f0 undefined __cdecl FUN_004188f0(int param_1, int param_2, byte * param_3) */

void __cdecl FUN_004188f0(int param_1,int param_2,byte *param_3)

{
  int *piVar1;
  
  piVar1 = (int *)(param_1 + 0x18 + (param_2 - *(int *)(param_1 + 0x10) >> 0xc) * 8);
  *piVar1 = *piVar1 + (uint)*param_3;
  *param_3 = 0;
  piVar1[1] = 0xf1;
  if ((*piVar1 == 0xf0) && (DAT_004689d0 = DAT_004689d0 + 1, DAT_004689d0 == 0x20)) {
    FUN_004187d7(0x10);
  }
  return;
}



/* 00418935 FUN_00418935 int * __cdecl FUN_00418935(uint param_1) */

/* WARNING: Type propagation algorithm not settling */

int * __cdecl FUN_00418935(uint param_1)

{
  uint *puVar1;
  undefined **ppuVar2;
  undefined *puVar3;
  int *piVar4;
  int *piVar5;
  undefined **ppuVar6;
  int *piVar7;
  uint *puVar8;
  undefined **ppuVar9;
  int local_8;
  
  piVar7 = (int *)PTR_LOOP_00428c30;
  do {
    if (piVar7[4] != -1) {
      puVar8 = (uint *)piVar7[2];
      piVar4 = (int *)(((int)puVar8 + (-0x18 - (int)piVar7) >> 3) * 0x1000 + piVar7[4]);
      if (puVar8 < piVar7 + 0x806) {
        do {
          if (((int)param_1 <= (int)*puVar8) && (param_1 < puVar8[1])) {
            piVar5 = (int *)FUN_00418b3d(piVar4,*puVar8,param_1);
            if (piVar5 != (int *)0x0) goto LAB_00418a00;
            puVar8[1] = param_1;
          }
          puVar8 = puVar8 + 2;
          piVar4 = piVar4 + 0x400;
        } while (puVar8 < piVar7 + 0x806);
      }
      puVar1 = (uint *)piVar7[2];
      piVar4 = (int *)piVar7[4];
      for (puVar8 = (uint *)(piVar7 + 6); puVar8 < puVar1; puVar8 = puVar8 + 2) {
        if (((int)param_1 <= (int)*puVar8) && (param_1 < puVar8[1])) {
          piVar5 = (int *)FUN_00418b3d(piVar4,*puVar8,param_1);
          if (piVar5 != (int *)0x0) {
LAB_00418a00:
            PTR_LOOP_00428c30 = (undefined *)piVar7;
            *puVar8 = *puVar8 - param_1;
            piVar7[2] = (int)puVar8;
            return piVar5;
          }
          puVar8[1] = param_1;
        }
        piVar4 = piVar4 + 0x400;
      }
    }
    piVar7 = (int *)*piVar7;
    if (piVar7 == (int *)PTR_LOOP_00428c30) {
      ppuVar9 = &PTR_LOOP_00426c10;
      while ((ppuVar9[4] == (undefined *)0xffffffff || (ppuVar9[3] == (undefined *)0x0))) {
        ppuVar9 = (undefined **)*ppuVar9;
        if (ppuVar9 == &PTR_LOOP_00426c10) {
          ppuVar9 = FUN_0041863d();
          if (ppuVar9 == (undefined **)0x0) {
            return (int *)0x0;
          }
          piVar7 = (int *)ppuVar9[4];
          *(char *)(piVar7 + 2) = (char)param_1;
          PTR_LOOP_00428c30 = (undefined *)ppuVar9;
          *piVar7 = (int)piVar7 + param_1 + 8;
          piVar7[1] = 0xf0 - param_1;
          ppuVar9[6] = ppuVar9[6] + -(param_1 & 0xff);
          return piVar7 + 0x40;
        }
      }
      ppuVar2 = (undefined **)ppuVar9[3];
      local_8 = 0;
      piVar7 = (int *)(ppuVar9[4] + ((int)ppuVar2 + (-0x18 - (int)ppuVar9) >> 3) * 0x1000);
      puVar3 = *ppuVar2;
      ppuVar6 = ppuVar2;
      for (; (puVar3 == (undefined *)0xffffffff && (local_8 < 0x10)); local_8 = local_8 + 1) {
        ppuVar6 = ppuVar6 + 2;
        puVar3 = *ppuVar6;
      }
      piVar4 = VirtualAlloc(piVar7,local_8 << 0xc,0x1000,4);
      if (piVar4 != piVar7) {
        return (int *)0x0;
      }
      _memset(piVar7,local_8 << 0xc,0);
      ppuVar6 = ppuVar2;
      if (0 < local_8) {
        piVar4 = piVar7 + 1;
        do {
          *(undefined1 *)(piVar4 + 0x3d) = 0xff;
          piVar4[-1] = (int)(piVar4 + 1);
          *piVar4 = 0xf0;
          *ppuVar6 = (undefined *)0xf0;
          ppuVar6[1] = (undefined *)0xf1;
          piVar4 = piVar4 + 0x400;
          ppuVar6 = ppuVar6 + 2;
          local_8 = local_8 + -1;
        } while (local_8 != 0);
      }
      for (; (ppuVar6 < ppuVar9 + 0x806 && (*ppuVar6 != (undefined *)0xffffffff));
          ppuVar6 = ppuVar6 + 2) {
      }
      PTR_LOOP_00428c30 = (undefined *)ppuVar9;
      ppuVar9[3] = (undefined *)(-(uint)(ppuVar6 < ppuVar9 + 0x806) & (uint)ppuVar6);
      *(char *)(piVar7 + 2) = (char)param_1;
      ppuVar9[2] = (undefined *)ppuVar2;
      *ppuVar2 = *ppuVar2 + -param_1;
      piVar7[1] = piVar7[1] - param_1;
      *piVar7 = (int)piVar7 + param_1 + 8;
      return piVar7 + 0x40;
    }
  } while( true );
}



/* 00418b3d FUN_00418b3d int __cdecl FUN_00418b3d(int * param_1, uint param_2, uint param_3) */

int __cdecl FUN_00418b3d(int *param_1,uint param_2,uint param_3)

{
  byte *pbVar1;
  byte *pbVar2;
  byte bVar3;
  byte *pbVar4;
  uint uVar5;
  byte *pbVar6;
  
  pbVar2 = (byte *)*param_1;
  pbVar1 = (byte *)(param_1 + 0x3e);
  bVar3 = (byte)param_3;
  if ((uint)param_1[1] < param_3) {
    pbVar6 = pbVar2;
    if (pbVar2[param_1[1]] != 0) {
      pbVar6 = pbVar2 + param_1[1];
    }
    while( true ) {
      while( true ) {
        if (pbVar1 <= pbVar6 + param_3) {
          pbVar6 = (byte *)(param_1 + 2);
          while( true ) {
            while( true ) {
              if (pbVar2 <= pbVar6) {
                return 0;
              }
              if (pbVar1 <= pbVar6 + param_3) {
                return 0;
              }
              if (*pbVar6 == 0) break;
              pbVar6 = pbVar6 + *pbVar6;
            }
            uVar5 = 1;
            pbVar4 = pbVar6;
            while (pbVar4 = pbVar4 + 1, *pbVar4 == 0) {
              uVar5 = uVar5 + 1;
            }
            if (param_3 <= uVar5) break;
            param_2 = param_2 - uVar5;
            pbVar6 = pbVar4;
            if (param_2 < param_3) {
              return 0;
            }
          }
          if (pbVar6 + param_3 < pbVar1) {
            *param_1 = (int)(pbVar6 + param_3);
            param_1[1] = uVar5 - param_3;
          }
          else {
            param_1[1] = 0;
            *param_1 = (int)(param_1 + 2);
          }
          *pbVar6 = bVar3;
          pbVar2 = pbVar6 + 8;
          goto LAB_00418c50;
        }
        if (*pbVar6 == 0) break;
        pbVar6 = pbVar6 + *pbVar6;
      }
      uVar5 = 1;
      pbVar4 = pbVar6;
      while (pbVar4 = pbVar4 + 1, *pbVar4 == 0) {
        uVar5 = uVar5 + 1;
      }
      if (param_3 <= uVar5) break;
      if (pbVar6 == pbVar2) {
        param_1[1] = uVar5;
        pbVar6 = pbVar4;
      }
      else {
        param_2 = param_2 - uVar5;
        pbVar6 = pbVar4;
        if (param_2 < param_3) {
          return 0;
        }
      }
    }
    if (pbVar6 + param_3 < pbVar1) {
      *param_1 = (int)(pbVar6 + param_3);
      param_1[1] = uVar5 - param_3;
    }
    else {
      param_1[1] = 0;
      *param_1 = (int)(param_1 + 2);
    }
    *pbVar6 = bVar3;
    pbVar2 = pbVar6 + 8;
  }
  else {
    *pbVar2 = bVar3;
    if (pbVar2 + param_3 < pbVar1) {
      *param_1 = *param_1 + param_3;
      param_1[1] = param_1[1] - param_3;
    }
    else {
      param_1[1] = 0;
      *param_1 = (int)(param_1 + 2);
    }
    pbVar2 = pbVar2 + 8;
  }
LAB_00418c50:
  return (int)pbVar2 * 0x10 + (int)param_1 * -0xf;
}



/* 00418c61 FUN_00418c61 undefined4 __cdecl FUN_00418c61(int param_1, int * param_2, byte * param_3, uint param_4) */

undefined4 __cdecl FUN_00418c61(int param_1,int *param_2,byte *param_3,uint param_4)

{
  byte *pbVar1;
  int *piVar2;
  byte bVar3;
  byte *pbVar4;
  int iVar5;
  uint uVar6;
  
  uVar6 = (uint)*param_3;
  piVar2 = (int *)(param_1 + 0x18 + ((int)param_2 - *(int *)(param_1 + 0x10) >> 0xc) * 8);
  if (param_4 < uVar6) {
    *param_3 = (byte)param_4;
    *piVar2 = *piVar2 + (uVar6 - param_4);
    piVar2[1] = 0xf1;
  }
  else {
    if (param_4 <= uVar6) {
      return 0;
    }
    pbVar1 = param_3 + param_4;
    if (param_2 + 0x3e < pbVar1) {
      return 0;
    }
    for (pbVar4 = param_3 + uVar6; (pbVar4 < pbVar1 && (*pbVar4 == 0)); pbVar4 = pbVar4 + 1) {
    }
    if (pbVar4 != pbVar1) {
      return 0;
    }
    *param_3 = (byte)param_4;
    if ((param_3 <= (byte *)*param_2) && ((byte *)*param_2 < pbVar1)) {
      if (pbVar1 < param_2 + 0x3e) {
        iVar5 = 0;
        *param_2 = (int)pbVar1;
        bVar3 = *pbVar1;
        while (bVar3 == 0) {
          iVar5 = iVar5 + 1;
          bVar3 = pbVar1[iVar5];
        }
        param_2[1] = iVar5;
      }
      else {
        param_2[1] = 0;
        *param_2 = (int)(param_2 + 2);
      }
    }
    *piVar2 = *piVar2 + (uVar6 - param_4);
  }
  return 1;
}



/* 00418d0a FUN_00418d0a DWORD __cdecl FUN_00418d0a(uint param_1, LONG param_2, DWORD param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

DWORD __cdecl FUN_00418d0a(uint param_1,LONG param_2,DWORD param_3)

{
  byte *pbVar1;
  HANDLE hFile;
  DWORD DVar2;
  uint uVar3;
  int iVar4;
  
  if (param_1 < DAT_00468f20) {
    iVar4 = (param_1 & 0x1f) * 8;
    if ((*(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + iVar4) & 1) != 0) {
      hFile = (HANDLE)FUN_0041ae02(param_1);
      if (hFile == (HANDLE)0xffffffff) {
        _DAT_00468a24 = 9;
        return 0xffffffff;
      }
      DVar2 = SetFilePointer(hFile,param_2,(PLONG)0x0,param_3);
      if (DVar2 == 0xffffffff) {
        uVar3 = GetLastError();
      }
      else {
        uVar3 = 0;
      }
      if (uVar3 != 0) {
        FUN_0041ac15(uVar3);
        return 0xffffffff;
      }
      pbVar1 = (byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + iVar4);
      *pbVar1 = *pbVar1 & 0xfd;
      return DVar2;
    }
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return 0xffffffff;
}



/* 00418da4 FUN_00418da4 undefined __stdcall FUN_00418da4(void) */

void FUN_00418da4(void)

{
  undefined4 *puVar1;
  undefined4 *puVar2;
  undefined4 *puVar3;
  DWORD DVar4;
  HANDLE hFile;
  byte *pbVar5;
  int iVar6;
  UINT *pUVar7;
  UINT UVar8;
  UINT UVar9;
  uint uVar10;
  _STARTUPINFOA local_44;
  
  puVar2 = _malloc(0x100);
  if (puVar2 == (undefined4 *)0x0) {
    __amsg_exit(0x1b);
  }
  DAT_00468f20 = 0x20;
  DAT_00468e20 = puVar2;
  for (; puVar2 < DAT_00468e20 + 0x40; puVar2 = puVar2 + 2) {
    *(undefined1 *)(puVar2 + 1) = 0;
    *puVar2 = 0xffffffff;
    *(undefined1 *)((int)puVar2 + 5) = 10;
  }
  GetStartupInfoA(&local_44);
  if ((local_44.cbReserved2 != 0) && ((UINT *)local_44.lpReserved2 != (UINT *)0x0)) {
    UVar8 = *(UINT *)local_44.lpReserved2;
    pUVar7 = (UINT *)((int)local_44.lpReserved2 + 4);
    pbVar5 = (byte *)(UVar8 + (int)pUVar7);
    if (0x7ff < (int)UVar8) {
      UVar8 = 0x800;
    }
    UVar9 = UVar8;
    if ((int)DAT_00468f20 < (int)UVar8) {
      puVar2 = &DAT_00468e24;
      do {
        puVar3 = _malloc(0x100);
        UVar9 = DAT_00468f20;
        if (puVar3 == (undefined4 *)0x0) break;
        DAT_00468f20 = DAT_00468f20 + 0x20;
        *puVar2 = puVar3;
        puVar1 = puVar3;
        for (; puVar3 < puVar1 + 0x40; puVar3 = puVar3 + 2) {
          *(undefined1 *)(puVar3 + 1) = 0;
          *puVar3 = 0xffffffff;
          *(undefined1 *)((int)puVar3 + 5) = 10;
          puVar1 = (undefined4 *)*puVar2;
        }
        puVar2 = puVar2 + 1;
        UVar9 = UVar8;
      } while ((int)DAT_00468f20 < (int)UVar8);
    }
    uVar10 = 0;
    if (0 < (int)UVar9) {
      do {
        if (((*(HANDLE *)pbVar5 != (HANDLE)0xffffffff) && ((*pUVar7 & 1) != 0)) &&
           (((*pUVar7 & 8) != 0 || (DVar4 = GetFileType(*(HANDLE *)pbVar5), DVar4 != 0)))) {
          puVar2 = (undefined4 *)((int)(&DAT_00468e20)[(int)uVar10 >> 5] + (uVar10 & 0x1f) * 8);
          *puVar2 = *(undefined4 *)pbVar5;
          *(byte *)(puVar2 + 1) = (byte)*pUVar7;
        }
        uVar10 = uVar10 + 1;
        pUVar7 = (UINT *)((int)pUVar7 + 1);
        pbVar5 = pbVar5 + 4;
      } while ((int)uVar10 < (int)UVar9);
    }
  }
  iVar6 = 0;
  do {
    puVar2 = DAT_00468e20 + iVar6 * 2;
    if (DAT_00468e20[iVar6 * 2] == -1) {
      *(undefined1 *)(puVar2 + 1) = 0x81;
      if (iVar6 == 0) {
        DVar4 = 0xfffffff6;
      }
      else {
        DVar4 = 0xfffffff5 - (iVar6 != 1);
      }
      hFile = GetStdHandle(DVar4);
      if ((hFile != (HANDLE)0xffffffff) && (DVar4 = GetFileType(hFile), DVar4 != 0)) {
        *puVar2 = hFile;
        if ((DVar4 & 0xff) != 2) {
          if ((DVar4 & 0xff) == 3) {
            *(byte *)(puVar2 + 1) = *(byte *)(puVar2 + 1) | 8;
          }
          goto LAB_00418f35;
        }
      }
      *(byte *)(puVar2 + 1) = *(byte *)(puVar2 + 1) | 0x40;
    }
    else {
      *(byte *)(puVar2 + 1) = *(byte *)(puVar2 + 1) | 0x80;
    }
LAB_00418f35:
    iVar6 = iVar6 + 1;
    if (2 < iVar6) {
      SetHandleCount(DAT_00468f20);
      return;
    }
  } while( true );
}



/* 00418f4f FUN_00418f4f int __cdecl FUN_00418f4f(DWORD param_1, char * param_2, uint param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_00418f4f(DWORD param_1,char *param_2,uint param_3)

{
  int *piVar1;
  char *pcVar2;
  byte bVar3;
  char cVar4;
  char *pcVar5;
  BOOL BVar6;
  int iVar7;
  char local_418 [1028];
  int local_14;
  DWORD local_10;
  DWORD local_c;
  char *local_8;
  
  if (param_1 < DAT_00468f20) {
    piVar1 = &DAT_00468e20 + ((int)param_1 >> 5);
    iVar7 = (param_1 & 0x1f) * 8;
    bVar3 = *(byte *)(*piVar1 + 4 + iVar7);
    if ((bVar3 & 1) != 0) {
      local_c = 0;
      local_14 = 0;
      if (param_3 == 0) {
        return 0;
      }
      if ((bVar3 & 0x20) != 0) {
        FUN_00418d0a(param_1,0,2);
      }
      if ((*(byte *)((undefined4 *)(*piVar1 + iVar7) + 1) & 0x80) == 0) {
        BVar6 = WriteFile(*(HANDLE *)(*piVar1 + iVar7),param_2,param_3,&local_10,(LPOVERLAPPED)0x0);
        if (BVar6 == 0) {
          param_1 = GetLastError();
        }
        else {
          local_c = local_10;
          param_1 = 0;
        }
LAB_00419048:
        if (local_c != 0) {
          return local_c - local_14;
        }
        if (param_1 != 0) {
          if (param_1 == 5) {
            _DAT_00468a24 = 9;
            DAT_00468a28 = 5;
            return -1;
          }
          FUN_0041ac15(param_1);
          return -1;
        }
      }
      else {
        local_8 = param_2;
        param_1 = 0;
        if (param_3 != 0) {
          do {
            pcVar5 = local_418;
            do {
              if (param_3 <= (uint)((int)local_8 - (int)param_2)) break;
              pcVar2 = local_8 + 1;
              cVar4 = *local_8;
              local_8 = pcVar2;
              if (cVar4 == '\n') {
                local_14 = local_14 + 1;
                *pcVar5 = '\r';
                pcVar5 = pcVar5 + 1;
              }
              *pcVar5 = cVar4;
              pcVar5 = pcVar5 + 1;
            } while ((int)pcVar5 - (int)local_418 < 0x400);
            BVar6 = WriteFile(*(HANDLE *)(*piVar1 + iVar7),local_418,(int)pcVar5 - (int)local_418,
                              &local_10,(LPOVERLAPPED)0x0);
            if (BVar6 == 0) {
              param_1 = GetLastError();
              goto LAB_00419048;
            }
            local_c = local_c + local_10;
            if (((int)local_10 < (int)pcVar5 - (int)local_418) ||
               (param_3 <= (uint)((int)local_8 - (int)param_2))) goto LAB_00419048;
          } while( true );
        }
      }
      if (((*(byte *)(*piVar1 + 4 + iVar7) & 0x40) != 0) && (*param_2 == '\x1a')) {
        return 0;
      }
      _DAT_00468a24 = 0x1c;
      DAT_00468a28 = 0;
      return -1;
    }
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return -1;
}



/* 004190fc FUN_004190fc undefined __cdecl FUN_004190fc(undefined4 * param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_004190fc(undefined4 *param_1)

{
  void *pvVar1;
  
  _DAT_004689bc = _DAT_004689bc + 1;
  pvVar1 = _malloc(0x1000);
  param_1[2] = pvVar1;
  if (pvVar1 == (void *)0x0) {
    param_1[3] = param_1[3] | 4;
    param_1[2] = param_1 + 5;
    param_1[6] = 2;
  }
  else {
    param_1[3] = param_1[3] | 8;
    param_1[6] = 0x1000;
  }
  param_1[1] = 0;
  *param_1 = param_1[2];
  return;
}



/* 00419140 FUN_00419140 byte __cdecl FUN_00419140(uint param_1) */

byte __cdecl FUN_00419140(uint param_1)

{
  if (DAT_00468f20 <= param_1) {
    return 0;
  }
  return *(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8) & 0x40;
}



/* 00419170 FUN_00419170 undefined4 * __cdecl FUN_00419170(undefined4 * param_1, undefined4 * param_2, uint param_3) */

undefined4 * __cdecl FUN_00419170(undefined4 *param_1,undefined4 *param_2,uint param_3)

{
  uint uVar1;
  uint uVar2;
  undefined4 *puVar3;
  undefined4 *puVar4;
  
  if ((param_2 < param_1) && (param_1 < (undefined4 *)(param_3 + (int)param_2))) {
    puVar3 = (undefined4 *)((param_3 - 4) + (int)param_2);
    puVar4 = (undefined4 *)((param_3 - 4) + (int)param_1);
    if (((uint)puVar4 & 3) == 0) {
      uVar1 = param_3 >> 2;
      uVar2 = param_3 & 3;
      if (7 < uVar1) {
        for (; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar4 = *puVar3;
          puVar3 = puVar3 + -1;
          puVar4 = puVar4 + -1;
        }
        switch(uVar2) {
        case 0:
          return param_1;
        case 2:
          goto switchD_00419327_caseD_2;
        case 3:
          goto switchD_00419327_caseD_3;
        }
        goto switchD_00419327_caseD_1;
      }
    }
    else {
      switch(param_3) {
      case 0:
        goto switchD_00419327_caseD_0;
      case 1:
        goto switchD_00419327_caseD_1;
      case 2:
        goto switchD_00419327_caseD_2;
      case 3:
        goto switchD_00419327_caseD_3;
      default:
        uVar1 = param_3 - ((uint)puVar4 & 3);
        switch((uint)puVar4 & 3) {
        case 1:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          puVar3 = (undefined4 *)((int)puVar3 + -1);
          uVar1 = uVar1 >> 2;
          puVar4 = (undefined4 *)((int)puVar4 - 1);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_00419327_caseD_2;
            case 3:
              goto switchD_00419327_caseD_3;
            }
            goto switchD_00419327_caseD_1;
          }
          break;
        case 2:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          uVar1 = uVar1 >> 2;
          *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
          puVar3 = (undefined4 *)((int)puVar3 + -2);
          puVar4 = (undefined4 *)((int)puVar4 - 2);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_00419327_caseD_2;
            case 3:
              goto switchD_00419327_caseD_3;
            }
            goto switchD_00419327_caseD_1;
          }
          break;
        case 3:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
          uVar1 = uVar1 >> 2;
          *(undefined1 *)((int)puVar4 + 1) = *(undefined1 *)((int)puVar3 + 1);
          puVar3 = (undefined4 *)((int)puVar3 + -3);
          puVar4 = (undefined4 *)((int)puVar4 - 3);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_00419327_caseD_2;
            case 3:
              goto switchD_00419327_caseD_3;
            }
            goto switchD_00419327_caseD_1;
          }
        }
      }
    }
    switch(uVar1) {
    case 7:
      puVar4[7 - uVar1] = puVar3[7 - uVar1];
    case 6:
      puVar4[6 - uVar1] = puVar3[6 - uVar1];
    case 5:
      puVar4[5 - uVar1] = puVar3[5 - uVar1];
    case 4:
      puVar4[4 - uVar1] = puVar3[4 - uVar1];
    case 3:
      puVar4[3 - uVar1] = puVar3[3 - uVar1];
    case 2:
      puVar4[2 - uVar1] = puVar3[2 - uVar1];
    case 1:
      puVar4[1 - uVar1] = puVar3[1 - uVar1];
      puVar3 = puVar3 + -uVar1;
      puVar4 = puVar4 + -uVar1;
    }
    switch(uVar2) {
    case 1:
switchD_00419327_caseD_1:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      return param_1;
    case 2:
switchD_00419327_caseD_2:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
      return param_1;
    case 3:
switchD_00419327_caseD_3:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
      *(undefined1 *)((int)puVar4 + 1) = *(undefined1 *)((int)puVar3 + 1);
      return param_1;
    }
switchD_00419327_caseD_0:
    return param_1;
  }
  puVar3 = param_1;
  if (((uint)param_1 & 3) == 0) {
    uVar1 = param_3 >> 2;
    uVar2 = param_3 & 3;
    if (7 < uVar1) {
      for (; uVar1 != 0; uVar1 = uVar1 - 1) {
        *puVar3 = *param_2;
        param_2 = param_2 + 1;
        puVar3 = puVar3 + 1;
      }
      switch(uVar2) {
      case 0:
        return param_1;
      case 2:
        goto switchD_004191a5_caseD_2;
      case 3:
        goto switchD_004191a5_caseD_3;
      }
      goto switchD_004191a5_caseD_1;
    }
  }
  else {
    switch(param_3) {
    case 0:
      goto switchD_004191a5_caseD_0;
    case 1:
      goto switchD_004191a5_caseD_1;
    case 2:
      goto switchD_004191a5_caseD_2;
    case 3:
      goto switchD_004191a5_caseD_3;
    default:
      uVar1 = (param_3 - 4) + ((uint)param_1 & 3);
      switch((uint)param_1 & 3) {
      case 1:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        *(undefined1 *)((int)param_1 + 1) = *(undefined1 *)((int)param_2 + 1);
        uVar1 = uVar1 >> 2;
        *(undefined1 *)((int)param_1 + 2) = *(undefined1 *)((int)param_2 + 2);
        param_2 = (undefined4 *)((int)param_2 + 3);
        puVar3 = (undefined4 *)((int)param_1 + 3);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_004191a5_caseD_2;
          case 3:
            goto switchD_004191a5_caseD_3;
          }
          goto switchD_004191a5_caseD_1;
        }
        break;
      case 2:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        uVar1 = uVar1 >> 2;
        *(undefined1 *)((int)param_1 + 1) = *(undefined1 *)((int)param_2 + 1);
        param_2 = (undefined4 *)((int)param_2 + 2);
        puVar3 = (undefined4 *)((int)param_1 + 2);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_004191a5_caseD_2;
          case 3:
            goto switchD_004191a5_caseD_3;
          }
          goto switchD_004191a5_caseD_1;
        }
        break;
      case 3:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        param_2 = (undefined4 *)((int)param_2 + 1);
        uVar1 = uVar1 >> 2;
        puVar3 = (undefined4 *)((int)param_1 + 1);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_004191a5_caseD_2;
          case 3:
            goto switchD_004191a5_caseD_3;
          }
          goto switchD_004191a5_caseD_1;
        }
      }
    }
  }
  switch(uVar1) {
  case 7:
    puVar3[uVar1 - 7] = param_2[uVar1 - 7];
  case 6:
    puVar3[uVar1 - 6] = param_2[uVar1 - 6];
  case 5:
    puVar3[uVar1 - 5] = param_2[uVar1 - 5];
  case 4:
    puVar3[uVar1 - 4] = param_2[uVar1 - 4];
  case 3:
    puVar3[uVar1 - 3] = param_2[uVar1 - 3];
  case 2:
    puVar3[uVar1 - 2] = param_2[uVar1 - 2];
  case 1:
    puVar3[uVar1 - 1] = param_2[uVar1 - 1];
    param_2 = param_2 + uVar1;
    puVar3 = puVar3 + uVar1;
  }
  switch(uVar2) {
  case 1:
switchD_004191a5_caseD_1:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    return param_1;
  case 2:
switchD_004191a5_caseD_2:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    *(undefined1 *)((int)puVar3 + 1) = *(undefined1 *)((int)param_2 + 1);
    return param_1;
  case 3:
switchD_004191a5_caseD_3:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    *(undefined1 *)((int)puVar3 + 1) = *(undefined1 *)((int)param_2 + 1);
    *(undefined1 *)((int)puVar3 + 2) = *(undefined1 *)((int)param_2 + 2);
    return param_1;
  }
switchD_004191a5_caseD_0:
  return param_1;
}



/* 0041960e FUN_0041960e undefined5 __fastcall FUN_0041960e(undefined4 param_1, undefined1 param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined5 __fastcall FUN_0041960e(undefined4 param_1,undefined1 param_2)

{
  undefined4 extraout_EAX;
  undefined4 in_EAX;
  undefined1 extraout_DL;
  int unaff_EBP;
  float10 in_ST0;
  float10 fVar1;
  float10 fVar2;
  undefined4 unaff_retaddr;
  
  fVar1 = ABS(in_ST0);
  *(ushort *)(unaff_EBP + -0xa0) =
       (ushort)(_DAT_00428c5e < fVar1) << 8 | (ushort)(NAN(_DAT_00428c5e) || NAN(fVar1)) << 10 |
       (ushort)(_DAT_00428c5e == fVar1) << 0xe;
  if ((*(byte *)(unaff_EBP + -0x9f) & 0x41) == 0) {
    fVar2 = ROUND(in_ST0);
    fVar1 = (float10)0;
    *(ushort *)(unaff_EBP + -0xa0) =
         (ushort)(fVar2 < fVar1) << 8 | (ushort)(NAN(fVar2) || NAN(fVar1)) << 10 |
         (ushort)(fVar2 == fVar1) << 0xe;
    fVar2 = in_ST0 - fVar2;
    fVar1 = (float10)0;
    *(ushort *)(unaff_EBP + -0xa0) =
         (ushort)(fVar2 < fVar1) << 8 | (ushort)(NAN(fVar2) || NAN(fVar1)) << 10 |
         (ushort)(fVar2 == fVar1) << 0xe;
    f2xm1(ABS(fVar2));
    return CONCAT14(*(undefined1 *)(unaff_EBP + -0x9f),in_EAX);
  }
  fVar1 = (float10)0;
  *(ushort *)(unaff_EBP + -0xa0) =
       (ushort)(in_ST0 < fVar1) << 8 | (ushort)(NAN(in_ST0) || NAN(fVar1)) << 10 |
       (ushort)(in_ST0 == fVar1) << 0xe;
  if ((*(byte *)(unaff_EBP + -0x9f) & 1) == 0) {
    return CONCAT14(param_2,unaff_retaddr);
  }
  *(undefined1 *)(unaff_EBP + -0x90) = 4;
  FUN_004197c6();
  return CONCAT14(extraout_DL,extraout_EAX);
}



/* 004197b8 FUN_004197b8 undefined __stdcall FUN_004197b8(void) */

void FUN_004197b8(void)

{
  return;
}



/* 004197c6 FUN_004197c6 float10 __stdcall FUN_004197c6(void) */

float10 FUN_004197c6(void)

{
  return (float10)0;
}



/* 00419890 FUN_00419890 float10 __fastcall FUN_00419890(undefined4 param_1, undefined4 param_2, undefined2 param_3, undefined4 param_4, undefined4 param_5, undefined4 param_6, undefined4 param_7, undefined4 param_8) */

float10 __fastcall
FUN_00419890(undefined4 param_1,uint param_2,undefined2 param_3,undefined4 param_4,
            undefined4 param_5,undefined4 param_6,undefined4 param_7,undefined4 param_8)

{
  float10 in_ST0;
  int local_24;
  undefined4 uStack_20;
  undefined4 uStack_1c;
  undefined4 uStack_18;
  undefined4 local_14;
  undefined4 local_10;
  double dStack_c;
  
  local_14 = param_7;
  local_10 = param_8;
  dStack_c = (double)in_ST0;
  uStack_1c = param_5;
  uStack_18 = param_6;
  uStack_20 = param_1;
  FUN_0041d8ab(param_2,&local_24,&param_3);
  return (float10)dStack_c;
}



/* 004198a7 __startOneArgErrorHandling float10 __fastcall __startOneArgErrorHandling(undefined4 param_1, uint param_2, ushort param_3, undefined4 param_4, undefined4 param_5, undefined4 param_6) */

/* Library Function - Single Match
    __startOneArgErrorHandling
   
   Library: Visual Studio */

float10 __fastcall
__startOneArgErrorHandling
          (undefined4 param_1,uint param_2,ushort param_3,undefined4 param_4,undefined4 param_5,
          undefined4 param_6)

{
  float10 in_ST0;
  int local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  double local_c;
  
  local_c = (double)in_ST0;
  local_1c = param_5;
  local_18 = param_6;
  local_20 = param_1;
  FUN_0041d8ab(param_2,&local_24,&param_3);
  return (float10)local_c;
}



/* 004198f0 FUN_004198f0 undefined1[10] __stdcall FUN_004198f0(void) */

undefined1  [10] FUN_004198f0(void)

{
  float10 in_ST0;
  float10 fVar1;
  undefined1 auVar2 [10];
  
  fVar1 = (float10)f2xm1(-(ROUND(in_ST0) - in_ST0));
  auVar2 = (undefined1  [10])fscale((float10)1 + fVar1,ROUND(in_ST0));
  return auVar2;
}



/* 00419905 FUN_00419905 undefined __stdcall FUN_00419905(void) */

void FUN_00419905(void)

{
  return;
}



/* 00419935 __fload_withFB uint __fastcall __fload_withFB(undefined4 param_1, int param_2) */

/* Library Function - Single Match
    __fload_withFB
   
   Library: Visual Studio */

uint __fastcall __fload_withFB(undefined4 param_1,int param_2)

{
  uint uVar1;
  
  uVar1 = *(uint *)(param_2 + 4) & 0x7ff00000;
  if (uVar1 != 0x7ff00000) {
    return uVar1;
  }
  return *(uint *)(param_2 + 4);
}



/* 0041998e FUN_0041998e undefined __stdcall FUN_0041998e(void) */

void FUN_0041998e(void)

{
  return;
}



/* 004199d9 FUN_004199d9 undefined __fastcall FUN_004199d9(undefined4 param_1, uint param_2, undefined4 param_3, undefined4 param_4, undefined4 param_5, undefined4 param_6, undefined4 param_7) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __fastcall
FUN_004199d9(undefined4 param_1,uint param_2,undefined4 param_3,undefined4 param_4,
            undefined4 param_5,undefined4 param_6,undefined4 param_7)

{
  ushort in_FPUStatusWord;
  float10 in_ST0;
  ushort unaff_retaddr;
  uint uStack_4;
  
  uStack_4 = (uint)((ulonglong)(double)in_ST0 >> 0x20);
  if (((ulonglong)(double)in_ST0 & 0x7ff0000000000000) == 0) {
    fscale(in_ST0,(float10)_DAT_00420bac);
  }
  else if ((uStack_4 & 0x7ff00000) == 0x7ff00000) {
    fscale(in_ST0,(float10)_DAT_00420ba4);
  }
  else if (((unaff_retaddr == 0x27f) || ((unaff_retaddr & 0x20) != 0)) ||
          ((in_FPUStatusWord & 0x20) == 0)) {
    return;
  }
  if (param_2 == 0x1d) {
    FUN_00419890(param_1,0x1d,unaff_retaddr,param_3,param_4,param_5,param_6,param_7);
    return;
  }
  __startOneArgErrorHandling(param_1,param_2,unaff_retaddr,param_3,param_4,param_5);
  return;
}



/* 00419a7c FUN_00419a7c undefined4 __cdecl FUN_00419a7c(int param_1, int param_2, double param_3, double * param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00419a7c(int param_1,int param_2,double param_3,double *param_4)

{
  double dVar1;
  double dVar2;
  int iVar3;
  
  dVar1 = (double)CONCAT44(param_2,param_1);
  if ((double)CONCAT44(param_2,param_1) < _DAT_00420a80) {
    dVar1 = -dVar1;
  }
  dVar2 = _DAT_00428db8;
  if (param_3._4_4_ == 0x7ff00000) {
    if (param_3._0_4_ != 0) {
LAB_00419b07:
      if (param_2 == 0x7ff00000) {
        if (param_1 != 0) {
          return 0;
        }
        if (_DAT_00420a80 < param_3) goto LAB_00419ba2;
        if (param_3 < _DAT_00420a80) goto LAB_00419b39;
      }
      else {
        if (param_2 != -0x100000) {
          return 0;
        }
        if (param_1 != 0) {
          return 0;
        }
        iVar3 = FUN_00419bac(param_3);
        if (_DAT_00420a80 < param_3) {
          dVar2 = _DAT_00428db8;
          if (iVar3 == 1) {
            dVar2 = -_DAT_00428db8;
          }
          goto LAB_00419ba2;
        }
        if (param_3 < _DAT_00420a80) {
          dVar2 = _DAT_00428dd8;
          if (iVar3 != 1) {
            dVar2 = 0.0;
          }
          goto LAB_00419ba2;
        }
      }
      dVar2 = 1.0;
      goto LAB_00419ba2;
    }
    if (_DAT_00420940 < dVar1) goto LAB_00419ba2;
    if (_DAT_00420940 <= dVar1) {
LAB_00419acc:
      *param_4 = _DAT_00428dc0;
      return 1;
    }
  }
  else {
    if (param_3 != -INFINITY) goto LAB_00419b07;
    if (dVar1 <= _DAT_00420940) {
      if (_DAT_00420940 <= dVar1) goto LAB_00419acc;
      goto LAB_00419ba2;
    }
  }
LAB_00419b39:
  dVar2 = 0.0;
LAB_00419ba2:
  *param_4 = dVar2;
  return 0;
}



/* 00419bac FUN_00419bac undefined4 __cdecl FUN_00419bac(double param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_00419bac(double param_1)

{
  double dVar1;
  uint uVar2;
  float10 fVar3;
  undefined4 uVar4;
  
  uVar2 = FUN_00415fe0(SUB84(param_1,0),(uint)((ulonglong)param_1 >> 0x20));
  if ((uVar2 & 0x90) == 0) {
    fVar3 = __frnd(param_1);
    if ((double)fVar3 == param_1) {
      dVar1 = param_1 / _DAT_00420bc8;
      fVar3 = __frnd(dVar1);
      if (fVar3 == (float10)dVar1) {
        uVar4 = 2;
      }
      else {
        uVar4 = 1;
      }
      return uVar4;
    }
  }
  return 0;
}



/* 00419c11 FUN_00419c11 float10 __cdecl FUN_00419c11(int param_1, double param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_00419c11(int param_1,double param_2)

{
  float10 fVar1;
  
  if (DAT_00429540 == 0) {
    fVar1 = FUN_0041a1c6(1,param_1);
    return fVar1;
  }
  _DAT_00468a24 = 0x21;
  FUN_0041a439();
  return (float10)param_2;
}



/* 00419c64 FUN_00419c64 float10 __cdecl FUN_00419c64(uint param_1, uint param_2, undefined8 param_3, double param_4, uint param_5) */

float10 __cdecl
FUN_00419c64(uint param_1,uint param_2,undefined8 param_3,double param_4,uint param_5)

{
  bool bVar1;
  undefined3 extraout_var;
  int iVar2;
  float10 fVar3;
  uint local_5c [14];
  uint local_24;
  
  bVar1 = FUN_00419faf(param_1,&param_4,param_5);
  if (CONCAT31(extraout_var,bVar1) == 0) {
    local_24 = local_24 & 0xfffffffe;
    FUN_00419cfc(local_5c,&param_5,param_1,param_2,&param_3,&param_4);
  }
  iVar2 = FUN_0041a299((byte)param_1);
  if ((DAT_00429540 == 0) && (iVar2 != 0)) {
    fVar3 = FUN_0041a1c6(iVar2,param_2);
    return fVar3;
  }
  FUN_0041a24e(iVar2);
  FUN_0041a439();
  return (float10)param_4;
}



/* 00419cfc FUN_00419cfc undefined __cdecl FUN_00419cfc(uint * param_1, uint * param_2, uint param_3, uint param_4, undefined8 * param_5, undefined8 * param_6) */

void __cdecl
FUN_00419cfc(uint *param_1,uint *param_2,uint param_3,uint param_4,undefined8 *param_5,
            undefined8 *param_6)

{
  uint *puVar1;
  undefined8 *puVar2;
  uint uVar3;
  
  uVar3 = param_3;
  puVar1 = param_2;
  param_1[1] = 0;
  param_1[2] = 0;
  param_1[3] = 0;
  if ((param_3 & 0x10) != 0) {
    param_3 = 0xc000008f;
    param_1[1] = param_1[1] | 1;
  }
  if ((uVar3 & 2) != 0) {
    param_3 = 0xc0000093;
    param_1[1] = param_1[1] | 2;
  }
  if ((uVar3 & 1) != 0) {
    param_3 = 0xc0000091;
    param_1[1] = param_1[1] | 4;
  }
  if ((uVar3 & 4) != 0) {
    param_3 = 0xc000008e;
    param_1[1] = param_1[1] | 8;
  }
  if ((uVar3 & 8) != 0) {
    param_3 = 0xc0000090;
    param_1[1] = param_1[1] | 0x10;
  }
  param_1[2] = (~*param_2 & 1) << 4 | param_1[2] & 0xffffffef;
  param_1[2] = (~*param_2 & 4) << 1 | param_1[2] & 0xfffffff7;
  param_1[2] = ~*param_2 >> 1 & 4 | param_1[2] & 0xfffffffb;
  param_1[2] = ~*param_2 >> 3 & 2 | param_1[2] & 0xfffffffd;
  param_1[2] = ~*param_2 >> 5 & 1 | param_1[2] & 0xfffffffe;
  uVar3 = FUN_0041a41c();
  puVar2 = param_6;
  if ((uVar3 & 1) != 0) {
    param_1[3] = param_1[3] | 0x10;
  }
  if ((uVar3 & 4) != 0) {
    param_1[3] = param_1[3] | 8;
  }
  if ((uVar3 & 8) != 0) {
    param_1[3] = param_1[3] | 4;
  }
  if ((uVar3 & 0x10) != 0) {
    param_1[3] = param_1[3] | 2;
  }
  if ((uVar3 & 0x20) != 0) {
    param_1[3] = param_1[3] | 1;
  }
  uVar3 = *puVar1 & 0xc00;
  if (uVar3 == 0) {
    *param_1 = *param_1 & 0xfffffffc;
  }
  else {
    if (uVar3 == 0x400) {
      uVar3 = *param_1 & 0xfffffffd | 1;
    }
    else {
      if (uVar3 != 0x800) {
        if (uVar3 == 0xc00) {
          *param_1 = *param_1 | 3;
        }
        goto LAB_00419e71;
      }
      uVar3 = *param_1 & 0xfffffffe | 2;
    }
    *param_1 = uVar3;
  }
LAB_00419e71:
  uVar3 = *puVar1 & 0x300;
  if (uVar3 == 0) {
    uVar3 = *param_1 & 0xffffffeb | 8;
LAB_00419ea7:
    *param_1 = uVar3;
  }
  else {
    if (uVar3 == 0x200) {
      uVar3 = *param_1 & 0xffffffe7 | 4;
      goto LAB_00419ea7;
    }
    if (uVar3 == 0x300) {
      *param_1 = *param_1 & 0xffffffe3;
    }
  }
  *param_1 = (param_4 & 0xfff) << 5 | *param_1 & 0xfffe001f;
  param_1[8] = param_1[8] | 1;
  param_1[8] = param_1[8] & 0xffffffe3 | 2;
  *(undefined8 *)(param_1 + 4) = *param_5;
  param_1[0x14] = param_1[0x14] | 1;
  param_1[0x14] = param_1[0x14] & 0xffffffe3 | 2;
  *(undefined8 *)(param_1 + 0x10) = *param_6;
  FUN_0041a42a();
  RaiseException(param_3,0,1,(ULONG_PTR *)&param_1);
  if ((param_1[2] & 0x10) != 0) {
    *puVar1 = *puVar1 & 0xfffffffe;
  }
  if ((param_1[2] & 8) != 0) {
    *puVar1 = *puVar1 & 0xfffffffb;
  }
  if ((param_1[2] & 4) != 0) {
    *puVar1 = *puVar1 & 0xfffffff7;
  }
  if ((param_1[2] & 2) != 0) {
    *puVar1 = *puVar1 & 0xffffffef;
  }
  if ((param_1[2] & 1) != 0) {
    *puVar1 = *puVar1 & 0xffffffdf;
  }
  uVar3 = *param_1 & 3;
  if (uVar3 == 0) {
    *puVar1 = *puVar1 & 0xfffff3ff;
  }
  else {
    if (uVar3 == 1) {
      uVar3 = *puVar1 & 0xfffff7ff | 0x400;
    }
    else {
      if (uVar3 != 2) {
        if (uVar3 == 3) {
          *(byte *)((int)puVar1 + 1) = *(byte *)((int)puVar1 + 1) | 0xc;
        }
        goto LAB_00419f7c;
      }
      uVar3 = *puVar1 & 0xfffffbff | 0x800;
    }
    *puVar1 = uVar3;
  }
LAB_00419f7c:
  uVar3 = *param_1 >> 2 & 7;
  if (uVar3 == 0) {
    uVar3 = *puVar1 & 0xfffff3ff | 0x300;
  }
  else {
    if (uVar3 != 1) {
      if (uVar3 == 2) {
        *puVar1 = *puVar1 & 0xfffff3ff;
      }
      goto LAB_00419fa5;
    }
    uVar3 = *puVar1 & 0xfffff3ff | 0x200;
  }
  *puVar1 = uVar3;
LAB_00419fa5:
  *puVar2 = *(undefined8 *)(param_1 + 0x10);
  return;
}



/* 00419faf FUN_00419faf bool __cdecl FUN_00419faf(uint param_1, double * param_2, uint param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

bool __cdecl FUN_00419faf(uint param_1,double *param_2,uint param_3)

{
  double dVar1;
  bool bVar2;
  uint uVar3;
  bool bVar4;
  float10 fVar5;
  undefined8 local_10;
  int local_8;
  
  uVar3 = param_1 & 0x1f;
  bVar2 = true;
  if (((param_1 & 8) != 0) && ((param_3 & 1) != 0)) {
    FUN_0041a45c();
    uVar3 = param_1 & 0x17;
    goto LAB_0041a1a4;
  }
  if (((param_1 & 4) != 0) && ((param_3 & 4) != 0)) {
    FUN_0041a45c();
    uVar3 = param_1 & 0x1b;
    goto LAB_0041a1a4;
  }
  if (((param_1 & 1) == 0) || ((param_3 & 8) == 0)) {
    if (((param_1 & 2) != 0) && ((param_3 & 0x10) != 0)) {
      bVar4 = (param_1 & 0x10) != 0;
      dVar1 = *param_2;
      if (dVar1 != _DAT_00420a80) {
        fVar5 = FUN_0041a35b(SUB84(dVar1,0),(uint)((ulonglong)dVar1 >> 0x20),&local_8);
        local_8 = local_8 + -0x600;
        if (local_8 < -0x432) {
          local_10 = 0.0;
          bVar4 = bVar2;
        }
        else {
          local_10 = (double)(ulonglong)
                             (SUB87((double)fVar5,0) & 0xfffffffffffff | 0x10000000000000);
          if (local_8 < -0x3fd) {
            local_8 = -0x3fd - local_8;
            do {
              if ((((ulonglong)local_10 & 1) != 0) && (!bVar4)) {
                bVar4 = bVar2;
              }
              uVar3 = (uint)local_10 >> 1;
              if (((ulonglong)local_10 & 0x100000000) != 0) {
                local_10._3_1_ = (byte)((ulonglong)local_10 >> 0x18) >> 1;
                local_10._0_3_ = (undefined3)uVar3;
                local_10._0_4_ = CONCAT13(local_10._3_1_,(undefined3)local_10) | 0x80000000;
                uVar3 = (uint)local_10;
              }
              local_10._0_4_ = uVar3;
              local_10 = (double)CONCAT44(local_10._4_4_ >> 1,(uint)local_10);
              local_8 = local_8 + -1;
            } while (local_8 != 0);
          }
          if ((double)fVar5 < _DAT_00420a80) {
            local_10 = -local_10;
          }
        }
        *param_2 = local_10;
        bVar2 = bVar4;
      }
      if (bVar2) {
        FUN_0041a45c();
      }
      uVar3 = param_1 & 0x1d;
    }
    goto LAB_0041a1a4;
  }
  FUN_0041a45c();
  uVar3 = param_3 & 0xc00;
  dVar1 = _DAT_00428db8;
  if (uVar3 == 0) {
    if (*param_2 <= _DAT_00420a80) {
      dVar1 = -_DAT_00428db8;
    }
LAB_0041a0c4:
    *param_2 = dVar1;
  }
  else {
    if (uVar3 == 0x400) {
      dVar1 = _DAT_00428dc8;
      if (*param_2 <= _DAT_00420a80) {
        dVar1 = -_DAT_00428db8;
      }
      goto LAB_0041a0c4;
    }
    if (uVar3 == 0x800) {
      if (*param_2 <= _DAT_00420a80) {
        dVar1 = -_DAT_00428dc8;
      }
      goto LAB_0041a0c4;
    }
    if (uVar3 == 0xc00) {
      dVar1 = _DAT_00428dc8;
      if (*param_2 <= _DAT_00420a80) {
        dVar1 = -_DAT_00428dc8;
      }
      goto LAB_0041a0c4;
    }
  }
  uVar3 = param_1 & 0x1e;
LAB_0041a1a4:
  if (((param_1 & 0x10) != 0) && ((param_3 & 0x20) != 0)) {
    FUN_0041a45c();
    uVar3 = uVar3 & 0xffffffef;
  }
  return uVar3 == 0;
}



/* 0041a1c6 FUN_0041a1c6 float10 __cdecl FUN_0041a1c6(int param_1, int param_2) */

float10 __cdecl FUN_0041a1c6(int param_1,int param_2)

{
  int iVar1;
  undefined4 in_stack_0000001c;
  undefined4 in_stack_00000020;
  
  iVar1 = FUN_0041a274(param_2);
  if (iVar1 != 0) {
    FUN_0041a439();
    iVar1 = FUN_0041d97b();
    if (iVar1 == 0) {
      FUN_0041a24e(param_1);
    }
    return (float10)(double)CONCAT44(in_stack_00000020,in_stack_0000001c);
  }
  FUN_0041a439();
  FUN_0041a24e(param_1);
  return (float10)(double)CONCAT44(in_stack_00000020,in_stack_0000001c);
}



/* 0041a24e FUN_0041a24e undefined __cdecl FUN_0041a24e(int param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0041a24e(int param_1)

{
  if (param_1 == 1) {
    _DAT_00468a24 = 0x21;
  }
  else if ((1 < param_1) && (param_1 < 4)) {
    _DAT_00468a24 = 0x22;
    return;
  }
  return;
}



/* 0041a274 FUN_0041a274 undefined4 __cdecl FUN_0041a274(int param_1) */

undefined4 __cdecl FUN_0041a274(int param_1)

{
  int *piVar1;
  int iVar2;
  
  iVar2 = 0;
  piVar1 = &DAT_00428ce0;
  do {
    if (*piVar1 == param_1) {
      return *(undefined4 *)(iVar2 * 8 + 0x428ce4);
    }
    piVar1 = piVar1 + 2;
    iVar2 = iVar2 + 1;
  } while ((int)piVar1 < 0x428db8);
  return 0;
}



/* 0041a299 FUN_0041a299 int __cdecl FUN_0041a299(byte param_1) */

int __cdecl FUN_0041a299(byte param_1)

{
  undefined4 uStack_4;
  
  if ((param_1 & 0x20) == 0) {
    if ((param_1 & 8) == 0) {
      if ((param_1 & 4) == 0) {
        if ((param_1 & 1) == 0) {
          return (param_1 & 2) << 1;
        }
        uStack_4 = 3;
      }
      else {
        uStack_4 = 2;
      }
    }
    else {
      uStack_4 = 1;
    }
  }
  else {
    uStack_4 = 5;
  }
  return uStack_4;
}



/* 0041a2c6 __frnd float10 __cdecl __frnd(double param_1) */

/* Library Function - Single Match
    __frnd
   
   Libraries: Visual Studio 2008 Release, Visual Studio 2010 Release, Visual Studio 2012 Release,
   Visual Studio 2019 Release */

float10 __cdecl __frnd(double param_1)

{
  return (float10)ROUND(param_1);
}



/* 0041a2d8 FUN_0041a2d8 float10 __cdecl FUN_0041a2d8(undefined8 param_1, short param_2) */

float10 __cdecl FUN_0041a2d8(undefined8 param_1,short param_2)

{
  undefined8 local_c;
  
  local_c = (double)CONCAT26((param_2 + 0x3fe) * 0x10 | param_1._6_2_ & 0x800f,(int6)param_1);
  return (float10)local_c;
}



/* 0041a301 FUN_0041a301 undefined4 __cdecl FUN_0041a301(int param_1, uint param_2) */

undefined4 __cdecl FUN_0041a301(int param_1,uint param_2)

{
  undefined4 uStack_8;
  
  if (param_2 == 0x7ff00000) {
    if (param_1 == 0) {
      return 1;
    }
  }
  else if ((param_2 == 0xfff00000) && (param_1 == 0)) {
    return 2;
  }
  if ((param_2._2_2_ & 0x7ff8) == 0x7ff8) {
    uStack_8 = 3;
  }
  else {
    if (((param_2._2_2_ & 0x7ff8) != 0x7ff0) || (((param_2 & 0x7ffff) == 0 && (param_1 == 0)))) {
      return 0;
    }
    uStack_8 = 4;
  }
  return uStack_8;
}



/* 0041a35b FUN_0041a35b float10 __cdecl FUN_0041a35b(uint param_1, uint param_2, int * param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

float10 __cdecl FUN_0041a35b(uint param_1,uint param_2,int *param_3)

{
  ushort uVar1;
  int iVar2;
  bool bVar3;
  int iVar4;
  float10 fVar5;
  undefined8 local_c;
  
  if ((double)CONCAT17(param_2._3_1_,CONCAT16(param_2._2_1_,CONCAT24((ushort)param_2,param_1))) ==
      _DAT_00420a80) {
    iVar4 = 0;
    local_c = 0.0;
  }
  else if (((param_2 & 0x7ff00000) == 0) && (((param_2 & 0xfffff) != 0 || (param_1 != 0)))) {
    iVar4 = -0x3fd;
    if (_DAT_00420a80 <=
        (double)CONCAT17(param_2._3_1_,CONCAT16(param_2._2_1_,CONCAT24((ushort)param_2,param_1)))) {
      bVar3 = false;
    }
    else {
      bVar3 = true;
    }
    while ((param_2._2_1_ & 0x10) == 0) {
      iVar2 = CONCAT13(param_2._3_1_,CONCAT12(param_2._2_1_,(ushort)param_2)) << 1;
      param_2._0_2_ = (ushort)iVar2;
      param_2._2_1_ = (byte)((uint)iVar2 >> 0x10);
      param_2._3_1_ = (byte)((uint)iVar2 >> 0x18);
      if ((param_1 & 0x80000000) != 0) {
        param_2._0_2_ = (ushort)param_2 | 1;
      }
      param_1 = param_1 << 1;
      iVar4 = iVar4 + -1;
    }
    uVar1 = CONCAT11(param_2._3_1_,param_2._2_1_) & 0xffef;
    param_2._2_1_ = (byte)uVar1;
    param_2._3_1_ = (byte)(uVar1 >> 8);
    if (bVar3) {
      param_2._3_1_ = param_2._3_1_ | 0x80;
    }
    fVar5 = FUN_0041a2d8(CONCAT17(param_2._3_1_,
                                  CONCAT16(param_2._2_1_,CONCAT24((ushort)param_2,param_1))),0);
    local_c = (double)fVar5;
  }
  else {
    fVar5 = FUN_0041a2d8(CONCAT17(param_2._3_1_,
                                  CONCAT16(param_2._2_1_,CONCAT24((ushort)param_2,param_1))),0);
    local_c = (double)fVar5;
    iVar4 = (short)((ushort)(param_2 >> 0x14) & 0x7ff) + -0x3fe;
  }
  *param_3 = iVar4;
  return (float10)local_c;
}



/* 0041a41c FUN_0041a41c int __stdcall FUN_0041a41c(void) */

int FUN_0041a41c(void)

{
  short in_FPUStatusWord;
  
  return (int)in_FPUStatusWord;
}



/* 0041a42a FUN_0041a42a int __stdcall FUN_0041a42a(void) */

int FUN_0041a42a(void)

{
  short in_FPUStatusWord;
  
  return (int)in_FPUStatusWord;
}



/* 0041a439 FUN_0041a439 int __stdcall FUN_0041a439(void) */

int FUN_0041a439(void)

{
  short in_FPUControlWord;
  
  return (int)in_FPUControlWord;
}



/* 0041a45c FUN_0041a45c undefined __stdcall FUN_0041a45c(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0041a45c(void)

{
  return;
}



/* 0041a4b2 FUN_0041a4b2 undefined4 __cdecl FUN_0041a4b2(undefined4 param_1) */

undefined4 __cdecl FUN_0041a4b2(undefined4 param_1)

{
  int iVar1;
  
  if (DAT_004689d8 != (code *)0x0) {
    iVar1 = (*DAT_004689d8)(param_1);
    if (iVar1 != 0) {
      return 1;
    }
  }
  return 0;
}



/* 0041a4d0 FUN_0041a4d0 uint * __cdecl FUN_0041a4d0(uint * param_1, uint * param_2) */

uint * __cdecl FUN_0041a4d0(uint *param_1,uint *param_2)

{
  byte bVar1;
  uint uVar2;
  uint uVar3;
  uint *puVar4;
  
  puVar4 = param_1;
  while (((uint)param_2 & 3) != 0) {
    bVar1 = (byte)*param_2;
    uVar3 = (uint)bVar1;
    param_2 = (uint *)((int)param_2 + 1);
    if (bVar1 == 0) goto LAB_0041a5b8;
    *(byte *)puVar4 = bVar1;
    puVar4 = (uint *)((int)puVar4 + 1);
  }
  do {
    uVar2 = *param_2;
    uVar3 = *param_2;
    param_2 = param_2 + 1;
    if (((uVar2 ^ 0xffffffff ^ uVar2 + 0x7efefeff) & 0x81010100) != 0) {
      if ((char)uVar3 == '\0') {
LAB_0041a5b8:
        *(byte *)puVar4 = (byte)uVar3;
        return param_1;
      }
      if ((char)(uVar3 >> 8) == '\0') {
        *(short *)puVar4 = (short)uVar3;
        return param_1;
      }
      if ((uVar3 & 0xff0000) == 0) {
        *(short *)puVar4 = (short)uVar3;
        *(byte *)((int)puVar4 + 2) = 0;
        return param_1;
      }
      if ((uVar3 & 0xff000000) == 0) {
        *puVar4 = uVar3;
        return param_1;
      }
    }
    *puVar4 = uVar3;
    puVar4 = puVar4 + 1;
  } while( true );
}



/* 0041a4e0 FUN_0041a4e0 uint * __cdecl FUN_0041a4e0(uint * param_1, uint * param_2) */

uint * __cdecl FUN_0041a4e0(uint *param_1,uint *param_2)

{
  byte bVar1;
  uint uVar2;
  uint *puVar3;
  uint uVar4;
  uint *puVar5;
  
  puVar3 = param_1;
  do {
    if (((uint)puVar3 & 3) == 0) goto LAB_0041a4fc;
    uVar4 = *puVar3;
    puVar3 = (uint *)((int)puVar3 + 1);
  } while ((byte)uVar4 != 0);
  goto LAB_0041a52f;
  while( true ) {
    if ((uVar4 & 0xff0000) == 0) {
      puVar5 = (uint *)((int)puVar5 + 2);
      goto joined_r0x0041a54b;
    }
    if ((uVar4 & 0xff000000) == 0) break;
LAB_0041a4fc:
    do {
      puVar5 = puVar3;
      puVar3 = puVar5 + 1;
    } while (((*puVar5 ^ 0xffffffff ^ *puVar5 + 0x7efefeff) & 0x81010100) == 0);
    uVar4 = *puVar5;
    if ((char)uVar4 == '\0') goto joined_r0x0041a54b;
    if ((char)(uVar4 >> 8) == '\0') {
      puVar5 = (uint *)((int)puVar5 + 1);
      goto joined_r0x0041a54b;
    }
  }
LAB_0041a52f:
  puVar5 = (uint *)((int)puVar3 + -1);
joined_r0x0041a54b:
  do {
    if (((uint)param_2 & 3) == 0) {
      do {
        uVar2 = *param_2;
        uVar4 = *param_2;
        param_2 = param_2 + 1;
        if (((uVar2 ^ 0xffffffff ^ uVar2 + 0x7efefeff) & 0x81010100) != 0) {
          if ((char)uVar4 == '\0') {
LAB_0041a5b8:
            *(byte *)puVar5 = (byte)uVar4;
            return param_1;
          }
          if ((char)(uVar4 >> 8) == '\0') {
            *(short *)puVar5 = (short)uVar4;
            return param_1;
          }
          if ((uVar4 & 0xff0000) == 0) {
            *(short *)puVar5 = (short)uVar4;
            *(byte *)((int)puVar5 + 2) = 0;
            return param_1;
          }
          if ((uVar4 & 0xff000000) == 0) {
            *puVar5 = uVar4;
            return param_1;
          }
        }
        *puVar5 = uVar4;
        puVar5 = puVar5 + 1;
      } while( true );
    }
    bVar1 = (byte)*param_2;
    uVar4 = (uint)bVar1;
    param_2 = (uint *)((int)param_2 + 1);
    if (bVar1 == 0) goto LAB_0041a5b8;
    *(byte *)puVar5 = bVar1;
    puVar5 = (uint *)((int)puVar5 + 1);
  } while( true );
}



/* 0041a5c0 _strlen size_t __cdecl _strlen(char * _Str) */

/* Library Function - Single Match
    _strlen
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

size_t __cdecl _strlen(char *_Str)

{
  uint uVar1;
  uint *puVar2;
  uint *puVar3;
  
  puVar2 = (uint *)_Str;
  do {
    if (((uint)puVar2 & 3) == 0) goto LAB_0041a5e0;
    uVar1 = *puVar2;
    puVar2 = (uint *)((int)puVar2 + 1);
  } while ((char)uVar1 != '\0');
LAB_0041a613:
  return (size_t)((int)puVar2 + (-1 - (int)_Str));
LAB_0041a5e0:
  do {
    do {
      puVar3 = puVar2;
      puVar2 = puVar3 + 1;
    } while (((*puVar3 ^ 0xffffffff ^ *puVar3 + 0x7efefeff) & 0x81010100) == 0);
    uVar1 = *puVar3;
    if ((char)uVar1 == '\0') {
      return (int)puVar3 - (int)_Str;
    }
    if ((char)(uVar1 >> 8) == '\0') {
      return (size_t)((int)puVar3 + (1 - (int)_Str));
    }
    if ((uVar1 & 0xff0000) == 0) {
      return (size_t)((int)puVar3 + (2 - (int)_Str));
    }
  } while ((uVar1 & 0xff000000) != 0);
  goto LAB_0041a613;
}



/* 0041a640 __strcmpi int __cdecl __strcmpi(char * _Str1, char * _Str2) */

/* Library Function - Single Match
    __strcmpi
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

int __cdecl __strcmpi(char *_Str1,char *_Str2)

{
  char cVar1;
  byte bVar2;
  byte bVar3;
  byte bVar4;
  char cVar5;
  uint uVar7;
  void *in_ECX;
  void *this;
  void *extraout_ECX;
  uint uVar8;
  int iVar6;
  
  if (DAT_00468a0c == 0) {
    bVar4 = 0xff;
    do {
      do {
        cVar5 = '\0';
        if (bVar4 == 0) goto LAB_0041a68e;
        bVar4 = *_Str2;
        _Str2 = _Str2 + 1;
        bVar3 = *_Str1;
        _Str1 = _Str1 + 1;
      } while (bVar3 == bVar4);
      bVar2 = bVar4 + 0xbf + (-((byte)(bVar4 + 0xbf) < 0x1a) & 0x20U) + 0x41;
      bVar3 = bVar3 + 0xbf;
      bVar4 = bVar3 + (-(bVar3 < 0x1a) & 0x20U) + 0x41;
    } while (bVar4 == bVar2);
    cVar5 = (bVar4 < bVar2) * -2 + '\x01';
LAB_0041a68e:
    iVar6 = (int)cVar5;
  }
  else {
    uVar7 = 0xff;
    uVar8 = 0;
    do {
      do {
        if ((char)uVar7 == '\0') {
          return uVar7;
        }
        cVar5 = *_Str2;
        uVar7 = CONCAT31((int3)(uVar7 >> 8),cVar5);
        _Str2 = _Str2 + 1;
        cVar1 = *_Str1;
        uVar8 = CONCAT31((int3)(uVar8 >> 8),cVar1);
        _Str1 = _Str1 + 1;
      } while (cVar5 == cVar1);
      uVar8 = FUN_0041bd80(in_ECX,uVar8);
      uVar7 = FUN_0041bd80(this,uVar7);
      in_ECX = extraout_ECX;
    } while ((byte)uVar8 == (byte)uVar7);
    uVar7 = (uint)((byte)uVar8 < (byte)uVar7);
    iVar6 = (1 - uVar7) - (uint)(uVar7 != 0);
  }
  return iVar6;
}



/* 0041a6cc FUN_0041a6cc undefined * __cdecl FUN_0041a6cc(int * param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined * __cdecl FUN_0041a6cc(int *param_1)

{
  int iVar1;
  bool bVar2;
  undefined *puVar3;
  int iVar4;
  int iVar5;
  int *piVar6;
  int *piVar7;
  
  bVar2 = false;
  iVar1 = *param_1;
  if (iVar1 < 0) {
    puVar3 = (undefined *)0x0;
  }
  else {
    iVar4 = iVar1 % 0x7861f80;
    iVar1 = (iVar1 / 0x7861f80) * 4;
    _DAT_004689f4 = iVar1 + 0x46;
    iVar5 = iVar4;
    if (0x1e1337f < iVar4) {
      iVar5 = iVar4 + -0x1e13380;
      _DAT_004689f4 = iVar1 + 0x47;
      if (0x1e1337f < iVar5) {
        iVar5 = iVar4 + -0x3c26700;
        _DAT_004689f4 = iVar1 + 0x48;
        if (iVar5 < 0x1e28500) {
          bVar2 = true;
        }
        else {
          _DAT_004689f4 = iVar1 + 0x49;
          iVar5 = iVar4 + -0x5a4ec00;
        }
      }
    }
    _DAT_004689fc = iVar5 / 0x15180;
    piVar6 = (int *)&DAT_004290a0;
    if (!bVar2) {
      piVar6 = (int *)&DAT_004290d4;
    }
    _DAT_004689f0 = 1;
    piVar7 = piVar6;
    while (piVar7 = piVar7 + 1, *piVar7 < _DAT_004689fc) {
      _DAT_004689f0 = _DAT_004689f0 + 1;
    }
    _DAT_004689f0 = _DAT_004689f0 + -1;
    _DAT_004689ec = _DAT_004689fc - piVar6[_DAT_004689f0];
    _DAT_004689f8 = (*param_1 / 0x15180 + 4) % 7;
    _DAT_004689e8 = (iVar5 % 0x15180) / 0xe10;
    _DAT_004689e0 = (iVar5 % 0x15180) % 0xe10;
    _DAT_004689e4 = _DAT_004689e0 / 0x3c;
    _DAT_004689e0 = _DAT_004689e0 % 0x3c;
    _DAT_00468a00 = 0;
    puVar3 = &DAT_004689e0;
  }
  return puVar3;
}



/* 0041a7c5 FUN_0041a7c5 int __thiscall FUN_0041a7c5(void * this, byte * param_1) */

int __thiscall FUN_0041a7c5(void *this,byte *param_1)

{
  uint uVar1;
  uint uVar2;
  int iVar3;
  uint uVar4;
  byte *pbVar5;
  undefined *puVar6;
  
  while( true ) {
    if (DAT_004293a0 < 2) {
      uVar1 = (byte)PTR_DAT_00428e00[(uint)*param_1 * 2] & 8;
      this = PTR_DAT_00428e00;
    }
    else {
      puVar6 = (undefined *)0x8;
      uVar1 = FUN_0041bd0b(this,(uint)*param_1,8);
      this = puVar6;
    }
    if (uVar1 == 0) break;
    param_1 = param_1 + 1;
  }
  uVar1 = (uint)*param_1;
  pbVar5 = param_1 + 1;
  if ((uVar1 == 0x2d) || (uVar4 = uVar1, uVar1 == 0x2b)) {
    uVar4 = (uint)*pbVar5;
    pbVar5 = param_1 + 2;
  }
  iVar3 = 0;
  while( true ) {
    if (DAT_004293a0 < 2) {
      uVar2 = (byte)PTR_DAT_00428e00[uVar4 * 2] & 4;
    }
    else {
      puVar6 = (undefined *)0x4;
      uVar2 = FUN_0041bd0b(this,uVar4,4);
      this = puVar6;
    }
    if (uVar2 == 0) break;
    iVar3 = (uVar4 - 0x30) + iVar3 * 10;
    uVar4 = (uint)*pbVar5;
    pbVar5 = pbVar5 + 1;
  }
  if (uVar1 == 0x2d) {
    iVar3 = -iVar3;
  }
  return iVar3;
}



/* 0041a850 _strncpy char * __cdecl _strncpy(char * _Dest, char * _Source, size_t _Count) */

/* Library Function - Single Match
    _strncpy
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

char * __cdecl _strncpy(char *_Dest,char *_Source,size_t _Count)

{
  uint uVar1;
  uint uVar2;
  char cVar3;
  uint uVar4;
  uint *puVar5;
  
  if (_Count == 0) {
    return _Dest;
  }
  puVar5 = (uint *)_Dest;
  if (((uint)_Source & 3) != 0) {
    while( true ) {
      uVar4 = *(uint *)_Source;
      _Source = (char *)((int)_Source + 1);
      *(char *)puVar5 = (char)uVar4;
      puVar5 = (uint *)((int)puVar5 + 1);
      _Count = _Count - 1;
      if (_Count == 0) {
        return _Dest;
      }
      if ((char)uVar4 == '\0') break;
      if (((uint)_Source & 3) == 0) {
        uVar4 = _Count >> 2;
        goto joined_r0x0041a88e;
      }
    }
    do {
      if (((uint)puVar5 & 3) == 0) {
        uVar4 = _Count >> 2;
        cVar3 = '\0';
        if (uVar4 == 0) goto LAB_0041a8cb;
        goto LAB_0041a939;
      }
      *(char *)puVar5 = '\0';
      puVar5 = (uint *)((int)puVar5 + 1);
      _Count = _Count - 1;
    } while (_Count != 0);
    return _Dest;
  }
  uVar4 = _Count >> 2;
  if (uVar4 != 0) {
    do {
      uVar1 = *(uint *)_Source;
      uVar2 = *(uint *)_Source;
      _Source = (char *)((int)_Source + 4);
      if (((uVar1 ^ 0xffffffff ^ uVar1 + 0x7efefeff) & 0x81010100) != 0) {
        if ((char)uVar2 == '\0') {
          *puVar5 = 0;
joined_r0x0041a935:
          while( true ) {
            uVar4 = uVar4 - 1;
            puVar5 = puVar5 + 1;
            if (uVar4 == 0) break;
LAB_0041a939:
            *puVar5 = 0;
          }
          cVar3 = '\0';
          _Count = _Count & 3;
          if (_Count != 0) goto LAB_0041a8cb;
          return _Dest;
        }
        if ((char)(uVar2 >> 8) == '\0') {
          *puVar5 = uVar2 & 0xff;
          goto joined_r0x0041a935;
        }
        if ((uVar2 & 0xff0000) == 0) {
          *puVar5 = uVar2 & 0xffff;
          goto joined_r0x0041a935;
        }
        if ((uVar2 & 0xff000000) == 0) {
          *puVar5 = uVar2;
          goto joined_r0x0041a935;
        }
      }
      *puVar5 = uVar2;
      puVar5 = puVar5 + 1;
      uVar4 = uVar4 - 1;
joined_r0x0041a88e:
    } while (uVar4 != 0);
    _Count = _Count & 3;
    if (_Count == 0) {
      return _Dest;
    }
  }
  do {
    cVar3 = (char)*(uint *)_Source;
    _Source = (char *)((int)_Source + 1);
    *(char *)puVar5 = cVar3;
    puVar5 = (uint *)((int)puVar5 + 1);
    if (cVar3 == '\0') {
      while (_Count = _Count - 1, _Count != 0) {
LAB_0041a8cb:
        *(char *)puVar5 = cVar3;
        puVar5 = (uint *)((int)puVar5 + 1);
      }
      return _Dest;
    }
    _Count = _Count - 1;
  } while (_Count != 0);
  return _Dest;
}



/* 0041a950 _strcmp int __cdecl _strcmp(char * _Str1, char * _Str2) */

/* Library Function - Single Match
    _strcmp
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

int __cdecl _strcmp(char *_Str1,char *_Str2)

{
  undefined2 uVar1;
  undefined4 uVar2;
  byte bVar3;
  byte bVar4;
  bool bVar5;
  
  if (((uint)_Str1 & 3) != 0) {
    if (((uint)_Str1 & 1) != 0) {
      bVar4 = *_Str1;
      _Str1 = _Str1 + 1;
      bVar5 = bVar4 < (byte)*_Str2;
      if (bVar4 != *_Str2) goto LAB_0041a994;
      _Str2 = _Str2 + 1;
      if (bVar4 == 0) {
        return 0;
      }
      if (((uint)_Str1 & 2) == 0) goto LAB_0041a960;
    }
    uVar1 = *(undefined2 *)_Str1;
    _Str1 = _Str1 + 2;
    bVar4 = (byte)uVar1;
    bVar5 = bVar4 < (byte)*_Str2;
    if (bVar4 != *_Str2) goto LAB_0041a994;
    if (bVar4 == 0) {
      return 0;
    }
    bVar4 = (byte)((ushort)uVar1 >> 8);
    bVar5 = bVar4 < (byte)_Str2[1];
    if (bVar4 != _Str2[1]) goto LAB_0041a994;
    if (bVar4 == 0) {
      return 0;
    }
    _Str2 = _Str2 + 2;
  }
LAB_0041a960:
  while( true ) {
    uVar2 = *(undefined4 *)_Str1;
    bVar4 = (byte)uVar2;
    bVar5 = bVar4 < (byte)*_Str2;
    if (bVar4 != *_Str2) break;
    if (bVar4 == 0) {
      return 0;
    }
    bVar4 = (byte)((uint)uVar2 >> 8);
    bVar5 = bVar4 < (byte)_Str2[1];
    if (bVar4 != _Str2[1]) break;
    if (bVar4 == 0) {
      return 0;
    }
    bVar4 = (byte)((uint)uVar2 >> 0x10);
    bVar5 = bVar4 < (byte)_Str2[2];
    if (bVar4 != _Str2[2]) break;
    bVar3 = (byte)((uint)uVar2 >> 0x18);
    if (bVar4 == 0) {
      return 0;
    }
    bVar5 = bVar3 < (byte)_Str2[3];
    if (bVar3 != _Str2[3]) break;
    _Str2 = _Str2 + 4;
    _Str1 = _Str1 + 4;
    if (bVar3 == 0) {
      return 0;
    }
  }
LAB_0041a994:
  return (uint)bVar5 * -2 + 1;
}



/* 0041a9d4 FUN_0041a9d4 int __cdecl FUN_0041a9d4(uchar * param_1) */

int __cdecl FUN_0041a9d4(uchar *param_1)

{
  int iVar1;
  size_t _MaxCount;
  size_t sVar2;
  int *piVar3;
  
  if (((DAT_00468e08 != 0) &&
      ((DAT_00468a4c != (int *)0x0 ||
       (((DAT_00468a54 != 0 && (iVar1 = FUN_0041d9f3(), iVar1 == 0)) && (DAT_00468a4c != (int *)0x0)
        ))))) && (piVar3 = DAT_00468a4c, param_1 != (uchar *)0x0)) {
    _MaxCount = _strlen((char *)param_1);
    for (; (char *)*piVar3 != (char *)0x0; piVar3 = piVar3 + 1) {
      sVar2 = _strlen((char *)*piVar3);
      if (((_MaxCount < sVar2) && (((uchar *)*piVar3)[_MaxCount] == '=')) &&
         (iVar1 = __mbsnbicoll((uchar *)*piVar3,param_1,_MaxCount), iVar1 == 0)) {
        return *piVar3 + 1 + _MaxCount;
      }
    }
  }
  return 0;
}



/* 0041aa51 FUN_0041aa51 int __cdecl FUN_0041aa51(int param_1, int param_2, int param_3, int param_4, int param_5, int param_6, int param_7) */

int __cdecl
FUN_0041aa51(int param_1,int param_2,int param_3,int param_4,int param_5,int param_6,int param_7)

{
  bool bVar1;
  undefined3 extraout_var;
  int iVar2;
  uint uVar3;
  int iVar4;
  int local_28 [2];
  int local_20;
  int local_18;
  uint local_14;
  int local_c;
  
  uVar3 = param_1 - 0x76c;
  if (((int)uVar3 < 0x46) || (0x8a < (int)uVar3)) {
    iVar2 = -1;
  }
  else {
    iVar4 = *(int *)(&DAT_004290d0 + param_2 * 4) + param_3;
    if (((uVar3 & 3) == 0) && (2 < param_2)) {
      iVar4 = iVar4 + 1;
    }
    FUN_004155be();
    local_20 = param_4;
    local_18 = param_2 + -1;
    iVar2 = ((param_4 + (uVar3 * 0x16d + iVar4 + (param_1 + -0x76d >> 2)) * 0x18) * 0x3c + param_5)
            * 0x3c + DAT_0042900c + 0x7c558180 + param_6;
    if ((param_7 == 1) ||
       (((param_7 == -1 && (DAT_00429010 != 0)) &&
        (local_14 = uVar3, local_c = iVar4, bVar1 = FUN_00415831(local_28),
        CONCAT31(extraout_var,bVar1) != 0)))) {
      iVar2 = iVar2 + DAT_00429014;
    }
  }
  return iVar2;
}



/* 0041ab13 FUN_0041ab13 undefined __stdcall FUN_0041ab13(void) */

void FUN_0041ab13(void)

{
  if (PTR_FUN_00426860 != (undefined *)0x0) {
    (*(code *)PTR_FUN_00426860)();
  }
  FUN_0041abfb((undefined4 *)&DAT_00422008,(undefined4 *)&DAT_00422014);
  FUN_0041abfb((undefined4 *)&DAT_00422000,(undefined4 *)&DAT_00422004);
  return;
}



/* 0041ab40 FUN_0041ab40 undefined __cdecl FUN_0041ab40(UINT param_1) */

void __cdecl FUN_0041ab40(UINT param_1)

{
  FUN_0041ab62(param_1,0,0);
  return;
}



/* 0041ab51 __exit noreturn void __cdecl __exit(int _Code) */

/* Library Function - Single Match
    __exit
   
   Library: Visual Studio 2003 Release */

void __cdecl __exit(int _Code)

{
  FUN_0041ab62(_Code,1,0);
  return;
}



/* 0041ab62 FUN_0041ab62 undefined __cdecl FUN_0041ab62(UINT param_1, int param_2, int param_3) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0041ab62(UINT param_1,int param_2,int param_3)

{
  HANDLE hProcess;
  undefined4 *puVar1;
  UINT uExitCode;
  
  if (DAT_00468a6c == 1) {
    uExitCode = param_1;
    hProcess = GetCurrentProcess();
    TerminateProcess(hProcess,uExitCode);
  }
  _DAT_00468a68 = 1;
  DAT_00468a64 = (undefined1)param_3;
  if (param_2 == 0) {
    if ((DAT_00468e14 != (undefined4 *)0x0) &&
       (puVar1 = (undefined4 *)(DAT_00468e10 - 4), DAT_00468e14 <= puVar1)) {
      do {
        if ((code *)*puVar1 != (code *)0x0) {
          (*(code *)*puVar1)();
        }
        puVar1 = puVar1 + -1;
      } while (DAT_00468e14 <= puVar1);
    }
    FUN_0041abfb((undefined4 *)&DAT_00422018,(undefined4 *)&DAT_00422020);
  }
  FUN_0041abfb((undefined4 *)&DAT_00422024,(undefined4 *)&DAT_00422028);
  if (param_3 != 0) {
    return;
  }
  DAT_00468a6c = 1;
                    /* WARNING: Subroutine does not return */
  ExitProcess(param_1);
}



/* 0041abfb FUN_0041abfb undefined __cdecl FUN_0041abfb(undefined4 * param_1, undefined4 * param_2) */

void __cdecl FUN_0041abfb(undefined4 *param_1,undefined4 *param_2)

{
  for (; param_1 < param_2; param_1 = param_1 + 1) {
    if ((code *)*param_1 != (code *)0x0) {
      (*(code *)*param_1)();
    }
  }
  return;
}



/* 0041ac15 FUN_0041ac15 undefined __cdecl FUN_0041ac15(uint param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void __cdecl FUN_0041ac15(uint param_1)

{
  uint *puVar1;
  int iVar2;
  
  iVar2 = 0;
  DAT_00468a28 = param_1;
  puVar1 = &DAT_00429108;
  do {
    if (param_1 == *puVar1) {
      _DAT_00468a24 = *(undefined4 *)(iVar2 * 8 + 0x42910c);
      return;
    }
    puVar1 = puVar1 + 2;
    iVar2 = iVar2 + 1;
  } while (puVar1 < &DAT_00429270);
  if ((0x12 < param_1) && (param_1 < 0x25)) {
    _DAT_00468a24 = 0xd;
    return;
  }
  if ((param_1 < 0xbc) || (_DAT_00468a24 = 8, 0xca < param_1)) {
    _DAT_00468a24 = 0x16;
  }
  return;
}



/* 0041ac7c FUN_0041ac7c int __stdcall FUN_0041ac7c(void) */

int FUN_0041ac7c(void)

{
  undefined4 *puVar1;
  undefined4 *puVar2;
  int *piVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  
  iVar4 = -1;
  iVar6 = 0;
  iVar5 = 0;
  piVar3 = &DAT_00468e20;
  do {
    puVar2 = (undefined4 *)*piVar3;
    if (puVar2 == (undefined4 *)0x0) {
      puVar2 = _malloc(0x100);
      if (puVar2 != (undefined4 *)0x0) {
        DAT_00468f20 = DAT_00468f20 + 0x20;
        (&DAT_00468e20)[iVar6] = puVar2;
        puVar1 = puVar2;
        for (; puVar2 < puVar1 + 0x40; puVar2 = puVar2 + 2) {
          *(undefined1 *)(puVar2 + 1) = 0;
          *puVar2 = 0xffffffff;
          *(undefined1 *)((int)puVar2 + 5) = 10;
          puVar1 = (undefined4 *)(&DAT_00468e20)[iVar6];
        }
        iVar4 = iVar6 << 5;
      }
      return iVar4;
    }
    puVar1 = puVar2 + 0x40;
    for (; puVar2 < puVar1; puVar2 = puVar2 + 2) {
      if ((*(byte *)(puVar2 + 1) & 1) == 0) {
        *puVar2 = 0xffffffff;
        iVar4 = ((int)puVar2 - *piVar3 >> 3) + iVar5;
        if (iVar4 != -1) {
          return iVar4;
        }
        break;
      }
    }
    piVar3 = piVar3 + 1;
    iVar6 = iVar6 + 1;
    iVar5 = iVar5 + 0x20;
    if (0x468f1f < (int)piVar3) {
      return iVar4;
    }
  } while( true );
}



/* 0041ad11 FUN_0041ad11 undefined4 __cdecl FUN_0041ad11(uint param_1, HANDLE param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_0041ad11(uint param_1,HANDLE param_2)

{
  int iVar1;
  DWORD nStdHandle;
  
  if (param_1 < DAT_00468f20) {
    iVar1 = (param_1 & 0x1f) * 8;
    if (*(int *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar1) == -1) {
      if (DAT_00426964 == 1) {
        if (param_1 == 0) {
          nStdHandle = 0xfffffff6;
        }
        else if (param_1 == 1) {
          nStdHandle = 0xfffffff5;
        }
        else {
          if (param_1 != 2) goto LAB_0041ad67;
          nStdHandle = 0xfffffff4;
        }
        SetStdHandle(nStdHandle,param_2);
      }
LAB_0041ad67:
      *(HANDLE *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar1) = param_2;
      return 0;
    }
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return 0xffffffff;
}



/* 0041ad88 FUN_0041ad88 undefined4 __cdecl FUN_0041ad88(uint param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_0041ad88(uint param_1)

{
  int *piVar1;
  int iVar2;
  DWORD nStdHandle;
  
  if (param_1 < DAT_00468f20) {
    iVar2 = (param_1 & 0x1f) * 8;
    piVar1 = (int *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar2);
    if (((*(byte *)(piVar1 + 1) & 1) != 0) && (*piVar1 != -1)) {
      if (DAT_00426964 == 1) {
        if (param_1 == 0) {
          nStdHandle = 0xfffffff6;
        }
        else if (param_1 == 1) {
          nStdHandle = 0xfffffff5;
        }
        else {
          if (param_1 != 2) goto LAB_0041ade1;
          nStdHandle = 0xfffffff4;
        }
        SetStdHandle(nStdHandle,(HANDLE)0x0);
      }
LAB_0041ade1:
      *(undefined4 *)((&DAT_00468e20)[(int)param_1 >> 5] + iVar2) = 0xffffffff;
      return 0;
    }
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return 0xffffffff;
}



/* 0041ae02 FUN_0041ae02 undefined4 __cdecl FUN_0041ae02(uint param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_0041ae02(uint param_1)

{
  if ((param_1 < DAT_00468f20) &&
     ((*(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8) & 1) != 0)) {
    return *(undefined4 *)((&DAT_00468e20)[(int)param_1 >> 5] + (param_1 & 0x1f) * 8);
  }
  DAT_00468a28 = 0;
  _DAT_00468a24 = 9;
  return 0xffffffff;
}



/* 0041ae3f FUN_0041ae3f int __cdecl FUN_0041ae3f(uint param_1, int param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_0041ae3f(uint param_1,int param_2)

{
  DWORD DVar1;
  DWORD DVar2;
  int iVar3;
  uint uVar4;
  int iVar5;
  HANDLE hFile;
  BOOL BVar6;
  int iVar7;
  uint uVar8;
  char local_1004 [4060];
  undefined4 uStackY_28;
  
  FUN_00415f90();
  iVar7 = 0;
  if ((param_1 < DAT_00468f20) &&
     ((*(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8) & 1) != 0)) {
    DVar1 = FUN_00418d0a(param_1,0,1);
    if ((DVar1 != 0xffffffff) && (DVar2 = FUN_00418d0a(param_1,0,2), DVar2 != 0xffffffff)) {
      uVar8 = param_2 - DVar2;
      if ((int)uVar8 < 1) {
        if ((int)uVar8 < 0) {
          FUN_00418d0a(param_1,param_2,0);
          hFile = (HANDLE)FUN_0041ae02(param_1);
          BVar6 = SetEndOfFile(hFile);
          iVar7 = (BVar6 != 0) - 1;
          if (iVar7 == -1) {
            _DAT_00468a24 = 0xd;
            DAT_00468a28 = GetLastError();
          }
        }
      }
      else {
        _memset(local_1004,0,0x1000);
        uStackY_28 = 0x41aecf;
        iVar3 = FUN_0041da61(param_1,0x8000);
        do {
          uVar4 = 0x1000;
          if ((int)uVar8 < 0x1000) {
            uVar4 = uVar8;
          }
          iVar5 = FUN_00418f4f(param_1,local_1004,uVar4);
          if (iVar5 == -1) {
            if (DAT_00468a28 == 5) {
              _DAT_00468a24 = 0xd;
            }
            iVar7 = -1;
            break;
          }
          uVar8 = uVar8 - iVar5;
        } while (0 < (int)uVar8);
        FUN_0041da61(param_1,iVar3);
      }
      FUN_00418d0a(param_1,DVar1,0);
      return iVar7;
    }
  }
  else {
    _DAT_00468a24 = 9;
  }
  return -1;
}



/* 0041af85 FUN_0041af85 LONG __cdecl FUN_0041af85(int param_1, _EXCEPTION_POINTERS * param_2) */

LONG __cdecl FUN_0041af85(int param_1,_EXCEPTION_POINTERS *param_2)

{
  code *pcVar1;
  undefined4 uVar2;
  undefined4 uVar3;
  int *piVar4;
  LONG LVar5;
  int iVar6;
  undefined4 *puVar7;
  
  piVar4 = FUN_0041b0c6(param_1);
  uVar3 = DAT_00468a74;
  if ((piVar4 == (int *)0x0) || (pcVar1 = (code *)piVar4[2], pcVar1 == (code *)0x0)) {
    LVar5 = UnhandledExceptionFilter(param_2);
  }
  else if (pcVar1 == (code *)0x5) {
    piVar4[2] = 0;
    LVar5 = 1;
  }
  else {
    if (pcVar1 != (code *)0x1) {
      DAT_00468a74 = param_2;
      if (piVar4[1] == 8) {
        if (DAT_004292e8 < DAT_004292ec + DAT_004292e8) {
          iVar6 = (DAT_004292ec + DAT_004292e8) - DAT_004292e8;
          puVar7 = (undefined4 *)(DAT_004292e8 * 0xc + 0x429278);
          do {
            *puVar7 = 0;
            puVar7 = puVar7 + 3;
            iVar6 = iVar6 + -1;
          } while (iVar6 != 0);
        }
        uVar2 = DAT_004292f4;
        iVar6 = *piVar4;
        if (iVar6 == -0x3fffff72) {
          DAT_004292f4 = 0x83;
        }
        else if (iVar6 == -0x3fffff70) {
          DAT_004292f4 = 0x81;
        }
        else if (iVar6 == -0x3fffff6f) {
          DAT_004292f4 = 0x84;
        }
        else if (iVar6 == -0x3fffff6d) {
          DAT_004292f4 = 0x85;
        }
        else if (iVar6 == -0x3fffff73) {
          DAT_004292f4 = 0x82;
        }
        else if (iVar6 == -0x3fffff71) {
          DAT_004292f4 = 0x86;
        }
        else if (iVar6 == -0x3fffff6e) {
          DAT_004292f4 = 0x8a;
        }
        (*pcVar1)(8,DAT_004292f4);
        DAT_004292f4 = uVar2;
      }
      else {
        piVar4[2] = 0;
        (*pcVar1)(piVar4[1]);
      }
    }
    LVar5 = -1;
    DAT_00468a74 = (_EXCEPTION_POINTERS *)uVar3;
  }
  return LVar5;
}



/* 0041b0c6 FUN_0041b0c6 int * __cdecl FUN_0041b0c6(int param_1) */

int * __cdecl FUN_0041b0c6(int param_1)

{
  int *piVar1;
  
  piVar1 = &DAT_00429270;
  if (DAT_00429270 != param_1) {
    do {
      piVar1 = piVar1 + 3;
      if (&DAT_00429270 + DAT_004292f0 * 3 <= piVar1) break;
    } while (*piVar1 != param_1);
  }
  if ((&DAT_00429270 + DAT_004292f0 * 3 <= piVar1) || (*piVar1 != param_1)) {
    piVar1 = (int *)0x0;
  }
  return piVar1;
}



/* 0041b109 FUN_0041b109 byte * __stdcall FUN_0041b109(void) */

byte * FUN_0041b109(void)

{
  byte bVar1;
  int iVar2;
  byte *pbVar3;
  byte *pbVar4;
  
  if (DAT_00468e0c == 0) {
    FUN_0041dedd();
  }
  bVar1 = *DAT_00469f64;
  pbVar4 = DAT_00469f64;
  if (bVar1 == 0x22) {
    while( true ) {
      pbVar3 = pbVar4;
      bVar1 = pbVar3[1];
      pbVar4 = pbVar3 + 1;
      if ((bVar1 == 0x22) || (bVar1 == 0)) break;
      iVar2 = FUN_0041dad7(bVar1);
      if (iVar2 != 0) {
        pbVar4 = pbVar3 + 2;
      }
    }
    if (*pbVar4 == 0x22) goto LAB_0041b146;
  }
  else {
    while (0x20 < bVar1) {
      bVar1 = pbVar4[1];
      pbVar4 = pbVar4 + 1;
    }
  }
  for (; (*pbVar4 != 0 && (*pbVar4 < 0x21)); pbVar4 = pbVar4 + 1) {
LAB_0041b146:
  }
  return pbVar4;
}



/* 0041b161 FUN_0041b161 undefined __stdcall FUN_0041b161(void) */

void FUN_0041b161(void)

{
  char cVar1;
  size_t sVar2;
  undefined4 *puVar3;
  void *pvVar4;
  int iVar5;
  uint *puVar6;
  
  if (DAT_00468e0c == 0) {
    FUN_0041dedd();
  }
  iVar5 = 0;
  for (puVar6 = DAT_004689a8; (char)*puVar6 != '\0'; puVar6 = (uint *)((int)puVar6 + sVar2 + 1)) {
    if ((char)*puVar6 != '=') {
      iVar5 = iVar5 + 1;
    }
    sVar2 = _strlen((char *)puVar6);
  }
  puVar3 = _malloc(iVar5 * 4 + 4);
  DAT_00468a4c = puVar3;
  if (puVar3 == (undefined4 *)0x0) {
    __amsg_exit(9);
  }
  cVar1 = (char)*DAT_004689a8;
  puVar6 = DAT_004689a8;
  while (cVar1 != '\0') {
    sVar2 = _strlen((char *)puVar6);
    if ((char)*puVar6 != '=') {
      pvVar4 = _malloc(sVar2 + 1);
      *puVar3 = pvVar4;
      if (pvVar4 == (void *)0x0) {
        __amsg_exit(9);
      }
      FUN_0041a4d0((uint *)*puVar3,puVar6);
      puVar3 = puVar3 + 1;
    }
    puVar6 = (uint *)((int)puVar6 + sVar2 + 1);
    cVar1 = (char)*puVar6;
  }
  FUN_0041445b((undefined *)DAT_004689a8);
  DAT_004689a8 = (uint *)0x0;
  *puVar3 = 0;
  DAT_00468e08 = 1;
  return;
}



/* 0041b21a FUN_0041b21a undefined __stdcall FUN_0041b21a(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_0041b21a(void)

{
  undefined4 *puVar1;
  byte *pbVar2;
  int local_c;
  int local_8;
  
  if (DAT_00468e0c == 0) {
    FUN_0041dedd();
  }
  GetModuleFileNameA((HMODULE)0x0,&DAT_00468a78,0x104);
  _DAT_00468a5c = &DAT_00468a78;
  pbVar2 = &DAT_00468a78;
  if (*DAT_00469f64 != 0) {
    pbVar2 = DAT_00469f64;
  }
  FUN_0041b2b3(pbVar2,(undefined4 *)0x0,(byte *)0x0,&local_8,&local_c);
  puVar1 = _malloc(local_c + local_8 * 4);
  if (puVar1 == (undefined4 *)0x0) {
    __amsg_exit(8);
  }
  FUN_0041b2b3(pbVar2,puVar1,(byte *)(puVar1 + local_8),&local_8,&local_c);
  _DAT_00468a44 = puVar1;
  _DAT_00468a40 = local_8 + -1;
  return;
}



/* 0041b2b3 FUN_0041b2b3 undefined __cdecl FUN_0041b2b3(byte * param_1, undefined4 * param_2, byte * param_3, int * param_4, int * param_5) */

void __cdecl FUN_0041b2b3(byte *param_1,undefined4 *param_2,byte *param_3,int *param_4,int *param_5)

{
  byte bVar1;
  bool bVar2;
  bool bVar3;
  byte *pbVar4;
  byte *pbVar5;
  uint uVar6;
  undefined4 *puVar7;
  
  *param_5 = 0;
  *param_4 = 1;
  if (param_2 != (undefined4 *)0x0) {
    *param_2 = param_3;
    param_2 = param_2 + 1;
  }
  if (*param_1 == 0x22) {
    while( true ) {
      bVar1 = param_1[1];
      pbVar4 = param_1 + 1;
      if ((bVar1 == 0x22) || (bVar1 == 0)) break;
      if (((*(byte *)((int)&DAT_00468d00 + bVar1 + 1) & 4) != 0) &&
         (*param_5 = *param_5 + 1, param_3 != (byte *)0x0)) {
        *param_3 = *pbVar4;
        param_3 = param_3 + 1;
        pbVar4 = param_1 + 2;
      }
      *param_5 = *param_5 + 1;
      param_1 = pbVar4;
      if (param_3 != (byte *)0x0) {
        *param_3 = *pbVar4;
        param_3 = param_3 + 1;
      }
    }
    *param_5 = *param_5 + 1;
    if (param_3 != (byte *)0x0) {
      *param_3 = 0;
      param_3 = param_3 + 1;
    }
    if (*pbVar4 == 0x22) {
      pbVar4 = param_1 + 2;
    }
  }
  else {
    do {
      *param_5 = *param_5 + 1;
      if (param_3 != (byte *)0x0) {
        *param_3 = *param_1;
        param_3 = param_3 + 1;
      }
      bVar1 = *param_1;
      pbVar4 = param_1 + 1;
      if ((*(byte *)((int)&DAT_00468d00 + bVar1 + 1) & 4) != 0) {
        *param_5 = *param_5 + 1;
        if (param_3 != (byte *)0x0) {
          *param_3 = *pbVar4;
          param_3 = param_3 + 1;
        }
        pbVar4 = param_1 + 2;
      }
      if (bVar1 == 0x20) break;
      if (bVar1 == 0) goto LAB_0041b35e;
      param_1 = pbVar4;
    } while (bVar1 != 9);
    if (bVar1 == 0) {
LAB_0041b35e:
      pbVar4 = pbVar4 + -1;
    }
    else if (param_3 != (byte *)0x0) {
      param_3[-1] = 0;
    }
  }
  bVar2 = false;
  puVar7 = param_2;
  while (*pbVar4 != 0) {
    for (; (*pbVar4 == 0x20 || (*pbVar4 == 9)); pbVar4 = pbVar4 + 1) {
    }
    if (*pbVar4 == 0) break;
    if (puVar7 != (undefined4 *)0x0) {
      *puVar7 = param_3;
      puVar7 = puVar7 + 1;
      param_2 = puVar7;
    }
    *param_4 = *param_4 + 1;
    while( true ) {
      bVar3 = true;
      uVar6 = 0;
      for (; *pbVar4 == 0x5c; pbVar4 = pbVar4 + 1) {
        uVar6 = uVar6 + 1;
      }
      if (*pbVar4 == 0x22) {
        pbVar5 = pbVar4;
        if ((uVar6 & 1) == 0) {
          if ((!bVar2) || (pbVar5 = pbVar4 + 1, pbVar4[1] != 0x22)) {
            bVar3 = false;
            pbVar5 = pbVar4;
          }
          bVar2 = !bVar2;
          puVar7 = param_2;
        }
        uVar6 = uVar6 >> 1;
        pbVar4 = pbVar5;
      }
      for (; uVar6 != 0; uVar6 = uVar6 - 1) {
        if (param_3 != (byte *)0x0) {
          *param_3 = 0x5c;
          param_3 = param_3 + 1;
        }
        *param_5 = *param_5 + 1;
      }
      bVar1 = *pbVar4;
      if ((bVar1 == 0) || ((!bVar2 && ((bVar1 == 0x20 || (bVar1 == 9)))))) break;
      if (bVar3) {
        if (param_3 == (byte *)0x0) {
          if ((*(byte *)((int)&DAT_00468d00 + bVar1 + 1) & 4) != 0) {
            pbVar4 = pbVar4 + 1;
            *param_5 = *param_5 + 1;
          }
        }
        else {
          if ((*(byte *)((int)&DAT_00468d00 + bVar1 + 1) & 4) != 0) {
            *param_3 = bVar1;
            param_3 = param_3 + 1;
            pbVar4 = pbVar4 + 1;
            *param_5 = *param_5 + 1;
          }
          *param_3 = *pbVar4;
          param_3 = param_3 + 1;
        }
        *param_5 = *param_5 + 1;
      }
      pbVar4 = pbVar4 + 1;
    }
    if (param_3 != (byte *)0x0) {
      *param_3 = 0;
      param_3 = param_3 + 1;
    }
    *param_5 = *param_5 + 1;
  }
  if (puVar7 != (undefined4 *)0x0) {
    *puVar7 = 0;
  }
  *param_4 = *param_4 + 1;
  return;
}



/* 0041b467 FUN_0041b467 LPSTR __stdcall FUN_0041b467(void) */

LPSTR FUN_0041b467(void)

{
  char cVar1;
  WCHAR WVar2;
  WCHAR *pWVar3;
  WCHAR *pWVar4;
  int iVar5;
  size_t _Size;
  LPSTR pCVar6;
  char *pcVar7;
  LPWCH lpWideCharStr;
  LPCH pCVar9;
  LPSTR local_8;
  char *pcVar8;
  
  lpWideCharStr = (LPWCH)0x0;
  pCVar9 = (LPCH)0x0;
  if (DAT_00468b7c == 0) {
    lpWideCharStr = GetEnvironmentStringsW();
    if (lpWideCharStr != (LPWCH)0x0) {
      DAT_00468b7c = 1;
LAB_0041b4be:
      if ((lpWideCharStr == (LPWCH)0x0) &&
         (lpWideCharStr = GetEnvironmentStringsW(), lpWideCharStr == (LPWCH)0x0)) {
        return (LPSTR)0x0;
      }
      WVar2 = *lpWideCharStr;
      pWVar4 = lpWideCharStr;
      while (WVar2 != L'\0') {
        do {
          pWVar3 = pWVar4;
          pWVar4 = pWVar3 + 1;
        } while (*pWVar4 != L'\0');
        pWVar4 = pWVar3 + 2;
        WVar2 = *pWVar4;
      }
      iVar5 = ((int)pWVar4 - (int)lpWideCharStr >> 1) + 1;
      _Size = WideCharToMultiByte(0,0,lpWideCharStr,iVar5,(LPSTR)0x0,0,(LPCSTR)0x0,(LPBOOL)0x0);
      local_8 = (LPSTR)0x0;
      if (((_Size != 0) && (pCVar6 = _malloc(_Size), pCVar6 != (LPSTR)0x0)) &&
         (iVar5 = WideCharToMultiByte(0,0,lpWideCharStr,iVar5,pCVar6,_Size,(LPCSTR)0x0,(LPBOOL)0x0),
         local_8 = pCVar6, iVar5 == 0)) {
        FUN_0041445b(pCVar6);
        local_8 = (LPSTR)0x0;
      }
      FreeEnvironmentStringsW(lpWideCharStr);
      return local_8;
    }
    pCVar9 = GetEnvironmentStrings();
    if (pCVar9 == (LPCH)0x0) {
      return (LPSTR)0x0;
    }
    DAT_00468b7c = 2;
  }
  else {
    if (DAT_00468b7c == 1) goto LAB_0041b4be;
    if (DAT_00468b7c != 2) {
      return (LPSTR)0x0;
    }
  }
  if ((pCVar9 == (LPCH)0x0) && (pCVar9 = GetEnvironmentStrings(), pCVar9 == (LPCH)0x0)) {
    return (LPSTR)0x0;
  }
  cVar1 = *pCVar9;
  pcVar7 = pCVar9;
  while (cVar1 != '\0') {
    do {
      pcVar8 = pcVar7;
      pcVar7 = pcVar8 + 1;
    } while (*pcVar7 != '\0');
    pcVar7 = pcVar8 + 2;
    cVar1 = *pcVar7;
  }
  pCVar6 = _malloc((size_t)(pcVar7 + (1 - (int)pCVar9)));
  if (pCVar6 == (LPSTR)0x0) {
    pCVar6 = (LPSTR)0x0;
  }
  else {
    FUN_00419170((undefined4 *)pCVar6,(undefined4 *)pCVar9,(uint)(pcVar7 + (1 - (int)pCVar9)));
  }
  FreeEnvironmentStringsA(pCVar9);
  return pCVar6;
}



/* 0041b59c __global_unwind2 undefined __cdecl __global_unwind2(PVOID param_1) */

/* Library Function - Single Match
    __global_unwind2
   
   Library: Visual Studio */

void __cdecl __global_unwind2(PVOID param_1)

{
  RtlUnwind(param_1,(PVOID)0x41b5b4,(PEXCEPTION_RECORD)0x0,(PVOID)0x0);
  return;
}



/* 0041b5de __local_unwind2 undefined __cdecl __local_unwind2(int param_1, int param_2) */

/* Library Function - Single Match
    __local_unwind2
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release, Visual Studio 2003 Debug, Visual
   Studio 2003 Release */

void __cdecl __local_unwind2(int param_1,int param_2)

{
  int iVar1;
  int iVar2;
  void *pvStack_1c;
  undefined1 *puStack_18;
  undefined4 local_14;
  int iStack_10;
  
  iStack_10 = param_1;
  puStack_18 = &LAB_0041b5bc;
  pvStack_1c = ExceptionList;
  ExceptionList = &pvStack_1c;
  while( true ) {
    iVar1 = *(int *)(param_1 + 8);
    iVar2 = *(int *)(param_1 + 0xc);
    if ((iVar2 == -1) || (iVar2 == param_2)) break;
    local_14 = *(undefined4 *)(iVar1 + iVar2 * 0xc);
    *(undefined4 *)(param_1 + 0xc) = local_14;
    if (*(int *)(iVar1 + 4 + iVar2 * 0xc) == 0) {
      FUN_0041b672();
      (**(code **)(iVar1 + 8 + iVar2 * 0xc))();
    }
  }
  ExceptionList = pvStack_1c;
  return;
}



/* 0041b672 FUN_0041b672 undefined __stdcall FUN_0041b672(void) */

void FUN_0041b672(void)

{
  undefined4 in_EAX;
  int unaff_EBP;
  
  DAT_00429300 = *(undefined4 *)(unaff_EBP + 8);
  DAT_004292fc = in_EAX;
  DAT_00429304 = unaff_EBP;
  return;
}



/* 0041b751 FUN_0041b751 undefined __stdcall FUN_0041b751(int param_1) */

void FUN_0041b751(int param_1)

{
  __local_unwind2(*(int *)(param_1 + 0x18),*(int *)(param_1 + 0x1c));
  return;
}



/* 0041b76c FUN_0041b76c undefined __stdcall FUN_0041b76c(void) */

void FUN_0041b76c(void)

{
  if ((DAT_004689b0 == 1) || ((DAT_004689b0 == 0 && (DAT_00426964 == 1)))) {
    FUN_0041b7a5(0xfc);
    if (DAT_00468b80 != (code *)0x0) {
      (*DAT_00468b80)();
    }
    FUN_0041b7a5(0xff);
  }
  return;
}



/* 0041b7a5 FUN_0041b7a5 undefined __cdecl FUN_0041b7a5(DWORD param_1) */

void __cdecl FUN_0041b7a5(DWORD param_1)

{
  undefined4 *puVar1;
  DWORD *pDVar2;
  DWORD DVar3;
  size_t sVar4;
  HANDLE hFile;
  int iVar5;
  uint *_Dest;
  undefined1 auStackY_1e3 [7];
  LPCVOID lpBuffer;
  LPOVERLAPPED lpOverlapped;
  uint local_1a8 [65];
  uint local_a4 [40];
  
  iVar5 = 0;
  pDVar2 = &DAT_00429308;
  do {
    if (param_1 == *pDVar2) break;
    pDVar2 = pDVar2 + 2;
    iVar5 = iVar5 + 1;
  } while (pDVar2 < &DAT_00429398);
  if (param_1 == (&DAT_00429308)[iVar5 * 2]) {
    if ((DAT_004689b0 == 1) || ((DAT_004689b0 == 0 && (DAT_00426964 == 1)))) {
      pDVar2 = &param_1;
      puVar1 = (undefined4 *)(iVar5 * 8 + 0x42930c);
      lpOverlapped = (LPOVERLAPPED)0x0;
      sVar4 = _strlen((char *)*puVar1);
      lpBuffer = (LPCVOID)*puVar1;
      hFile = GetStdHandle(0xfffffff4);
      WriteFile(hFile,lpBuffer,sVar4,pDVar2,lpOverlapped);
    }
    else if (param_1 != 0xfc) {
      DVar3 = GetModuleFileNameA((HMODULE)0x0,(LPSTR)local_1a8,0x104);
      if (DVar3 == 0) {
        FUN_0041a4d0(local_1a8,(uint *)"<program name unknown>");
      }
      _Dest = local_1a8;
      sVar4 = _strlen((char *)local_1a8);
      if (0x3c < sVar4 + 1) {
        sVar4 = _strlen((char *)local_1a8);
        _Dest = (uint *)(auStackY_1e3 + sVar4);
        _strncpy((char *)_Dest,"...",3);
      }
      FUN_0041a4d0(local_a4,(uint *)"Runtime Error!\n\nProgram: ");
      FUN_0041a4e0(local_a4,_Dest);
      FUN_0041a4e0(local_a4,(uint *)&DAT_00420f78);
      FUN_0041a4e0(local_a4,*(uint **)(iVar5 * 8 + 0x42930c));
      auStackY_1e3._3_4_ = 0x41b8c9;
      FUN_0041def9(local_a4,"Microsoft Visual C++ Runtime Library",0x12010);
    }
  }
  return;
}



/* 0041b8f8 FUN_0041b8f8 int __cdecl FUN_0041b8f8(LPSTR param_1, WCHAR param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_0041b8f8(LPSTR param_1,WCHAR param_2)

{
  LPSTR lpMultiByteStr;
  int iVar1;
  
  lpMultiByteStr = param_1;
  if (param_1 == (LPSTR)0x0) {
    return 0;
  }
  if (DAT_00468a0c == 0) {
    if ((ushort)param_2 < 0x100) {
      *param_1 = (CHAR)param_2;
      return 1;
    }
  }
  else {
    param_1 = (LPSTR)0x0;
    iVar1 = WideCharToMultiByte(DAT_00468a1c,0x220,&param_2,1,lpMultiByteStr,DAT_004293a0,
                                (LPCSTR)0x0,(LPBOOL)&param_1);
    if ((iVar1 != 0) && (param_1 == (LPSTR)0x0)) {
      return iVar1;
    }
  }
  _DAT_00468a24 = 0x2a;
  return -1;
}



/* 0041b960 __aulldiv undefined8 __stdcall __aulldiv(uint param_1, uint param_2, uint param_3, uint param_4) */

/* Library Function - Single Match
    __aulldiv
   
   Library: Visual Studio */

undefined8 __aulldiv(uint param_1,uint param_2,uint param_3,uint param_4)

{
  ulonglong uVar1;
  longlong lVar2;
  uint uVar3;
  int iVar4;
  uint uVar5;
  uint uVar7;
  uint uVar8;
  uint uVar9;
  uint uVar6;
  
  uVar9 = param_1;
  uVar6 = param_4;
  uVar7 = param_2;
  uVar3 = param_3;
  if (param_4 == 0) {
    uVar3 = param_2 / param_3;
    iVar4 = (int)(((ulonglong)param_2 % (ulonglong)param_3 << 0x20 | (ulonglong)param_1) /
                 (ulonglong)param_3);
  }
  else {
    do {
      uVar5 = uVar6 >> 1;
      uVar3 = (uint)(CONCAT14((uVar6 & 1) != 0,uVar3) >> 1);
      uVar8 = uVar7 >> 1;
      uVar9 = (uint)(CONCAT14((uVar7 & 1) != 0,uVar9) >> 1);
      uVar6 = uVar5;
      uVar7 = uVar8;
    } while (uVar5 != 0);
    uVar1 = CONCAT44(uVar8,uVar9) / (ulonglong)uVar3;
    iVar4 = (int)uVar1;
    lVar2 = (ulonglong)param_3 * (uVar1 & 0xffffffff);
    uVar3 = (uint)((ulonglong)lVar2 >> 0x20);
    uVar9 = uVar3 + iVar4 * param_4;
    if (((CARRY4(uVar3,iVar4 * param_4)) || (param_2 < uVar9)) ||
       ((param_2 <= uVar9 && (param_1 < (uint)lVar2)))) {
      iVar4 = iVar4 + -1;
    }
    uVar3 = 0;
  }
  return CONCAT44(uVar3,iVar4);
}



/* 0041b9d0 __aullrem undefined8 __stdcall __aullrem(uint param_1, uint param_2, uint param_3, uint param_4) */

/* Library Function - Single Match
    __aullrem
   
   Library: Visual Studio */

undefined8 __aullrem(uint param_1,uint param_2,uint param_3,uint param_4)

{
  ulonglong uVar1;
  longlong lVar2;
  uint uVar3;
  uint uVar4;
  uint uVar5;
  int iVar6;
  int iVar7;
  uint uVar8;
  uint uVar9;
  uint uVar10;
  bool bVar11;
  
  uVar4 = param_1;
  uVar9 = param_4;
  uVar10 = param_2;
  uVar3 = param_3;
  if (param_4 == 0) {
    iVar6 = (int)(((ulonglong)param_2 % (ulonglong)param_3 << 0x20 | (ulonglong)param_1) %
                 (ulonglong)param_3);
    iVar7 = 0;
  }
  else {
    do {
      uVar5 = uVar9 >> 1;
      uVar3 = (uint)(CONCAT14((uVar9 & 1) != 0,uVar3) >> 1);
      uVar8 = uVar10 >> 1;
      uVar4 = (uint)(CONCAT14((uVar10 & 1) != 0,uVar4) >> 1);
      uVar9 = uVar5;
      uVar10 = uVar8;
    } while (uVar5 != 0);
    uVar1 = CONCAT44(uVar8,uVar4) / (ulonglong)uVar3;
    uVar3 = (int)uVar1 * param_4;
    lVar2 = (uVar1 & 0xffffffff) * (ulonglong)param_3;
    uVar9 = (uint)((ulonglong)lVar2 >> 0x20);
    uVar4 = (uint)lVar2;
    uVar10 = uVar9 + uVar3;
    if (((CARRY4(uVar9,uVar3)) || (param_2 < uVar10)) || ((param_2 <= uVar10 && (param_1 < uVar4))))
    {
      bVar11 = uVar4 < param_3;
      uVar4 = uVar4 - param_3;
      uVar10 = (uVar10 - param_4) - (uint)bVar11;
    }
    iVar6 = -(uVar4 - param_1);
    iVar7 = -(uint)(uVar4 - param_1 != 0) - ((uVar10 - param_2) - (uint)(uVar4 < param_1));
  }
  return CONCAT44(iVar7,iVar6);
}



/* 0041ba45 FUN_0041ba45 int * __cdecl FUN_0041ba45(int param_1, int param_2) */

int * __cdecl FUN_0041ba45(int param_1,int param_2)

{
  uint *_Size;
  int *piVar1;
  int iVar2;
  uint *puVar3;
  uint *puVar4;
  
  puVar3 = (uint *)(param_1 * param_2);
  puVar4 = puVar3;
  if (puVar3 < (uint *)0xffffffe1) {
    if (puVar3 == (uint *)0x0) {
      puVar4 = (uint *)0x1;
    }
    puVar4 = (uint *)((int)puVar4 + 0xfU & 0xfffffff0);
  }
  do {
    if (puVar4 < (uint *)0xffffffe1) {
      if (DAT_00468f44 == 3) {
        if (puVar3 <= DAT_00468f3c) {
          piVar1 = FUN_00417e92(puVar3);
          _Size = puVar3;
joined_r0x0041baae:
          if (piVar1 != (int *)0x0) {
            _memset(piVar1,0,(size_t)_Size);
            return piVar1;
          }
        }
      }
      else if ((DAT_00468f44 == 2) && (puVar4 <= DAT_00428c34)) {
        piVar1 = FUN_00418935((uint)puVar4 >> 4);
        _Size = puVar4;
        goto joined_r0x0041baae;
      }
      piVar1 = HeapAlloc(DAT_00468f40,8,(SIZE_T)puVar4);
      if (piVar1 != (int *)0x0) {
        return piVar1;
      }
    }
    if (DAT_004689d4 == 0) {
      return (int *)0x0;
    }
    iVar2 = FUN_0041a4b2(puVar4);
    if (iVar2 == 0) {
      return (int *)0x0;
    }
  } while( true );
}



/* 0041bb4e FUN_0041bb4e undefined4 __cdecl FUN_0041bb4e(uint param_1) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 __cdecl FUN_0041bb4e(uint param_1)

{
  HANDLE hFile;
  BOOL BVar1;
  DWORD DVar2;
  
  DVar2 = DAT_00468a28;
  if ((param_1 < DAT_00468f20) &&
     ((*(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8) & 1) != 0)) {
    hFile = (HANDLE)FUN_0041ae02(param_1);
    BVar1 = FlushFileBuffers(hFile);
    if (BVar1 == 0) {
      DVar2 = GetLastError();
    }
    else {
      DVar2 = 0;
    }
    if (DVar2 == 0) {
      return 0;
    }
  }
  DAT_00468a28 = DVar2;
  _DAT_00468a24 = 9;
  return 0xffffffff;
}



/* 0041bba5 FUN_0041bba5 uint __thiscall FUN_0041bba5(void * this, uint param_1, uint param_2) */

uint __thiscall FUN_0041bba5(void *this,uint param_1,uint param_2)

{
  uint uVar1;
  undefined2 in_FPUControlWord;
  undefined4 local_8;
  
  local_8 = CONCAT22((short)((uint)this >> 0x10),in_FPUControlWord);
  uVar1 = FUN_0041bbf0(local_8);
  uVar1 = uVar1 & ~param_2 | param_1 & param_2;
  FUN_0041bc82(uVar1);
  return uVar1;
}



/* 0041bbda FUN_0041bbda undefined __thiscall FUN_0041bbda(void * this, uint param_1, uint param_2) */

void __thiscall FUN_0041bbda(void *this,uint param_1,uint param_2)

{
  FUN_0041bba5(this,param_1,param_2 & 0xfff7ffff);
  return;
}



/* 0041bbf0 FUN_0041bbf0 uint __cdecl FUN_0041bbf0(uint param_1) */

uint __cdecl FUN_0041bbf0(uint param_1)

{
  uint uVar1;
  uint uVar2;
  
  uVar1 = 0;
  if ((param_1 & 1) != 0) {
    uVar1 = 0x10;
  }
  if ((param_1 & 4) != 0) {
    uVar1 = uVar1 | 8;
  }
  if ((param_1 & 8) != 0) {
    uVar1 = uVar1 | 4;
  }
  if ((param_1 & 0x10) != 0) {
    uVar1 = uVar1 | 2;
  }
  if ((param_1 & 0x20) != 0) {
    uVar1 = uVar1 | 1;
  }
  if ((param_1 & 2) != 0) {
    uVar1 = uVar1 | 0x80000;
  }
  uVar2 = param_1 & 0xc00;
  if (uVar2 != 0) {
    if (uVar2 == 0x400) {
      uVar1 = uVar1 | 0x100;
    }
    else if (uVar2 == 0x800) {
      uVar1 = uVar1 | 0x200;
    }
    else if (uVar2 == 0xc00) {
      uVar1 = uVar1 | 0x300;
    }
  }
  if ((param_1 & 0x300) == 0) {
    uVar1 = uVar1 | 0x20000;
  }
  else if ((param_1 & 0x300) == 0x200) {
    uVar1 = uVar1 | 0x10000;
  }
  if ((param_1 & 0x1000) != 0) {
    uVar1 = uVar1 | 0x40000;
  }
  return uVar1;
}



/* 0041bc82 FUN_0041bc82 uint __cdecl FUN_0041bc82(uint param_1) */

uint __cdecl FUN_0041bc82(uint param_1)

{
  uint uVar1;
  uint uVar2;
  
  uVar1 = (uint)((param_1 & 0x10) != 0);
  if ((param_1 & 8) != 0) {
    uVar1 = uVar1 | 4;
  }
  if ((param_1 & 4) != 0) {
    uVar1 = uVar1 | 8;
  }
  if ((param_1 & 2) != 0) {
    uVar1 = uVar1 | 0x10;
  }
  if ((param_1 & 1) != 0) {
    uVar1 = uVar1 | 0x20;
  }
  if ((param_1 & 0x80000) != 0) {
    uVar1 = uVar1 | 2;
  }
  uVar2 = param_1 & 0x300;
  if (uVar2 != 0) {
    if (uVar2 == 0x100) {
      uVar1 = uVar1 | 0x400;
    }
    else if (uVar2 == 0x200) {
      uVar1 = uVar1 | 0x800;
    }
    else if (uVar2 == 0x300) {
      uVar1 = uVar1 | 0xc00;
    }
  }
  if ((param_1 & 0x30000) == 0) {
    uVar1 = uVar1 | 0x300;
  }
  else if ((param_1 & 0x30000) == 0x10000) {
    uVar1 = uVar1 | 0x200;
  }
  if ((param_1 & 0x40000) != 0) {
    uVar1 = uVar1 | 0x1000;
  }
  return uVar1;
}



/* 0041bd0b FUN_0041bd0b uint __thiscall FUN_0041bd0b(void * this, int param_1, uint param_2) */

uint __thiscall FUN_0041bd0b(void *this,int param_1,uint param_2)

{
  BOOL BVar1;
  int iVar2;
  undefined4 local_8;
  
  if (param_1 + 1U < 0x101) {
    param_1._2_2_ = *(ushort *)(PTR_DAT_00428e00 + param_1 * 2);
  }
  else {
    if ((PTR_DAT_00428e00[(param_1 >> 8 & 0xffU) * 2 + 1] & 0x80) == 0) {
      local_8 = CONCAT31((int3)((uint)this >> 8),(char)param_1) & 0xffff00ff;
      iVar2 = 1;
    }
    else {
      local_8._0_2_ = CONCAT11((char)param_1,(char)((uint)param_1 >> 8));
      local_8 = CONCAT22((short)((uint)this >> 0x10),(undefined2)local_8) & 0xff00ffff;
      iVar2 = 2;
    }
    BVar1 = FUN_0041df82(1,(LPCSTR)&local_8,iVar2,(LPWORD)((int)&param_1 + 2),0,0,1);
    if (BVar1 == 0) {
      return 0;
    }
  }
  return param_1._2_2_ & param_2;
}



/* 0041bd80 FUN_0041bd80 uint __thiscall FUN_0041bd80(void * this, uint param_1) */

uint __thiscall FUN_0041bd80(void *this,uint param_1)

{
  uint uVar1;
  uint uVar2;
  int iVar3;
  void *local_8;
  
  uVar1 = param_1;
  if (DAT_00468a0c == 0) {
    if ((0x40 < (int)param_1) && ((int)param_1 < 0x5b)) {
      uVar1 = param_1 + 0x20;
    }
  }
  else {
    iVar3 = 1;
    local_8 = this;
    if ((int)param_1 < 0x100) {
      if (DAT_004293a0 < 2) {
        uVar2 = (byte)PTR_DAT_00428e00[param_1 * 2] & 1;
      }
      else {
        uVar2 = FUN_0041bd0b(this,param_1,1);
      }
      if (uVar2 == 0) {
        return uVar1;
      }
    }
    if ((PTR_DAT_00428e00[((int)uVar1 >> 8 & 0xffU) * 2 + 1] & 0x80) == 0) {
      param_1 = CONCAT31((int3)(param_1 >> 8),(char)uVar1) & 0xffff00ff;
    }
    else {
      uVar2 = param_1 >> 0x10;
      param_1._0_2_ = CONCAT11((char)uVar1,(char)(uVar1 >> 8));
      param_1 = CONCAT22((short)uVar2,(undefined2)param_1) & 0xff00ffff;
      iVar3 = 2;
    }
    iVar3 = FUN_0041e0cb(DAT_00468a0c,0x100,(char *)&param_1,iVar3,(LPWSTR)&local_8,3,0,1);
    if (iVar3 != 0) {
      if (iVar3 == 1) {
        uVar1 = (uint)local_8 & 0xff;
      }
      else {
        uVar1 = (uint)local_8 & 0xffff;
      }
    }
  }
  return uVar1;
}



/* 0041be4b FUN_0041be4b undefined4 __cdecl FUN_0041be4b(int param_1, int param_2) */

undefined4 __cdecl FUN_0041be4b(int param_1,int param_2)

{
  int *piVar1;
  int iVar2;
  
  if ((*(uint *)(param_1 + (param_2 / 0x20) * 4) & ~(-1 << (0x1fU - (char)(param_2 % 0x20) & 0x1f)))
      != 0) {
    return 0;
  }
  iVar2 = param_2 / 0x20 + 1;
  if (iVar2 < 3) {
    piVar1 = (int *)(param_1 + iVar2 * 4);
    do {
      if (*piVar1 != 0) {
        return 0;
      }
      iVar2 = iVar2 + 1;
      piVar1 = piVar1 + 1;
    } while (iVar2 < 3);
  }
  return 1;
}



/* 0041be94 FUN_0041be94 undefined __cdecl FUN_0041be94(int param_1, int param_2) */

void __cdecl FUN_0041be94(int param_1,int param_2)

{
  int iVar1;
  int iVar2;
  uint *puVar3;
  
  puVar3 = (uint *)(param_1 + (param_2 / 0x20) * 4);
  iVar1 = FUN_0041e31a(*puVar3,1 << (0x1fU - (char)(param_2 % 0x20) & 0x1f),puVar3);
  iVar2 = param_2 / 0x20 + -1;
  if (-1 < iVar2) {
    puVar3 = (uint *)(param_1 + iVar2 * 4);
    do {
      if (iVar1 == 0) {
        return;
      }
      iVar1 = FUN_0041e31a(*puVar3,1,puVar3);
      iVar2 = iVar2 + -1;
      puVar3 = puVar3 + -1;
    } while (-1 < iVar2);
  }
  return;
}



/* 0041beea FUN_0041beea undefined4 __cdecl FUN_0041beea(int param_1, int param_2) */

undefined4 __cdecl FUN_0041beea(int param_1,int param_2)

{
  uint *puVar1;
  int iVar2;
  byte bVar3;
  int iVar4;
  undefined4 *puVar5;
  undefined4 local_8;
  
  local_8 = 0;
  puVar1 = (uint *)(param_1 + (param_2 / 0x20) * 4);
  bVar3 = 0x1f - (char)(param_2 % 0x20);
  if (((*puVar1 & 1 << (bVar3 & 0x1f)) != 0) &&
     (iVar2 = FUN_0041be4b(param_1,param_2 + 1), iVar2 == 0)) {
    local_8 = FUN_0041be94(param_1,param_2 + -1);
  }
  *puVar1 = *puVar1 & -1 << (bVar3 & 0x1f);
  iVar2 = param_2 / 0x20 + 1;
  if (iVar2 < 3) {
    puVar5 = (undefined4 *)(param_1 + iVar2 * 4);
    for (iVar4 = 3 - iVar2; iVar4 != 0; iVar4 = iVar4 + -1) {
      *puVar5 = 0;
      puVar5 = puVar5 + 1;
    }
  }
  return local_8;
}



/* 0041bf76 FUN_0041bf76 undefined __cdecl FUN_0041bf76(int param_1, undefined4 * param_2) */

void __cdecl FUN_0041bf76(int param_1,undefined4 *param_2)

{
  int iVar1;
  int iVar2;
  
  iVar1 = param_1 - (int)param_2;
  iVar2 = 3;
  do {
    *(undefined4 *)(iVar1 + (int)param_2) = *param_2;
    param_2 = param_2 + 1;
    iVar2 = iVar2 + -1;
  } while (iVar2 != 0);
  return;
}



/* 0041bf91 FUN_0041bf91 undefined __cdecl FUN_0041bf91(undefined4 * param_1) */

void __cdecl FUN_0041bf91(undefined4 *param_1)

{
  *param_1 = 0;
  param_1[1] = 0;
  param_1[2] = 0;
  return;
}



/* 0041bf9d FUN_0041bf9d undefined4 __cdecl FUN_0041bf9d(int * param_1) */

undefined4 __cdecl FUN_0041bf9d(int *param_1)

{
  int iVar1;
  
  iVar1 = 0;
  do {
    if (*param_1 != 0) {
      return 0;
    }
    iVar1 = iVar1 + 1;
    param_1 = param_1 + 1;
  } while (iVar1 < 3);
  return 1;
}



/* 0041bfb8 FUN_0041bfb8 undefined __cdecl FUN_0041bfb8(uint * param_1, uint param_2) */

void __cdecl FUN_0041bfb8(uint *param_1,uint param_2)

{
  uint uVar1;
  int iVar2;
  byte bVar3;
  int iVar4;
  int iVar5;
  uint *puVar6;
  int local_8;
  
  local_8 = 3;
  iVar2 = (int)param_2 / 0x20;
  iVar5 = (int)param_2 % 0x20;
  param_2 = 0;
  bVar3 = (byte)iVar5;
  puVar6 = param_1;
  do {
    uVar1 = *puVar6;
    *puVar6 = uVar1 >> (bVar3 & 0x1f) | param_2;
    puVar6 = puVar6 + 1;
    param_2 = (uVar1 & ~(-1 << (bVar3 & 0x1f))) << (0x20 - bVar3 & 0x1f);
    local_8 = local_8 + -1;
  } while (local_8 != 0);
  iVar5 = 2;
  iVar4 = 8;
  do {
    if (iVar5 < iVar2) {
      *(undefined4 *)(iVar4 + (int)param_1) = 0;
    }
    else {
      *(undefined4 *)(iVar4 + (int)param_1) = *(undefined4 *)(iVar4 + iVar2 * -4 + (int)param_1);
    }
    iVar5 = iVar5 + -1;
    iVar4 = iVar4 + -4;
  } while (-1 < iVar4);
  return;
}



/* 0041c045 FUN_0041c045 undefined4 __cdecl FUN_0041c045(ushort * param_1, uint * param_2, int * param_3) */

undefined4 __cdecl FUN_0041c045(ushort *param_1,uint *param_2,int *param_3)

{
  ushort uVar1;
  int iVar2;
  uint uVar3;
  int iVar4;
  undefined4 uVar5;
  undefined4 local_1c [3];
  uint local_10;
  uint local_c;
  int local_8;
  
  uVar1 = param_1[5];
  local_10 = *(uint *)(param_1 + 3);
  local_c = *(uint *)(param_1 + 1);
  uVar3 = uVar1 & 0x7fff;
  iVar4 = uVar3 - 0x3fff;
  local_8 = (uint)*param_1 << 0x10;
  if (iVar4 == -0x3fff) {
    iVar4 = 0;
    iVar2 = FUN_0041bf9d((int *)&local_10);
    if (iVar2 != 0) {
LAB_0041c171:
      uVar5 = 0;
      goto LAB_0041c173;
    }
    FUN_0041bf91(&local_10);
  }
  else {
    FUN_0041bf76((int)local_1c,&local_10);
    iVar2 = FUN_0041beea((int)&local_10,param_3[2]);
    if (iVar2 != 0) {
      iVar4 = uVar3 - 0x3ffe;
    }
    iVar2 = param_3[1];
    if (iVar4 < iVar2 - param_3[2]) {
      FUN_0041bf91(&local_10);
    }
    else {
      if (iVar2 < iVar4) {
        if (*param_3 <= iVar4) {
          FUN_0041bf91(&local_10);
          local_10 = local_10 | 0x80000000;
          FUN_0041bfb8(&local_10,param_3[3]);
          iVar4 = param_3[5] + *param_3;
          uVar5 = 1;
          goto LAB_0041c173;
        }
        local_10 = local_10 & 0x7fffffff;
        iVar4 = param_3[5] + iVar4;
        FUN_0041bfb8(&local_10,param_3[3]);
        goto LAB_0041c171;
      }
      FUN_0041bf76((int)&local_10,local_1c);
      FUN_0041bfb8(&local_10,iVar2 - iVar4);
      FUN_0041beea((int)&local_10,param_3[2]);
      FUN_0041bfb8(&local_10,param_3[3] + 1);
    }
  }
  iVar4 = 0;
  uVar5 = 2;
LAB_0041c173:
  local_10 = iVar4 << (0x1fU - (char)param_3[3] & 0x1f) |
             -(uint)((uVar1 & 0x8000) != 0) & 0x80000000 | local_10;
  if (param_3[4] == 0x40) {
    param_2[1] = local_10;
    *param_2 = local_c;
  }
  else if (param_3[4] == 0x20) {
    *param_2 = local_10;
  }
  return uVar5;
}



/* 0041c1b1 FUN_0041c1b1 undefined __cdecl FUN_0041c1b1(ushort * param_1, uint * param_2) */

void __cdecl FUN_0041c1b1(ushort *param_1,uint *param_2)

{
  FUN_0041c045(param_1,param_2,(int *)&DAT_004293b0);
  return;
}



/* 0041c1c7 FUN_0041c1c7 undefined __cdecl FUN_0041c1c7(ushort * param_1, uint * param_2) */

void __cdecl FUN_0041c1c7(ushort *param_1,uint *param_2)

{
  FUN_0041c045(param_1,param_2,(int *)&DAT_004293c8);
  return;
}



/* 0041c1dd FUN_0041c1dd undefined __thiscall FUN_0041c1dd(void * this, uint * param_1, byte * param_2) */

void __thiscall FUN_0041c1dd(void *this,uint *param_1,byte *param_2)

{
  ushort local_10 [6];
  
  FUN_0041e4bb(this,local_10,(int *)&param_2,param_2,0,0,0,0);
  FUN_0041c1b1(local_10,param_1);
  return;
}



/* 0041c20a FUN_0041c20a undefined __thiscall FUN_0041c20a(void * this, uint * param_1, byte * param_2) */

void __thiscall FUN_0041c20a(void *this,uint *param_1,byte *param_2)

{
  ushort local_10 [6];
  
  FUN_0041e4bb(this,local_10,(int *)&param_2,param_2,0,0,0,0);
  FUN_0041c1c7(local_10,param_1);
  return;
}



/* 0041c237 FUN_0041c237 undefined __cdecl FUN_0041c237(char * param_1, int param_2, int param_3) */

void __cdecl FUN_0041c237(char *param_1,int param_2,int param_3)

{
  char *_Str;
  char *pcVar1;
  char *pcVar2;
  size_t sVar3;
  char *pcVar4;
  char cVar5;
  
  pcVar1 = param_1;
  pcVar4 = *(char **)(param_3 + 0xc);
  _Str = param_1 + 1;
  *param_1 = '0';
  pcVar2 = _Str;
  if (0 < param_2) {
    param_1 = (char *)param_2;
    param_2 = 0;
    do {
      cVar5 = *pcVar4;
      if (cVar5 == '\0') {
        cVar5 = '0';
      }
      else {
        pcVar4 = pcVar4 + 1;
      }
      *pcVar2 = cVar5;
      pcVar2 = pcVar2 + 1;
      param_1 = param_1 + -1;
    } while (param_1 != (char *)0x0);
  }
  *pcVar2 = '\0';
  if ((-1 < param_2) && ('4' < *pcVar4)) {
    while (pcVar2 = pcVar2 + -1, *pcVar2 == '9') {
      *pcVar2 = '0';
    }
    *pcVar2 = *pcVar2 + '\x01';
  }
  if (*pcVar1 == '1') {
    *(int *)(param_3 + 4) = *(int *)(param_3 + 4) + 1;
  }
  else {
    sVar3 = _strlen(_Str);
    FUN_0041c430((undefined4 *)pcVar1,(undefined4 *)_Str,sVar3 + 1);
  }
  return;
}



/* 0041c2ae FUN_0041c2ae undefined * __stdcall FUN_0041c2ae(void) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined * FUN_0041c2ae(void)

{
  undefined4 in_stack_ffffffd8;
  undefined2 uVar1;
  uint local_10;
  uint uStack_c;
  undefined2 uStack_8;
  
  uVar1 = (undefined2)((uint)in_stack_ffffffd8 >> 0x10);
  FUN_0041c312(&local_10,(uint *)&stack0x00000004);
  _DAT_00468bb0 = FUN_0041e98c(local_10,uStack_c,CONCAT22(uVar1,uStack_8),0x11,0,&DAT_00468b88);
  _DAT_00468ba8 = (int)DAT_00468b8a;
  _DAT_00468bac = (int)DAT_00468b88;
  _DAT_00468bb4 = &DAT_00468b8c;
  return &DAT_00468ba8;
}



/* 0041c312 FUN_0041c312 undefined __cdecl FUN_0041c312(uint * param_1, uint * param_2) */

void __cdecl FUN_0041c312(uint *param_1,uint *param_2)

{
  ushort uVar1;
  uint uVar2;
  uint uVar3;
  int iVar4;
  uint local_8;
  
  uVar1 = *(ushort *)((int)param_2 + 6);
  uVar3 = (uVar1 & 0x7ff0) >> 4;
  uVar2 = *param_2;
  local_8 = 0x80000000;
  if (uVar3 == 0) {
    if (((param_2[1] & 0xfffff) == 0) && (uVar2 == 0)) {
      param_1[1] = 0;
      *param_1 = 0;
      *(undefined2 *)(param_1 + 2) = 0;
      return;
    }
    iVar4 = 0x3c01;
    local_8 = 0;
  }
  else if (uVar3 == 0x7ff) {
    iVar4 = 0x7fff;
  }
  else {
    iVar4 = uVar3 + 0x3c00;
  }
  local_8 = uVar2 >> 0x15 | (param_2[1] & 0xfffff) << 0xb | local_8;
  param_1[1] = local_8;
  *param_1 = uVar2 << 0xb;
  while ((local_8 & 0x80000000) == 0) {
    local_8 = *param_1 >> 0x1f | local_8 * 2;
    *param_1 = *param_1 * 2;
    param_1[1] = local_8;
    iVar4 = iVar4 + 0xffff;
  }
  *(ushort *)(param_1 + 2) = uVar1 & 0x8000 | (ushort)iVar4;
  return;
}



/* 0041c3d0 _memset void * __cdecl _memset(void * _Dst, int _Val, size_t _Size) */

/* Library Function - Single Match
    _memset
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

void * __cdecl _memset(void *_Dst,int _Val,size_t _Size)

{
  uint uVar1;
  uint uVar2;
  size_t sVar3;
  uint *puVar4;
  
  if (_Size == 0) {
    return _Dst;
  }
  uVar1 = _Val & 0xff;
  puVar4 = _Dst;
  if (3 < _Size) {
    uVar2 = -(int)_Dst & 3;
    sVar3 = _Size;
    if (uVar2 != 0) {
      sVar3 = _Size - uVar2;
      do {
        *(undefined1 *)puVar4 = (undefined1)_Val;
        puVar4 = (uint *)((int)puVar4 + 1);
        uVar2 = uVar2 - 1;
      } while (uVar2 != 0);
    }
    uVar1 = uVar1 * 0x1010101;
    _Size = sVar3 & 3;
    uVar2 = sVar3 >> 2;
    if (uVar2 != 0) {
      for (; uVar2 != 0; uVar2 = uVar2 - 1) {
        *puVar4 = uVar1;
        puVar4 = puVar4 + 1;
      }
      if (_Size == 0) {
        return _Dst;
      }
    }
  }
  do {
    *(char *)puVar4 = (char)uVar1;
    puVar4 = (uint *)((int)puVar4 + 1);
    _Size = _Size - 1;
  } while (_Size != 0);
  return _Dst;
}



/* 0041c430 FUN_0041c430 undefined4 * __cdecl FUN_0041c430(undefined4 * param_1, undefined4 * param_2, uint param_3) */

undefined4 * __cdecl FUN_0041c430(undefined4 *param_1,undefined4 *param_2,uint param_3)

{
  uint uVar1;
  uint uVar2;
  undefined4 *puVar3;
  undefined4 *puVar4;
  
  if ((param_2 < param_1) && (param_1 < (undefined4 *)(param_3 + (int)param_2))) {
    puVar3 = (undefined4 *)((param_3 - 4) + (int)param_2);
    puVar4 = (undefined4 *)((param_3 - 4) + (int)param_1);
    if (((uint)puVar4 & 3) == 0) {
      uVar1 = param_3 >> 2;
      uVar2 = param_3 & 3;
      if (7 < uVar1) {
        for (; uVar1 != 0; uVar1 = uVar1 - 1) {
          *puVar4 = *puVar3;
          puVar3 = puVar3 + -1;
          puVar4 = puVar4 + -1;
        }
        switch(uVar2) {
        case 0:
          return param_1;
        case 2:
          goto switchD_0041c5e7_caseD_2;
        case 3:
          goto switchD_0041c5e7_caseD_3;
        }
        goto switchD_0041c5e7_caseD_1;
      }
    }
    else {
      switch(param_3) {
      case 0:
        goto switchD_0041c5e7_caseD_0;
      case 1:
        goto switchD_0041c5e7_caseD_1;
      case 2:
        goto switchD_0041c5e7_caseD_2;
      case 3:
        goto switchD_0041c5e7_caseD_3;
      default:
        uVar1 = param_3 - ((uint)puVar4 & 3);
        switch((uint)puVar4 & 3) {
        case 1:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          puVar3 = (undefined4 *)((int)puVar3 + -1);
          uVar1 = uVar1 >> 2;
          puVar4 = (undefined4 *)((int)puVar4 - 1);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_0041c5e7_caseD_2;
            case 3:
              goto switchD_0041c5e7_caseD_3;
            }
            goto switchD_0041c5e7_caseD_1;
          }
          break;
        case 2:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          uVar1 = uVar1 >> 2;
          *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
          puVar3 = (undefined4 *)((int)puVar3 + -2);
          puVar4 = (undefined4 *)((int)puVar4 - 2);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_0041c5e7_caseD_2;
            case 3:
              goto switchD_0041c5e7_caseD_3;
            }
            goto switchD_0041c5e7_caseD_1;
          }
          break;
        case 3:
          uVar2 = uVar1 & 3;
          *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
          *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
          uVar1 = uVar1 >> 2;
          *(undefined1 *)((int)puVar4 + 1) = *(undefined1 *)((int)puVar3 + 1);
          puVar3 = (undefined4 *)((int)puVar3 + -3);
          puVar4 = (undefined4 *)((int)puVar4 - 3);
          if (7 < uVar1) {
            for (; uVar1 != 0; uVar1 = uVar1 - 1) {
              *puVar4 = *puVar3;
              puVar3 = puVar3 + -1;
              puVar4 = puVar4 + -1;
            }
            switch(uVar2) {
            case 0:
              return param_1;
            case 2:
              goto switchD_0041c5e7_caseD_2;
            case 3:
              goto switchD_0041c5e7_caseD_3;
            }
            goto switchD_0041c5e7_caseD_1;
          }
        }
      }
    }
    switch(uVar1) {
    case 7:
      puVar4[7 - uVar1] = puVar3[7 - uVar1];
    case 6:
      puVar4[6 - uVar1] = puVar3[6 - uVar1];
    case 5:
      puVar4[5 - uVar1] = puVar3[5 - uVar1];
    case 4:
      puVar4[4 - uVar1] = puVar3[4 - uVar1];
    case 3:
      puVar4[3 - uVar1] = puVar3[3 - uVar1];
    case 2:
      puVar4[2 - uVar1] = puVar3[2 - uVar1];
    case 1:
      puVar4[1 - uVar1] = puVar3[1 - uVar1];
      puVar3 = puVar3 + -uVar1;
      puVar4 = puVar4 + -uVar1;
    }
    switch(uVar2) {
    case 1:
switchD_0041c5e7_caseD_1:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      return param_1;
    case 2:
switchD_0041c5e7_caseD_2:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
      return param_1;
    case 3:
switchD_0041c5e7_caseD_3:
      *(undefined1 *)((int)puVar4 + 3) = *(undefined1 *)((int)puVar3 + 3);
      *(undefined1 *)((int)puVar4 + 2) = *(undefined1 *)((int)puVar3 + 2);
      *(undefined1 *)((int)puVar4 + 1) = *(undefined1 *)((int)puVar3 + 1);
      return param_1;
    }
switchD_0041c5e7_caseD_0:
    return param_1;
  }
  puVar3 = param_1;
  if (((uint)param_1 & 3) == 0) {
    uVar1 = param_3 >> 2;
    uVar2 = param_3 & 3;
    if (7 < uVar1) {
      for (; uVar1 != 0; uVar1 = uVar1 - 1) {
        *puVar3 = *param_2;
        param_2 = param_2 + 1;
        puVar3 = puVar3 + 1;
      }
      switch(uVar2) {
      case 0:
        return param_1;
      case 2:
        goto switchD_0041c465_caseD_2;
      case 3:
        goto switchD_0041c465_caseD_3;
      }
      goto switchD_0041c465_caseD_1;
    }
  }
  else {
    switch(param_3) {
    case 0:
      goto switchD_0041c465_caseD_0;
    case 1:
      goto switchD_0041c465_caseD_1;
    case 2:
      goto switchD_0041c465_caseD_2;
    case 3:
      goto switchD_0041c465_caseD_3;
    default:
      uVar1 = (param_3 - 4) + ((uint)param_1 & 3);
      switch((uint)param_1 & 3) {
      case 1:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        *(undefined1 *)((int)param_1 + 1) = *(undefined1 *)((int)param_2 + 1);
        uVar1 = uVar1 >> 2;
        *(undefined1 *)((int)param_1 + 2) = *(undefined1 *)((int)param_2 + 2);
        param_2 = (undefined4 *)((int)param_2 + 3);
        puVar3 = (undefined4 *)((int)param_1 + 3);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_0041c465_caseD_2;
          case 3:
            goto switchD_0041c465_caseD_3;
          }
          goto switchD_0041c465_caseD_1;
        }
        break;
      case 2:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        uVar1 = uVar1 >> 2;
        *(undefined1 *)((int)param_1 + 1) = *(undefined1 *)((int)param_2 + 1);
        param_2 = (undefined4 *)((int)param_2 + 2);
        puVar3 = (undefined4 *)((int)param_1 + 2);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_0041c465_caseD_2;
          case 3:
            goto switchD_0041c465_caseD_3;
          }
          goto switchD_0041c465_caseD_1;
        }
        break;
      case 3:
        uVar2 = uVar1 & 3;
        *(undefined1 *)param_1 = *(undefined1 *)param_2;
        param_2 = (undefined4 *)((int)param_2 + 1);
        uVar1 = uVar1 >> 2;
        puVar3 = (undefined4 *)((int)param_1 + 1);
        if (7 < uVar1) {
          for (; uVar1 != 0; uVar1 = uVar1 - 1) {
            *puVar3 = *param_2;
            param_2 = param_2 + 1;
            puVar3 = puVar3 + 1;
          }
          switch(uVar2) {
          case 0:
            return param_1;
          case 2:
            goto switchD_0041c465_caseD_2;
          case 3:
            goto switchD_0041c465_caseD_3;
          }
          goto switchD_0041c465_caseD_1;
        }
      }
    }
  }
  switch(uVar1) {
  case 7:
    puVar3[uVar1 - 7] = param_2[uVar1 - 7];
  case 6:
    puVar3[uVar1 - 6] = param_2[uVar1 - 6];
  case 5:
    puVar3[uVar1 - 5] = param_2[uVar1 - 5];
  case 4:
    puVar3[uVar1 - 4] = param_2[uVar1 - 4];
  case 3:
    puVar3[uVar1 - 3] = param_2[uVar1 - 3];
  case 2:
    puVar3[uVar1 - 2] = param_2[uVar1 - 2];
  case 1:
    puVar3[uVar1 - 1] = param_2[uVar1 - 1];
    param_2 = param_2 + uVar1;
    puVar3 = puVar3 + uVar1;
  }
  switch(uVar2) {
  case 1:
switchD_0041c465_caseD_1:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    return param_1;
  case 2:
switchD_0041c465_caseD_2:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    *(undefined1 *)((int)puVar3 + 1) = *(undefined1 *)((int)param_2 + 1);
    return param_1;
  case 3:
switchD_0041c465_caseD_3:
    *(undefined1 *)puVar3 = *(undefined1 *)param_2;
    *(undefined1 *)((int)puVar3 + 1) = *(undefined1 *)((int)param_2 + 1);
    *(undefined1 *)((int)puVar3 + 2) = *(undefined1 *)((int)param_2 + 2);
    return param_1;
  }
switchD_0041c465_caseD_0:
  return param_1;
}



/* 0041c765 FUN_0041c765 undefined __stdcall FUN_0041c765(void) */

void FUN_0041c765(void)

{
  __amsg_exit(2);
  return;
}



/* 0041c76e FUN_0041c76e undefined __thiscall FUN_0041c76e(void * this, byte * param_1, int * param_2, void * param_3) */

void __thiscall FUN_0041c76e(void *this,byte *param_1,int *param_2,void *param_3)

{
  FUN_0041c785(this,param_1,param_2,param_3,0);
  return;
}



/* 0041c785 FUN_0041c785 void * __thiscall FUN_0041c785(void * this, byte * param_1, int * param_2, void * param_3, uint param_4) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void * __thiscall FUN_0041c785(void *this,byte *param_1,int *param_2,void *param_3,uint param_4)

{
  byte *pbVar1;
  void *pvVar2;
  uint uVar3;
  void *pvVar4;
  uint uVar5;
  void *this_00;
  byte bVar6;
  undefined *puVar7;
  void *local_c;
  byte *local_8;
  
  local_c = (void *)0x0;
  bVar6 = *param_1;
  pbVar1 = param_1;
  while( true ) {
    local_8 = pbVar1 + 1;
    if (DAT_004293a0 < 2) {
      uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 8;
      this = PTR_DAT_00428e00;
    }
    else {
      puVar7 = (undefined *)0x8;
      uVar3 = FUN_0041bd0b(this,(uint)bVar6,8);
      this = puVar7;
    }
    if (uVar3 == 0) break;
    bVar6 = *local_8;
    pbVar1 = local_8;
  }
  if (bVar6 == 0x2d) {
    param_4 = param_4 | 2;
LAB_0041c7e0:
    bVar6 = *local_8;
    local_8 = pbVar1 + 2;
  }
  else if (bVar6 == 0x2b) goto LAB_0041c7e0;
  if ((((int)param_3 < 0) || (param_3 == (void *)0x1)) || (0x24 < (int)param_3)) {
    if (param_2 != (int *)0x0) {
      *param_2 = (int)param_1;
    }
    return (void *)0x0;
  }
  this_00 = (void *)0x10;
  if (param_3 == (void *)0x0) {
    if (bVar6 != 0x30) {
      param_3 = (void *)0xa;
      goto LAB_0041c84a;
    }
    if ((*local_8 != 0x78) && (*local_8 != 0x58)) {
      param_3 = (void *)0x8;
      goto LAB_0041c84a;
    }
    param_3 = (void *)0x10;
  }
  if (((param_3 == (void *)0x10) && (bVar6 == 0x30)) && ((*local_8 == 0x78 || (*local_8 == 0x58))))
  {
    bVar6 = local_8[1];
    local_8 = local_8 + 2;
  }
LAB_0041c84a:
  pvVar4 = (void *)(0xffffffff / ZEXT48(param_3));
  do {
    uVar3 = (uint)bVar6;
    if (DAT_004293a0 < 2) {
      uVar5 = (byte)PTR_DAT_00428e00[uVar3 * 2] & 4;
    }
    else {
      pvVar2 = (void *)0x4;
      uVar5 = FUN_0041bd0b(this_00,uVar3,4);
      this_00 = pvVar2;
    }
    if (uVar5 == 0) {
      if (DAT_004293a0 < 2) {
        uVar3 = *(ushort *)(PTR_DAT_00428e00 + uVar3 * 2) & 0x103;
      }
      else {
        pvVar2 = (void *)0x103;
        uVar3 = FUN_0041bd0b(this_00,uVar3,0x103);
        this_00 = pvVar2;
      }
      if (uVar3 == 0) {
LAB_0041c8f6:
        local_8 = local_8 + -1;
        if ((param_4 & 8) == 0) {
          if (param_2 != (int *)0x0) {
            local_8 = param_1;
          }
          local_c = (void *)0x0;
        }
        else if (((param_4 & 4) != 0) ||
                (((param_4 & 1) == 0 &&
                 ((((param_4 & 2) != 0 && ((void *)0x80000000 < local_c)) ||
                  (((param_4 & 2) == 0 && ((void *)0x7fffffff < local_c)))))))) {
          _DAT_00468a24 = 0x22;
          if ((param_4 & 1) == 0) {
            local_c = (void *)(((param_4 & 2) != 0) + 0x7fffffff);
          }
          else {
            local_c = (void *)0xffffffff;
          }
        }
        if (param_2 != (int *)0x0) {
          *param_2 = (int)local_8;
        }
        if ((param_4 & 2) == 0) {
          return local_c;
        }
        return (void *)-(int)local_c;
      }
      uVar3 = FUN_0041ec1f(this_00,(int)(char)bVar6);
      this_00 = (void *)(uVar3 - 0x37);
    }
    else {
      this_00 = (void *)((char)bVar6 + -0x30);
    }
    if (param_3 <= this_00) goto LAB_0041c8f6;
    if ((local_c < pvVar4) ||
       ((local_c == pvVar4 && (this_00 <= (void *)(0xffffffff % ZEXT48(param_3)))))) {
      local_c = (void *)((int)local_c * (int)param_3 + (int)this_00);
      param_4 = param_4 | 8;
    }
    else {
      param_4 = param_4 | 0xc;
    }
    bVar6 = *local_8;
    local_8 = local_8 + 1;
  } while( true );
}



/* 0041c9a0 _strchr char * __cdecl _strchr(char * _Str, int _Val) */

/* Library Function - Single Match
    _strchr
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

char * __cdecl _strchr(char *_Str,int _Val)

{
  uint uVar1;
  char cVar2;
  uint uVar3;
  uint uVar4;
  uint *puVar5;
  
  while (((uint)_Str & 3) != 0) {
    uVar1 = *(uint *)_Str;
    if ((char)uVar1 == (char)_Val) {
      return (char *)(uint *)_Str;
    }
    _Str = (char *)((int)_Str + 1);
    if ((char)uVar1 == '\0') {
      return (char *)0x0;
    }
  }
  while( true ) {
    while( true ) {
      uVar1 = *(uint *)_Str;
      uVar4 = uVar1 ^ CONCAT22(CONCAT11((char)_Val,(char)_Val),CONCAT11((char)_Val,(char)_Val));
      uVar3 = uVar1 ^ 0xffffffff ^ uVar1 + 0x7efefeff;
      puVar5 = (uint *)((int)_Str + 4);
      if (((uVar4 ^ 0xffffffff ^ uVar4 + 0x7efefeff) & 0x81010100) != 0) break;
      _Str = (char *)puVar5;
      if ((uVar3 & 0x81010100) != 0) {
        if ((uVar3 & 0x1010100) != 0) {
          return (char *)0x0;
        }
        if ((uVar1 + 0x7efefeff & 0x80000000) == 0) {
          return (char *)0x0;
        }
      }
    }
    uVar1 = *(uint *)_Str;
    if ((char)uVar1 == (char)_Val) {
      return (char *)(uint *)_Str;
    }
    if ((char)uVar1 == '\0') {
      return (char *)0x0;
    }
    cVar2 = (char)(uVar1 >> 8);
    if (cVar2 == (char)_Val) {
      return (char *)((int)_Str + 1);
    }
    if (cVar2 == '\0') {
      return (char *)0x0;
    }
    cVar2 = (char)(uVar1 >> 0x10);
    if (cVar2 == (char)_Val) {
      return (char *)((int)_Str + 2);
    }
    if (cVar2 == '\0') break;
    cVar2 = (char)(uVar1 >> 0x18);
    if (cVar2 == (char)_Val) {
      return (char *)((int)_Str + 3);
    }
    _Str = (char *)puVar5;
    if (cVar2 == '\0') {
      return (char *)0x0;
    }
  }
  return (char *)0x0;
}



/* 0041ca60 _strstr char * __cdecl _strstr(char * _Str, char * _SubStr) */

/* Library Function - Single Match
    _strstr
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

char * __cdecl _strstr(char *_Str,char *_SubStr)

{
  char *pcVar1;
  char *pcVar2;
  char cVar3;
  uint uVar4;
  char cVar5;
  uint uVar6;
  uint uVar7;
  char *pcVar8;
  uint *puVar9;
  char *pcVar10;
  
  cVar3 = *_SubStr;
  if (cVar3 == '\0') {
    return _Str;
  }
  if (_SubStr[1] == '\0') {
    while (((uint)_Str & 3) != 0) {
      uVar4 = *(uint *)_Str;
      if ((char)uVar4 == cVar3) {
        return (char *)(uint *)_Str;
      }
      _Str = (char *)((int)_Str + 1);
      if ((char)uVar4 == '\0') {
        return (char *)0x0;
      }
    }
    while( true ) {
      while( true ) {
        uVar4 = *(uint *)_Str;
        uVar7 = uVar4 ^ CONCAT22(CONCAT11(cVar3,cVar3),CONCAT11(cVar3,cVar3));
        uVar6 = uVar4 ^ 0xffffffff ^ uVar4 + 0x7efefeff;
        puVar9 = (uint *)((int)_Str + 4);
        if (((uVar7 ^ 0xffffffff ^ uVar7 + 0x7efefeff) & 0x81010100) != 0) break;
        _Str = (char *)puVar9;
        if ((uVar6 & 0x81010100) != 0) {
          if ((uVar6 & 0x1010100) != 0) {
            return (char *)0x0;
          }
          if ((uVar4 + 0x7efefeff & 0x80000000) == 0) {
            return (char *)0x0;
          }
        }
      }
      uVar4 = *(uint *)_Str;
      if ((char)uVar4 == cVar3) {
        return (char *)(uint *)_Str;
      }
      if ((char)uVar4 == '\0') {
        return (char *)0x0;
      }
      cVar5 = (char)(uVar4 >> 8);
      if (cVar5 == cVar3) {
        return (char *)((int)_Str + 1);
      }
      if (cVar5 == '\0') {
        return (char *)0x0;
      }
      cVar5 = (char)(uVar4 >> 0x10);
      if (cVar5 == cVar3) {
        return (char *)((int)_Str + 2);
      }
      if (cVar5 == '\0') break;
      cVar5 = (char)(uVar4 >> 0x18);
      if (cVar5 == cVar3) {
        return (char *)((int)_Str + 3);
      }
      _Str = (char *)puVar9;
      if (cVar5 == '\0') {
        return (char *)0x0;
      }
    }
    return (char *)0x0;
  }
  do {
    cVar5 = *_Str;
    do {
      while (_Str = _Str + 1, cVar5 != cVar3) {
        if (cVar5 == '\0') {
          return (char *)0x0;
        }
        cVar5 = *_Str;
      }
      cVar5 = *_Str;
      pcVar10 = _Str + 1;
      pcVar8 = _SubStr;
    } while (cVar5 != _SubStr[1]);
    do {
      if (pcVar8[2] == '\0') {
LAB_0041cad3:
        return _Str + -1;
      }
      if (*pcVar10 != pcVar8[2]) break;
      pcVar1 = pcVar8 + 3;
      if (*pcVar1 == '\0') goto LAB_0041cad3;
      pcVar2 = pcVar10 + 1;
      pcVar8 = pcVar8 + 2;
      pcVar10 = pcVar10 + 2;
    } while (*pcVar1 == *pcVar2);
  } while( true );
}



/* 0041cae0 _strncmp int __cdecl _strncmp(char * _Str1, char * _Str2, size_t _MaxCount) */

/* Library Function - Single Match
    _strncmp
   
   Libraries: Visual Studio 1998 Debug, Visual Studio 1998 Release */

int __cdecl _strncmp(char *_Str1,char *_Str2,size_t _MaxCount)

{
  char cVar1;
  char cVar2;
  size_t sVar3;
  int iVar4;
  uint uVar5;
  char *pcVar6;
  char *pcVar7;
  
  uVar5 = 0;
  sVar3 = _MaxCount;
  pcVar6 = _Str1;
  if (_MaxCount != 0) {
    do {
      if (sVar3 == 0) break;
      sVar3 = sVar3 - 1;
      cVar1 = *pcVar6;
      pcVar6 = pcVar6 + 1;
    } while (cVar1 != '\0');
    iVar4 = _MaxCount - sVar3;
    do {
      pcVar6 = _Str2;
      pcVar7 = _Str1;
      if (iVar4 == 0) break;
      iVar4 = iVar4 + -1;
      pcVar7 = _Str1 + 1;
      pcVar6 = _Str2 + 1;
      cVar2 = *_Str1;
      cVar1 = *_Str2;
      _Str2 = pcVar6;
      _Str1 = pcVar7;
    } while (cVar1 == cVar2);
    uVar5 = 0;
    if ((byte)pcVar6[-1] <= (byte)pcVar7[-1]) {
      if (pcVar6[-1] == pcVar7[-1]) {
        return 0;
      }
      uVar5 = 0xfffffffe;
    }
    uVar5 = ~uVar5;
  }
  return uVar5;
}



/* 0041cb20 FUN_0041cb20 uint __cdecl FUN_0041cb20(int param_1, uint param_2, ushort param_3, undefined4 param_4, uint param_5, uint param_6) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint __cdecl
FUN_0041cb20(int param_1,uint param_2,ushort param_3,undefined4 param_4,uint param_5,uint param_6)

{
  float10 fVar1;
  uint uVar2;
  float10 fVar3;
  
  fVar1 = (float10)CONCAT28(param_3,CONCAT44(param_2,param_1));
  while (!CARRY4(param_2,param_2)) {
    if (param_1 == 0 && param_2 == 0) {
      return 0;
    }
    if ((param_3 & 0x7fff) != 0) {
      return param_3 & 0x7fff;
    }
    uVar2 = param_6 & 0x7fff;
    if (uVar2 == 0) {
      if (CARRY4(param_5,param_5)) {
        return param_5 * 2;
      }
    }
    else if ((uVar2 == 0x7fff) || (uVar2 = param_5 * 2, !CARRY4(param_5,param_5))) {
      return uVar2;
    }
    fVar3 = fVar1 * (float10)_DAT_004293f8;
    param_1 = SUB104(fVar3,0);
    param_3 = (ushort)((unkuint10)fVar3 >> 0x40);
    param_2 = (uint)((unkuint10)fVar3 >> 0x20);
  }
  uVar2 = param_2 * 2 ^ 0xe000000;
  if ((uVar2 & 0xe000000) != 0) {
    return uVar2;
  }
  uVar2 = (param_2 & 0x7fffffff) >> 0x1b;
  if ((&DAT_004293e0)[uVar2] != '\0') {
    if (((param_3 & 0x7fff) != 0) && ((param_3 & 0x7fff) != 0x7fff)) {
      if ((param_6 & 0x7fff) != 1) {
        return param_6 & 0x7fff;
      }
      return 1;
    }
    return param_3 & 0x7fff;
  }
  return uVar2;
}



/* 0041d311 FUN_0041d311 undefined4 __stdcall FUN_0041d311(void) */

undefined4 FUN_0041d311(void)

{
  undefined4 in_EAX;
  unkbyte10 in_ST0;
  unkbyte10 in_ST1;
  undefined2 in_stack_ffffffe6;
  
  FUN_0041cb20((int)in_ST1,(uint)((unkuint10)in_ST1 >> 0x20),(ushort)((unkuint10)in_ST1 >> 0x40),
               (int)in_ST0,(uint)((unkuint10)in_ST0 >> 0x20),
               CONCAT22(in_stack_ffffffe6,(short)((unkuint10)in_ST0 >> 0x40)));
  return in_EAX;
}



/* 0041d8ab FUN_0041d8ab undefined __cdecl FUN_0041d8ab(uint param_1, int * param_2, ushort * param_3) */

void __cdecl FUN_0041d8ab(uint param_1,int *param_2,ushort *param_3)

{
  bool bVar1;
  undefined3 extraout_var;
  int iVar2;
  uint uVar3;
  uint local_5c [10];
  undefined8 local_34;
  uint local_24;
  
  param_3 = (ushort *)(uint)*param_3;
  iVar2 = *param_2;
  if (iVar2 == 1) {
LAB_0041d8f0:
    uVar3 = 8;
  }
  else if (iVar2 == 2) {
    uVar3 = 4;
  }
  else if (iVar2 == 3) {
    uVar3 = 0x11;
  }
  else if (iVar2 == 4) {
    uVar3 = 0x12;
  }
  else {
    if (iVar2 == 5) goto LAB_0041d8f0;
    if (iVar2 == 7) {
      *param_2 = 1;
      goto LAB_0041d946;
    }
    if (iVar2 != 8) goto LAB_0041d946;
    uVar3 = 0x10;
  }
  bVar1 = FUN_00419faf(uVar3,(double *)(param_2 + 6),(uint)param_3);
  if (CONCAT31(extraout_var,bVar1) == 0) {
    if (((param_1 == 0x10) || (param_1 == 0x16)) || (param_1 == 0x1d)) {
      local_34 = *(undefined8 *)(param_2 + 4);
      local_24 = local_24 & 0xffffffe3 | 3;
    }
    else {
      local_24 = local_24 & 0xfffffffe;
    }
    FUN_00419cfc(local_5c,(uint *)&param_3,uVar3,param_1,(undefined8 *)(param_2 + 2),
                 (undefined8 *)(param_2 + 6));
  }
LAB_0041d946:
  FUN_0041a439();
  if (((*param_2 != 8) && (DAT_00429540 == 0)) && (iVar2 = FUN_0041d97b(), iVar2 != 0)) {
    return;
  }
  FUN_0041a24e(*param_2);
  return;
}



/* 0041d97b FUN_0041d97b undefined4 __stdcall FUN_0041d97b(void) */

undefined4 FUN_0041d97b(void)

{
  return 0;
}



/* 0041d9b4 __mbsnbicoll int __cdecl __mbsnbicoll(uchar * _Str1, uchar * _Str2, size_t _MaxCount) */

/* Library Function - Single Match
    __mbsnbicoll
   
   Library: Visual Studio 2003 Release */

int __cdecl __mbsnbicoll(uchar *_Str1,uchar *_Str2,size_t _MaxCount)

{
  int iVar1;
  
  if (_MaxCount == 0) {
    return 0;
  }
  iVar1 = FUN_0041eceb(DAT_00468e04,1,_Str1,_MaxCount,_Str2,_MaxCount,DAT_00468bd4);
  if (iVar1 == 0) {
    return 0x7fffffff;
  }
  return iVar1 + -2;
}



/* 0041d9f3 FUN_0041d9f3 undefined4 __stdcall FUN_0041d9f3(void) */

undefined4 FUN_0041d9f3(void)

{
  LPCWSTR lpWideCharStr;
  size_t _Size;
  uint *lpMultiByteStr;
  int iVar1;
  undefined4 *puVar2;
  
  lpWideCharStr = (LPCWSTR)*DAT_00468a54;
  puVar2 = DAT_00468a54;
  while( true ) {
    if (lpWideCharStr == (LPCWSTR)0x0) {
      return 0;
    }
    _Size = WideCharToMultiByte(1,0,lpWideCharStr,-1,(LPSTR)0x0,0,(LPCSTR)0x0,(LPBOOL)0x0);
    if (((_Size == 0) || (lpMultiByteStr = _malloc(_Size), lpMultiByteStr == (uint *)0x0)) ||
       (iVar1 = WideCharToMultiByte(1,0,(LPCWSTR)*puVar2,-1,(LPSTR)lpMultiByteStr,_Size,(LPCSTR)0x0,
                                    (LPBOOL)0x0), iVar1 == 0)) break;
    FUN_0041ef68(lpMultiByteStr,0);
    lpWideCharStr = (LPCWSTR)puVar2[1];
    puVar2 = puVar2 + 1;
  }
  return 0xffffffff;
}



/* 0041da61 FUN_0041da61 int __cdecl FUN_0041da61(uint param_1, int param_2) */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int __cdecl FUN_0041da61(uint param_1,int param_2)

{
  byte bVar1;
  byte bVar2;
  
  if (param_1 < DAT_00468f20) {
    bVar1 = *(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8);
    if ((bVar1 & 1) != 0) {
      if (param_2 == 0x8000) {
        bVar2 = bVar1 & 0x7f;
      }
      else {
        if (param_2 != 0x4000) {
          _DAT_00468a24 = 0x16;
          return -1;
        }
        bVar2 = bVar1 | 0x80;
      }
      *(byte *)((&DAT_00468e20)[(int)param_1 >> 5] + 4 + (param_1 & 0x1f) * 8) = bVar2;
      return (-(uint)((bVar1 & 0x80) != 0) & 0xffffc000) + 0x8000;
    }
  }
  _DAT_00468a24 = 9;
  return -1;
}



/* 0041dad7 FUN_0041dad7 undefined __cdecl FUN_0041dad7(byte param_1) */

void __cdecl FUN_0041dad7(byte param_1)

{
  FUN_0041dae8(param_1,0,4);
  return;
}



/* 0041dae8 FUN_0041dae8 undefined4 __cdecl FUN_0041dae8(byte param_1, uint param_2, byte param_3) */

undefined4 __cdecl FUN_0041dae8(byte param_1,uint param_2,byte param_3)

{
  uint uVar1;
  
  if ((*(byte *)((int)&DAT_00468d00 + param_1 + 1) & param_3) == 0) {
    if (param_2 == 0) {
      uVar1 = 0;
    }
    else {
      uVar1 = *(ushort *)(&DAT_00428e0a + (uint)param_1 * 2) & param_2;
    }
    if (uVar1 == 0) {
      return 0;
    }
  }
  return 1;
}



/* 0041db19 FUN_0041db19 undefined4 __cdecl FUN_0041db19(int param_1) */

undefined4 __cdecl FUN_0041db19(int param_1)

{
  BYTE *pBVar1;
  byte *pbVar2;
  byte bVar3;
  byte bVar4;
  UINT CodePage;
  UINT *pUVar5;
  BOOL BVar6;
  uint uVar7;
  BYTE *pBVar8;
  int iVar9;
  byte *pbVar10;
  int iVar11;
  byte *pbVar12;
  undefined4 *puVar13;
  _cpinfo local_1c;
  uint local_8;
  
  CodePage = FUN_0041dcb2(param_1);
  if (CodePage == DAT_00468bd4) {
    return 0;
  }
  if (CodePage != 0) {
    iVar11 = 0;
    pUVar5 = &DAT_00429558;
    do {
      if (*pUVar5 == CodePage) {
        puVar13 = &DAT_00468d00;
        for (iVar9 = 0x40; iVar9 != 0; iVar9 = iVar9 + -1) {
          *puVar13 = 0;
          puVar13 = puVar13 + 1;
        }
        local_8 = 0;
        iVar11 = iVar11 * 0x30;
        *(undefined1 *)puVar13 = 0;
        pbVar12 = (byte *)(iVar11 + 0x429568);
        do {
          bVar3 = *pbVar12;
          pbVar10 = pbVar12;
          while ((bVar3 != 0 && (bVar3 = pbVar10[1], bVar3 != 0))) {
            uVar7 = (uint)*pbVar10;
            if (uVar7 <= bVar3) {
              bVar4 = (&DAT_00429550)[local_8];
              do {
                pbVar2 = (byte *)((int)&DAT_00468d00 + uVar7 + 1);
                *pbVar2 = *pbVar2 | bVar4;
                uVar7 = uVar7 + 1;
              } while (uVar7 <= bVar3);
            }
            pbVar10 = pbVar10 + 2;
            bVar3 = *pbVar10;
          }
          local_8 = local_8 + 1;
          pbVar12 = pbVar12 + 8;
        } while (local_8 < 4);
        DAT_00468bec = 1;
        DAT_00468bd4 = CodePage;
        DAT_00468e04 = FUN_0041dcfc(CodePage);
        DAT_00468be0 = *(undefined4 *)(iVar11 + 0x42955c);
        DAT_00468be4 = *(undefined4 *)(iVar11 + 0x429560);
        DAT_00468be8 = *(undefined4 *)(iVar11 + 0x429564);
        goto LAB_0041dca1;
      }
      pUVar5 = pUVar5 + 0xc;
      iVar11 = iVar11 + 1;
    } while (pUVar5 < (UINT *)0x429648);
    BVar6 = GetCPInfo(CodePage,&local_1c);
    if (BVar6 == 1) {
      puVar13 = &DAT_00468d00;
      DAT_00468bd4 = CodePage;
      for (iVar11 = 0x40; iVar11 != 0; iVar11 = iVar11 + -1) {
        *puVar13 = 0;
        puVar13 = puVar13 + 1;
      }
      *(undefined1 *)puVar13 = 0;
      DAT_00468e04 = 0;
      if (local_1c.MaxCharSize < 2) {
        DAT_00468bec = 0;
      }
      else {
        if (local_1c.LeadByte[0] != '\0') {
          pBVar8 = local_1c.LeadByte + 1;
          do {
            bVar3 = *pBVar8;
            if (bVar3 == 0) break;
            for (uVar7 = (uint)pBVar8[-1]; uVar7 <= bVar3; uVar7 = uVar7 + 1) {
              pbVar12 = (byte *)((int)&DAT_00468d00 + uVar7 + 1);
              *pbVar12 = *pbVar12 | 4;
            }
            pBVar1 = pBVar8 + 1;
            pBVar8 = pBVar8 + 2;
          } while (*pBVar1 != 0);
        }
        uVar7 = 1;
        do {
          pbVar12 = (byte *)((int)&DAT_00468d00 + uVar7 + 1);
          *pbVar12 = *pbVar12 | 8;
          uVar7 = uVar7 + 1;
        } while (uVar7 < 0xff);
        DAT_00468e04 = FUN_0041dcfc(CodePage);
        DAT_00468bec = 1;
      }
      DAT_00468be0 = 0;
      DAT_00468be4 = 0;
      DAT_00468be8 = 0;
      goto LAB_0041dca1;
    }
    if (DAT_00468bb8 == 0) {
      return 0xffffffff;
    }
  }
  FUN_0041dd2f();
LAB_0041dca1:
  FUN_0041dd58();
  return 0;
}



/* 0041dcb2 FUN_0041dcb2 int __cdecl FUN_0041dcb2(int param_1) */

int __cdecl FUN_0041dcb2(int param_1)

{
  int iVar1;
  bool bVar2;
  
  if (param_1 == -2) {
    DAT_00468bb8 = 1;
                    /* WARNING: Could not recover jumptable at 0x0041dccc. Too many branches */
                    /* WARNING: Treating indirect jump as call */
    iVar1 = GetOEMCP();
    return iVar1;
  }
  if (param_1 == -3) {
    DAT_00468bb8 = 1;
                    /* WARNING: Could not recover jumptable at 0x0041dce1. Too many branches */
                    /* WARNING: Treating indirect jump as call */
    iVar1 = GetACP();
    return iVar1;
  }
  bVar2 = param_1 == -4;
  if (bVar2) {
    param_1 = DAT_00468a1c;
  }
  DAT_00468bb8 = (uint)bVar2;
  return param_1;
}



/* 0041dcfc FUN_0041dcfc undefined4 __cdecl FUN_0041dcfc(int param_1) */

undefined4 __cdecl FUN_0041dcfc(int param_1)

{
  if (param_1 == 0x3a4) {
    return 0x411;
  }
  if (param_1 == 0x3a8) {
    return 0x804;
  }
  if (param_1 == 0x3b5) {
    return 0x412;
  }
  if (param_1 != 0x3b6) {
    return 0;
  }
  return 0x404;
}



/* 0041dd2f FUN_0041dd2f undefined __stdcall FUN_0041dd2f(void) */

void FUN_0041dd2f(void)

{
  int iVar1;
  undefined4 *puVar2;
  
  puVar2 = &DAT_00468d00;
  for (iVar1 = 0x40; iVar1 != 0; iVar1 = iVar1 + -1) {
    *puVar2 = 0;
    puVar2 = puVar2 + 1;
  }
  *(undefined1 *)puVar2 = 0;
  DAT_00468bd4 = 0;
  DAT_00468bec = 0;
  DAT_00468e04 = 0;
  DAT_00468be0 = 0;
  DAT_00468be4 = 0;
  DAT_00468be8 = 0;
  return;
}



/* 0041dd58 FUN_0041dd58 undefined __stdcall FUN_0041dd58(void) */

void FUN_0041dd58(void)

{
  byte *pbVar1;
  BOOL BVar2;
  uint uVar3;
  char cVar4;
  uint uVar5;
  uint uVar6;
  ushort *puVar7;
  undefined1 uVar8;
  BYTE *pBVar9;
  CHAR *pCVar10;
  WORD local_518 [256];
  WCHAR local_318 [128];
  WCHAR local_218 [128];
  CHAR local_118 [256];
  _cpinfo local_18;
  
  BVar2 = GetCPInfo(DAT_00468bd4,&local_18);
  if (BVar2 == 1) {
    uVar3 = 0;
    do {
      local_118[uVar3] = (CHAR)uVar3;
      uVar3 = uVar3 + 1;
    } while (uVar3 < 0x100);
    local_118[0] = ' ';
    if (local_18.LeadByte[0] != 0) {
      pBVar9 = local_18.LeadByte + 1;
      do {
        uVar3 = (uint)local_18.LeadByte[0];
        if (uVar3 <= *pBVar9) {
          uVar5 = (*pBVar9 - uVar3) + 1;
          uVar6 = uVar5 >> 2;
          pCVar10 = local_118 + uVar3;
          while (uVar6 != 0) {
            uVar6 = uVar6 - 1;
            builtin_memcpy(pCVar10,"    ",4);
            pCVar10 = pCVar10 + 4;
          }
          for (uVar5 = uVar5 & 3; uVar5 != 0; uVar5 = uVar5 - 1) {
            *pCVar10 = ' ';
            pCVar10 = pCVar10 + 1;
          }
        }
        local_18.LeadByte[0] = pBVar9[1];
        pBVar9 = pBVar9 + 2;
      } while (local_18.LeadByte[0] != 0);
    }
    FUN_0041df82(1,local_118,0x100,local_518,DAT_00468bd4,DAT_00468e04,0);
    FUN_0041e0cb(DAT_00468e04,0x100,local_118,0x100,local_218,0x100,DAT_00468bd4,0);
    FUN_0041e0cb(DAT_00468e04,0x200,local_118,0x100,local_318,0x100,DAT_00468bd4,0);
    uVar3 = 0;
    puVar7 = local_518;
    do {
      if ((*puVar7 & 1) == 0) {
        if ((*puVar7 & 2) != 0) {
          pbVar1 = (byte *)((int)&DAT_00468d00 + uVar3 + 1);
          *pbVar1 = *pbVar1 | 0x20;
          uVar8 = *(undefined1 *)((int)local_318 + uVar3);
          goto LAB_0041de64;
        }
        (&DAT_00468c00)[uVar3] = 0;
      }
      else {
        pbVar1 = (byte *)((int)&DAT_00468d00 + uVar3 + 1);
        *pbVar1 = *pbVar1 | 0x10;
        uVar8 = *(undefined1 *)((int)local_218 + uVar3);
LAB_0041de64:
        (&DAT_00468c00)[uVar3] = uVar8;
      }
      uVar3 = uVar3 + 1;
      puVar7 = puVar7 + 1;
    } while (uVar3 < 0x100);
  }
  else {
    uVar3 = 0;
    do {
      if ((uVar3 < 0x41) || (0x5a < uVar3)) {
        if ((0x60 < uVar3) && (uVar3 < 0x7b)) {
          pbVar1 = (byte *)((int)&DAT_00468d00 + uVar3 + 1);
          *pbVar1 = *pbVar1 | 0x20;
          cVar4 = (char)uVar3 + -0x20;
          goto LAB_0041deae;
        }
        (&DAT_00468c00)[uVar3] = 0;
      }
      else {
        pbVar1 = (byte *)((int)&DAT_00468d00 + uVar3 + 1);
        *pbVar1 = *pbVar1 | 0x10;
        cVar4 = (char)uVar3 + ' ';
LAB_0041deae:
        (&DAT_00468c00)[uVar3] = cVar4;
      }
      uVar3 = uVar3 + 1;
    } while (uVar3 < 0x100);
  }
  return;
}



/* 0041dedd FUN_0041dedd undefined __stdcall FUN_0041dedd(void) */

void FUN_0041dedd(void)

{
  if (DAT_00468e0c == 0) {
    FUN_0041db19(-3);
    DAT_00468e0c = 1;
  }
  return;
}



/* 0041def9 FUN_0041def9 int __cdecl FUN_0041def9(undefined4 param_1, undefined4 param_2, undefined4 param_3) */

int __cdecl FUN_0041def9(undefined4 param_1,undefined4 param_2,undefined4 param_3)

{
  HMODULE hModule;
  int iVar1;
  
  iVar1 = 0;
  if (DAT_00468bbc == (FARPROC)0x0) {
    hModule = LoadLibraryA("user32.dll");
    if (hModule != (HMODULE)0x0) {
      DAT_00468bbc = GetProcAddress(hModule,"MessageBoxA");
      if (DAT_00468bbc != (FARPROC)0x0) {
        DAT_00468bc0 = GetProcAddress(hModule,"GetActiveWindow");
        DAT_00468bc4 = GetProcAddress(hModule,"GetLastActivePopup");
        goto LAB_0041df48;
      }
    }
    iVar1 = 0;
  }
  else {
LAB_0041df48:
    if (DAT_00468bc0 != (FARPROC)0x0) {
      iVar1 = (*DAT_00468bc0)();
      if ((iVar1 != 0) && (DAT_00468bc4 != (FARPROC)0x0)) {
        iVar1 = (*DAT_00468bc4)(iVar1);
      }
    }
    iVar1 = (*DAT_00468bbc)(iVar1,param_1,param_2,param_3);
  }
  return iVar1;
}



/* 0041df82 FUN_0041df82 BOOL __cdecl FUN_0041df82(DWORD param_1, LPCSTR param_2, int param_3, LPWORD param_4, UINT param_5, LCID param_6, int param_7) */

BOOL __cdecl
FUN_0041df82(DWORD param_1,LPCSTR param_2,int param_3,LPWORD param_4,UINT param_5,LCID param_6,
            int param_7)

{
  undefined1 *puVar1;
  BOOL BVar2;
  int iVar3;
  WORD local_20 [2];
  undefined1 *local_1c;
  void *local_14;
  undefined1 *puStack_10;
  undefined *puStack_c;
  undefined4 local_8;
  
  local_8 = 0xffffffff;
  puStack_c = &DAT_00420ff8;
  puStack_10 = &LAB_0041b694;
  local_14 = ExceptionList;
  local_1c = &stack0xffffffc8;
  iVar3 = DAT_00468bc8;
  ExceptionList = &local_14;
  puVar1 = &stack0xffffffc8;
  if (DAT_00468bc8 == 0) {
    ExceptionList = &local_14;
    BVar2 = GetStringTypeW(1,L"",1,local_20);
    iVar3 = 1;
    puVar1 = local_1c;
    if (BVar2 == 0) {
      BVar2 = GetStringTypeA(0,1,"",1,local_20);
      if (BVar2 == 0) {
        ExceptionList = local_14;
        return 0;
      }
      iVar3 = 2;
      puVar1 = local_1c;
    }
  }
  local_1c = puVar1;
  DAT_00468bc8 = iVar3;
  if (DAT_00468bc8 != 2) {
    if (DAT_00468bc8 == 1) {
      if (param_5 == 0) {
        param_5 = DAT_00468a1c;
      }
      iVar3 = MultiByteToWideChar(param_5,(-(uint)(param_7 != 0) & 8) + 1,param_2,param_3,
                                  (LPWSTR)0x0,0);
      if (iVar3 != 0) {
        local_8 = 0;
        FUN_00415f90();
        local_1c = &stack0xffffffc8;
        _memset(&stack0xffffffc8,0,iVar3 * 2);
        local_8 = 0xffffffff;
        if ((&stack0x00000000 != (undefined1 *)0x38) &&
           (iVar3 = MultiByteToWideChar(param_5,1,param_2,param_3,(LPWSTR)&stack0xffffffc8,iVar3),
           iVar3 != 0)) {
          BVar2 = GetStringTypeW(param_1,(LPCWSTR)&stack0xffffffc8,iVar3,param_4);
          ExceptionList = local_14;
          return BVar2;
        }
      }
    }
    ExceptionList = local_14;
    return 0;
  }
  if (param_6 == 0) {
    param_6 = DAT_00468a0c;
  }
  BVar2 = GetStringTypeA(param_6,param_1,param_2,param_3,param_4);
  ExceptionList = local_14;
  return BVar2;
}



/* 0041e0cb FUN_0041e0cb int __cdecl FUN_0041e0cb(LCID param_1, uint param_2, char * param_3, int param_4, LPWSTR param_5, int param_6, UINT param_7, int param_8) */

int __cdecl
FUN_0041e0cb(LCID param_1,uint param_2,char *param_3,int param_4,LPWSTR param_5,int param_6,
            UINT param_7,int param_8)

{
  int iVar1;
  int iVar2;
  void *local_14;
  undefined1 *puStack_10;
  undefined *puStack_c;
  undefined4 local_8;
  
  local_8 = 0xffffffff;
  puStack_c = &DAT_00421008;
  puStack_10 = &LAB_0041b694;
  local_14 = ExceptionList;
  ExceptionList = &local_14;
  if (DAT_00468bcc == 0) {
    ExceptionList = &local_14;
    iVar1 = LCMapStringW(0,0x100,L"",1,(LPWSTR)0x0,0);
    if (iVar1 == 0) {
      iVar1 = LCMapStringA(0,0x100,"",1,(LPSTR)0x0,0);
      if (iVar1 == 0) {
        ExceptionList = local_14;
        return 0;
      }
      DAT_00468bcc = 2;
    }
    else {
      DAT_00468bcc = 1;
    }
  }
  if (0 < param_4) {
    param_4 = FUN_0041e2ef(param_3,param_4);
  }
  if (DAT_00468bcc == 2) {
    iVar1 = LCMapStringA(param_1,param_2,param_3,param_4,(LPSTR)param_5,param_6);
    ExceptionList = local_14;
    return iVar1;
  }
  if (DAT_00468bcc == 1) {
    if (param_7 == 0) {
      param_7 = DAT_00468a1c;
    }
    iVar1 = MultiByteToWideChar(param_7,(-(uint)(param_8 != 0) & 8) + 1,param_3,param_4,(LPWSTR)0x0,
                                0);
    if (iVar1 != 0) {
      local_8 = 0;
      FUN_00415f90();
      local_8 = 0xffffffff;
      if ((&stack0x00000000 != (undefined1 *)0x3c) &&
         (iVar2 = MultiByteToWideChar(param_7,1,param_3,param_4,(LPWSTR)&stack0xffffffc4,iVar1),
         iVar2 != 0)) {
        iVar2 = LCMapStringW(param_1,param_2,(LPCWSTR)&stack0xffffffc4,iVar1,(LPWSTR)0x0,0);
        if (iVar2 != 0) {
          if ((param_2 & 0x400) == 0) {
            local_8 = 1;
            FUN_00415f90();
            local_8 = 0xffffffff;
            if (&stack0x00000000 == (undefined1 *)0x3c) {
              ExceptionList = local_14;
              return 0;
            }
            iVar1 = LCMapStringW(param_1,param_2,(LPCWSTR)&stack0xffffffc4,iVar1,
                                 (LPWSTR)&stack0xffffffc4,iVar2);
            if (iVar1 == 0) {
              ExceptionList = local_14;
              return 0;
            }
            if (param_6 == 0) {
              param_6 = 0;
              param_5 = (LPWSTR)0x0;
            }
            iVar2 = WideCharToMultiByte(param_7,0x220,(LPCWSTR)&stack0xffffffc4,iVar2,(LPSTR)param_5
                                        ,param_6,(LPCSTR)0x0,(LPBOOL)0x0);
            iVar1 = iVar2;
          }
          else {
            if (param_6 == 0) {
              ExceptionList = local_14;
              return iVar2;
            }
            if (param_6 < iVar2) {
              ExceptionList = local_14;
              return 0;
            }
            iVar1 = LCMapStringW(param_1,param_2,(LPCWSTR)&stack0xffffffc4,iVar1,param_5,param_6);
          }
          if (iVar1 != 0) {
            ExceptionList = local_14;
            return iVar2;
          }
        }
      }
    }
  }
  ExceptionList = local_14;
  return 0;
}



/* 0041e2ef FUN_0041e2ef int __cdecl FUN_0041e2ef(char * param_1, int param_2) */

int __cdecl FUN_0041e2ef(char *param_1,int param_2)

{
  char *pcVar1;
  int iVar2;
  
  iVar2 = param_2;
  for (pcVar1 = param_1; (iVar2 != 0 && (iVar2 = iVar2 + -1, *pcVar1 != '\0')); pcVar1 = pcVar1 + 1)
  {
  }
  if (*pcVar1 != '\0') {
    return param_2;
  }
  return (int)pcVar1 - (int)param_1;
}



/* 0041e31a FUN_0041e31a undefined4 __cdecl FUN_0041e31a(uint param_1, uint param_2, uint * param_3) */

undefined4 __cdecl FUN_0041e31a(uint param_1,uint param_2,uint *param_3)

{
  uint uVar1;
  undefined4 uVar2;
  
  uVar2 = 0;
  uVar1 = param_1 + param_2;
  if ((uVar1 < param_1) || (uVar1 < param_2)) {
    uVar2 = 1;
  }
  *param_3 = uVar1;
  return uVar2;
}



/* 0041e33b ___add_12 undefined __cdecl ___add_12(uint * param_1, uint * param_2) */

/* Library Function - Single Match
    ___add_12
   
   Library: Visual Studio 2003 Release */

void __cdecl ___add_12(uint *param_1,uint *param_2)

{
  int iVar1;
  
  iVar1 = FUN_0041e31a(*param_1,*param_2,param_1);
  if (iVar1 != 0) {
    iVar1 = FUN_0041e31a(param_1[1],1,param_1 + 1);
    if (iVar1 != 0) {
      param_1[2] = param_1[2] + 1;
    }
  }
  iVar1 = FUN_0041e31a(param_1[1],param_2[1],param_1 + 1);
  if (iVar1 != 0) {
    param_1[2] = param_1[2] + 1;
  }
  FUN_0041e31a(param_1[2],param_2[2],param_1 + 2);
  return;
}



/* 0041e399 FUN_0041e399 undefined __cdecl FUN_0041e399(uint * param_1) */

void __cdecl FUN_0041e399(uint *param_1)

{
  uint uVar1;
  uint uVar2;
  
  uVar1 = *param_1;
  uVar2 = param_1[1];
  *param_1 = uVar1 * 2;
  param_1[1] = uVar2 * 2 | uVar1 >> 0x1f;
  param_1[2] = param_1[2] << 1 | uVar2 >> 0x1f;
  return;
}



/* 0041e3c7 FUN_0041e3c7 undefined __cdecl FUN_0041e3c7(uint * param_1) */

void __cdecl FUN_0041e3c7(uint *param_1)

{
  uint uVar1;
  
  uVar1 = param_1[1];
  param_1[1] = uVar1 >> 1 | param_1[2] << 0x1f;
  param_1[2] = param_1[2] >> 1;
  *param_1 = *param_1 >> 1 | uVar1 << 0x1f;
  return;
}



/* 0041e3f4 FUN_0041e3f4 undefined __cdecl FUN_0041e3f4(char * param_1, int param_2, uint * param_3) */

void __cdecl FUN_0041e3f4(char *param_1,int param_2,uint *param_3)

{
  uint *puVar1;
  uint local_14;
  uint local_10;
  uint local_c;
  int local_8;
  
  puVar1 = param_3;
  local_8 = 0x404e;
  *param_3 = 0;
  param_3[1] = 0;
  param_3[2] = 0;
  if (param_2 != 0) {
    param_3 = (uint *)param_2;
    do {
      local_14 = *puVar1;
      local_10 = puVar1[1];
      local_c = puVar1[2];
      FUN_0041e399(puVar1);
      FUN_0041e399(puVar1);
      ___add_12(puVar1,&local_14);
      FUN_0041e399(puVar1);
      local_10 = 0;
      local_c = 0;
      local_14 = (uint)*param_1;
      ___add_12(puVar1,&local_14);
      param_1 = param_1 + 1;
      param_3 = (uint *)((int)param_3 + -1);
    } while (param_3 != (uint *)0x0);
  }
  while (puVar1[2] == 0) {
    puVar1[2] = puVar1[1] >> 0x10;
    local_8 = local_8 + 0xfff0;
    puVar1[1] = *puVar1 >> 0x10 | puVar1[1] << 0x10;
    *puVar1 = *puVar1 << 0x10;
  }
  while ((puVar1[2] & 0x8000) == 0) {
    FUN_0041e399(puVar1);
    local_8 = local_8 + 0xffff;
  }
  *(undefined2 *)((int)puVar1 + 10) = (undefined2)local_8;
  return;
}



/* 0041e4bb FUN_0041e4bb undefined4 __thiscall FUN_0041e4bb(void * this, ushort * param_1, int * param_2, byte * param_3, int param_4, int param_5, int param_6, int param_7) */

undefined4 __thiscall
FUN_0041e4bb(void *this,ushort *param_1,int *param_2,byte *param_3,int param_4,int param_5,
            int param_6,int param_7)

{
  int iVar1;
  int iVar2;
  uint uVar3;
  char *pcVar4;
  int iVar5;
  byte bVar6;
  byte *pbVar7;
  byte *pbVar8;
  int iVar9;
  byte *pbVar10;
  char local_60 [23];
  char local_49;
  ushort local_44;
  undefined2 uStack_42;
  undefined2 uStack_40;
  byte *local_3e;
  ushort local_3a;
  int local_34;
  int local_30;
  undefined4 local_2c;
  int local_28;
  int local_24;
  byte *local_20;
  int local_1c;
  undefined4 local_18;
  int local_14;
  char *local_10;
  int local_c;
  uint local_8;
  
  local_10 = local_60;
  local_2c = 0;
  local_1c = 1;
  local_8 = 0;
  local_14 = 0;
  local_28 = 0;
  local_24 = 0;
  local_30 = 0;
  local_34 = 0;
  local_20 = (byte *)0x0;
  local_c = 0;
  local_18 = 0;
  pbVar8 = param_3;
  while( true ) {
    bVar6 = *pbVar8;
    this = (void *)CONCAT31((int3)((uint)this >> 8),bVar6);
    if ((((bVar6 != 0x20) && (bVar6 != 9)) && (bVar6 != 10)) && (bVar6 != 0xd)) break;
    pbVar8 = pbVar8 + 1;
  }
  iVar1 = 4;
  iVar9 = 0;
  iVar5 = local_14;
LAB_0041e512:
  local_14 = iVar5;
  pbVar7 = pbVar8;
  iVar5 = 1;
  bVar6 = *pbVar7;
  pbVar8 = pbVar7 + 1;
  iVar2 = local_14;
  switch(iVar9) {
  case 0:
    if (('0' < (char)bVar6) && ((char)bVar6 < ':')) {
LAB_0041e52f:
      local_14 = iVar2;
      iVar9 = 3;
      goto LAB_0041e754;
    }
    if (bVar6 == DAT_004293a4) goto LAB_0041e53e;
    if (bVar6 == 0x2b) {
      local_2c = 0;
      iVar9 = 2;
      iVar5 = local_14;
    }
    else if (bVar6 == 0x2d) {
      local_2c = 0x8000;
      iVar9 = 2;
      iVar5 = local_14;
    }
    else {
      iVar9 = iVar5;
      iVar5 = local_14;
      if (bVar6 != 0x30) goto LAB_0041e82e;
    }
    goto LAB_0041e512;
  case 1:
    local_14 = 1;
    if (('0' < (char)bVar6) && (iVar2 = iVar5, (char)bVar6 < ':')) goto LAB_0041e52f;
    iVar9 = iVar1;
    if (bVar6 != DAT_004293a4) {
      iVar9 = iVar5;
      if ((bVar6 == 0x2b) || (iVar9 = local_14, bVar6 == 0x2d)) goto LAB_0041e5c3;
      iVar9 = iVar5;
      local_14 = iVar5;
      if (bVar6 != 0x30) goto LAB_0041e59c;
    }
    goto LAB_0041e512;
  case 2:
    if (('0' < (char)bVar6) && ((char)bVar6 < ':')) goto LAB_0041e52f;
    if (bVar6 == DAT_004293a4) {
LAB_0041e53e:
      iVar9 = 5;
      iVar5 = local_14;
    }
    else {
      iVar9 = iVar5;
      pbVar7 = param_3;
      iVar5 = local_14;
      if (bVar6 != 0x30) goto LAB_0041e833;
    }
    goto LAB_0041e512;
  case 3:
    local_14 = iVar5;
    while( true ) {
      if (DAT_004293a0 < 2) {
        uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 4;
        this = PTR_DAT_00428e00;
      }
      else {
        pbVar7 = (byte *)0x4;
        uVar3 = FUN_0041bd0b(this,(uint)bVar6,4);
        this = pbVar7;
      }
      if (uVar3 == 0) break;
      if (local_8 < 0x19) {
        local_8 = local_8 + 1;
        pcVar4 = local_10 + 1;
        *local_10 = bVar6 - 0x30;
        local_10 = pcVar4;
      }
      else {
        local_c = local_c + 1;
      }
      bVar6 = *pbVar8;
      pbVar8 = pbVar8 + 1;
    }
    iVar9 = iVar1;
    iVar5 = local_14;
    if (bVar6 != DAT_004293a4) goto LAB_0041e6b0;
    goto LAB_0041e512;
  case 4:
    local_14 = 1;
    local_28 = 1;
    iVar9 = iVar5;
    if (local_8 == 0) {
      while (iVar5 = local_28, iVar9 = local_14, bVar6 == 0x30) {
        local_c = local_c + -1;
        bVar6 = *pbVar8;
        pbVar8 = pbVar8 + 1;
      }
    }
    while( true ) {
      local_14 = iVar9;
      local_28 = iVar5;
      if (DAT_004293a0 < 2) {
        uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 4;
        this = PTR_DAT_00428e00;
      }
      else {
        pbVar7 = (byte *)0x4;
        uVar3 = FUN_0041bd0b(this,(uint)bVar6,4);
        this = pbVar7;
      }
      if (uVar3 == 0) break;
      if (local_8 < 0x19) {
        local_8 = local_8 + 1;
        local_c = local_c + -1;
        pcVar4 = local_10 + 1;
        *local_10 = bVar6 - 0x30;
        local_10 = pcVar4;
      }
      bVar6 = *pbVar8;
      pbVar8 = pbVar8 + 1;
      iVar5 = local_28;
      iVar9 = local_14;
    }
LAB_0041e6b0:
    iVar9 = local_14;
    if ((bVar6 == 0x2b) || (bVar6 == 0x2d)) {
LAB_0041e5c3:
      local_14 = iVar9;
      iVar9 = 0xb;
      pbVar8 = pbVar8 + -1;
      iVar5 = local_14;
    }
    else {
LAB_0041e59c:
      if (((char)bVar6 < 'D') ||
         (('E' < (char)bVar6 && (((char)bVar6 < 'd' || ('e' < (char)bVar6)))))) goto LAB_0041e82e;
      iVar9 = 6;
      iVar5 = local_14;
    }
    goto LAB_0041e512;
  case 5:
    local_28 = iVar5;
    if (DAT_004293a0 < 2) {
      uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 4;
      this = PTR_DAT_00428e00;
    }
    else {
      pbVar7 = (byte *)0x4;
      uVar3 = FUN_0041bd0b(this,(uint)bVar6,4);
      this = pbVar7;
    }
    iVar9 = iVar1;
    pbVar7 = param_3;
    if (uVar3 != 0) goto LAB_0041e754;
    goto LAB_0041e833;
  case 6:
    pbVar7 = pbVar7 + -1;
    this = pbVar7;
    param_3 = pbVar7;
    if (((char)bVar6 < '1') || ('9' < (char)bVar6)) {
      if (bVar6 == 0x2b) goto LAB_0041e789;
      if (bVar6 == 0x2d) goto LAB_0041e77d;
      if (bVar6 != 0x30) goto LAB_0041e833;
LAB_0041e722:
      iVar9 = 8;
      iVar5 = local_14;
      goto LAB_0041e512;
    }
    break;
  case 7:
    if (((char)bVar6 < '1') || ('9' < (char)bVar6)) {
      pbVar7 = param_3;
      if (bVar6 == 0x30) goto LAB_0041e722;
      goto LAB_0041e833;
    }
    break;
  case 8:
    local_24 = 1;
    while (bVar6 == 0x30) {
      bVar6 = *pbVar8;
      pbVar8 = pbVar8 + 1;
    }
    if (((char)bVar6 < '1') || ('9' < (char)bVar6)) goto LAB_0041e82e;
    break;
  case 9:
    local_24 = 1;
    pbVar7 = (byte *)0x0;
    goto LAB_0041e7b4;
  default:
    goto switchD_0041e51e_caseD_a;
  case 0xb:
    if (param_7 != 0) {
      if (bVar6 == 0x2b) {
LAB_0041e789:
        iVar9 = 7;
        this = pbVar7;
        param_3 = pbVar7;
        iVar5 = local_14;
      }
      else {
        param_3 = pbVar7;
        if (bVar6 != 0x2d) goto LAB_0041e833;
LAB_0041e77d:
        local_1c = -1;
        iVar9 = 7;
        this = pbVar7;
        param_3 = pbVar7;
        iVar5 = local_14;
      }
      goto LAB_0041e512;
    }
    iVar9 = 10;
    pbVar8 = pbVar7;
switchD_0041e51e_caseD_a:
    pbVar7 = pbVar8;
    iVar5 = local_14;
    if (iVar9 != 10) goto LAB_0041e512;
    goto LAB_0041e833;
  }
  iVar9 = 9;
LAB_0041e754:
  pbVar8 = pbVar8 + -1;
  iVar5 = local_14;
  goto LAB_0041e512;
LAB_0041e7b4:
  if (DAT_004293a0 < 2) {
    uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 4;
    this = PTR_DAT_00428e00;
  }
  else {
    pbVar10 = (byte *)0x4;
    uVar3 = FUN_0041bd0b(this,(uint)bVar6,4);
    this = pbVar10;
  }
  if (uVar3 == 0) goto LAB_0041e7fe;
  this = (void *)(int)(char)bVar6;
  pbVar7 = (byte *)((int)this + (int)pbVar7 * 10 + -0x30);
  if (0x1450 < (int)pbVar7) goto LAB_0041e7f6;
  bVar6 = *pbVar8;
  pbVar8 = pbVar8 + 1;
  goto LAB_0041e7b4;
LAB_0041e7f6:
  pbVar7 = (byte *)0x1451;
LAB_0041e7fe:
  while( true ) {
    local_20 = pbVar7;
    if (DAT_004293a0 < 2) {
      uVar3 = (byte)PTR_DAT_00428e00[(uint)bVar6 * 2] & 4;
      this = PTR_DAT_00428e00;
    }
    else {
      pbVar7 = (byte *)0x4;
      uVar3 = FUN_0041bd0b(this,(uint)bVar6,4);
      this = pbVar7;
    }
    if (uVar3 == 0) break;
    bVar6 = *pbVar8;
    pbVar8 = pbVar8 + 1;
    pbVar7 = local_20;
  }
LAB_0041e82e:
  pbVar7 = pbVar8 + -1;
LAB_0041e833:
  *param_2 = (int)pbVar7;
  if (local_14 == 0) {
    local_44 = 0;
    local_3a = 0;
    local_3e = (byte *)0x0;
    param_3 = (byte *)0x0;
    local_18 = 4;
    goto LAB_0041e941;
  }
  pcVar4 = local_10;
  if (0x18 < local_8) {
    if ('\x04' < local_49) {
      local_49 = local_49 + '\x01';
    }
    local_8 = 0x18;
    local_c = local_c + 1;
    pcVar4 = local_10 + -1;
  }
  if (local_8 == 0) {
    local_44 = 0;
    local_3a = 0;
    local_3e = (byte *)0x0;
    param_3 = (byte *)0x0;
  }
  else {
    while (pcVar4 = pcVar4 + -1, *pcVar4 == '\0') {
      local_8 = local_8 - 1;
      local_c = local_c + 1;
    }
    FUN_0041e3f4(local_60,local_8,(uint *)&local_44);
    pbVar8 = local_20;
    if (local_1c < 0) {
      pbVar8 = (byte *)-(int)local_20;
    }
    pbVar8 = pbVar8 + local_c;
    if (local_24 == 0) {
      pbVar8 = pbVar8 + param_5;
    }
    if (local_28 == 0) {
      pbVar8 = pbVar8 + -param_6;
    }
    if ((int)pbVar8 < 0x1451) {
      if (-0x1451 < (int)pbVar8) {
        FUN_0041f3ce((int *)&local_44,(uint)pbVar8,param_4);
        param_3 = (byte *)CONCAT22(uStack_40,uStack_42);
        goto LAB_0041e8c6;
      }
      local_34 = 1;
    }
    else {
      local_30 = 1;
    }
    local_3a = (ushort)param_3;
    local_3e = param_3;
    local_44 = local_3a;
  }
LAB_0041e8c6:
  if (local_30 == 0) {
    if (local_34 != 0) {
      local_44 = 0;
      local_3a = 0;
      local_3e = (byte *)0x0;
      param_3 = (byte *)0x0;
      local_18 = 1;
    }
  }
  else {
    param_3 = (byte *)0x0;
    local_3a = 0x7fff;
    local_3e = (byte *)0x80000000;
    local_44 = 0;
    local_18 = 2;
  }
LAB_0041e941:
  *(byte **)(param_1 + 3) = local_3e;
  *(byte **)(param_1 + 1) = param_3;
  param_1[5] = local_3a | (ushort)local_2c;
  *param_1 = local_44;
  return local_18;
}



/* 0041e98c FUN_0041e98c undefined4 __cdecl FUN_0041e98c(uint param_1, uint param_2, uint param_3, int param_4, byte param_5, short * param_6) */

undefined4 __cdecl
FUN_0041e98c(uint param_1,uint param_2,uint param_3,int param_4,byte param_5,short *param_6)

{
  short *psVar1;
  uint uVar2;
  short *psVar3;
  char cVar4;
  uint uVar5;
  short *psVar6;
  short *psVar7;
  short sVar8;
  int iVar9;
  int iVar10;
  char *pcVar11;
  undefined1 local_20;
  undefined1 local_1f;
  undefined1 local_1e;
  undefined1 local_1d;
  undefined1 local_1c;
  undefined1 local_1b;
  undefined1 local_1a;
  undefined1 local_19;
  undefined1 local_18;
  undefined1 local_17;
  undefined1 local_16;
  undefined1 local_15;
  undefined2 local_14;
  undefined4 local_12;
  undefined4 local_e;
  undefined1 local_a;
  char cStack_9;
  undefined4 local_8;
  
  psVar3 = param_6;
  uVar5 = param_3 & 0x7fff;
  local_20 = 0xcc;
  local_1f = 0xcc;
  local_1e = 0xcc;
  local_1d = 0xcc;
  local_1c = 0xcc;
  local_1b = 0xcc;
  local_1a = 0xcc;
  local_19 = 0xcc;
  local_18 = 0xcc;
  local_17 = 0xcc;
  local_16 = 0xfb;
  local_15 = 0x3f;
  local_8 = 1;
  if ((param_3 & 0x8000) == 0) {
    *(undefined1 *)(param_6 + 1) = 0x20;
  }
  else {
    *(undefined1 *)(param_6 + 1) = 0x2d;
  }
  if ((((short)uVar5 != 0) || (param_2 != 0)) || (param_1 != 0)) {
    if ((short)uVar5 == 0x7fff) {
      *param_6 = 1;
      if (((param_2 == 0x80000000) && (param_1 == 0)) || ((param_2 & 0x40000000) != 0)) {
        if (((param_3 & 0x8000) == 0) || (param_2 != 0xc0000000)) {
          if ((param_2 != 0x80000000) || (param_1 != 0)) goto LAB_0041ea81;
          pcVar11 = "1#INF";
        }
        else {
          if (param_1 != 0) {
LAB_0041ea81:
            pcVar11 = "1#QNAN";
            goto LAB_0041ea86;
          }
          pcVar11 = "1#IND";
        }
        FUN_0041a4d0((uint *)(param_6 + 2),(uint *)pcVar11);
        *(undefined1 *)((int)psVar3 + 3) = 5;
      }
      else {
        pcVar11 = "1#SNAN";
LAB_0041ea86:
        FUN_0041a4d0((uint *)(param_6 + 2),(uint *)pcVar11);
        *(undefined1 *)((int)psVar3 + 3) = 6;
      }
      return 0;
    }
    local_14 = 0;
    local_a = (undefined1)uVar5;
    cStack_9 = (char)(uVar5 >> 8);
    sVar8 = (short)(((uVar5 >> 8) + (param_2 >> 0x18) * 2) * 0x4d + -0x134312f4 + uVar5 * 0x4d10 >>
                   0x10);
    local_e = param_2;
    local_12 = param_1;
    FUN_0041f3ce((int *)&local_14,-(int)sVar8,1);
    if (0x3ffe < CONCAT11(cStack_9,local_a)) {
      sVar8 = sVar8 + 1;
      FUN_0041f1ae((int *)&local_14,(int *)&local_20);
    }
    *psVar3 = sVar8;
    iVar10 = param_4;
    if (((param_5 & 1) == 0) || (iVar10 = param_4 + sVar8, 0 < param_4 + sVar8)) {
      if (0x15 < iVar10) {
        iVar10 = 0x15;
      }
      iVar9 = CONCAT11(cStack_9,local_a) - 0x3ffe;
      local_a = 0;
      cStack_9 = '\0';
      param_6 = (short *)0x8;
      do {
        FUN_0041e399((uint *)&local_14);
        param_6 = (short *)((int)param_6 + -1);
      } while (param_6 != (short *)0x0);
      if (iVar9 < 0) {
        param_6 = (short *)0x0;
        for (uVar5 = -iVar9 & 0xff; uVar5 != 0; uVar5 = uVar5 - 1) {
          FUN_0041e3c7((uint *)&local_14);
        }
      }
      param_4 = iVar10 + 1;
      psVar6 = psVar3 + 2;
      param_6 = psVar6;
      uVar5 = local_12;
      uVar2 = local_e;
      if (0 < param_4) {
        do {
          local_e._2_2_ = (undefined2)(uVar2 >> 0x10);
          local_e._0_2_ = (undefined2)uVar2;
          local_12._2_2_ = (undefined2)(uVar5 >> 0x10);
          local_12._0_2_ = (undefined2)uVar5;
          param_1 = CONCAT22((undefined2)local_12,local_14);
          param_2 = CONCAT22((undefined2)local_e,local_12._2_2_);
          param_3 = CONCAT13(cStack_9,CONCAT12(local_a,local_e._2_2_));
          local_12 = uVar5;
          local_e = uVar2;
          FUN_0041e399((uint *)&local_14);
          FUN_0041e399((uint *)&local_14);
          ___add_12((uint *)&local_14,&param_1);
          FUN_0041e399((uint *)&local_14);
          cVar4 = cStack_9;
          cStack_9 = '\0';
          psVar6 = (short *)((int)param_6 + 1);
          param_4 = param_4 + -1;
          *(char *)param_6 = cVar4 + '0';
          param_6 = psVar6;
          uVar5 = local_12;
          uVar2 = local_e;
        } while (param_4 != 0);
      }
      psVar7 = psVar6 + -1;
      psVar1 = psVar3 + 2;
      if ('4' < *(char *)((int)psVar6 + -1)) {
        for (; psVar1 <= psVar7; psVar7 = (short *)((int)psVar7 + -1)) {
          if ((char)*psVar7 != '9') {
            if (psVar1 <= psVar7) goto LAB_0041ebde;
            break;
          }
          *(char *)psVar7 = '0';
        }
        psVar7 = (short *)((int)psVar7 + 1);
        *psVar3 = *psVar3 + 1;
LAB_0041ebde:
        *(char *)psVar7 = (char)*psVar7 + '\x01';
LAB_0041ebe0:
        cVar4 = ((char)psVar7 - (char)psVar3) + -3;
        *(char *)((int)psVar3 + 3) = cVar4;
        *(undefined1 *)(cVar4 + 4 + (int)psVar3) = 0;
        return local_8;
      }
      for (; psVar1 <= psVar7; psVar7 = (short *)((int)psVar7 + -1)) {
        if ((char)*psVar7 != '0') {
          if (psVar1 <= psVar7) goto LAB_0041ebe0;
          break;
        }
      }
      *psVar3 = 0;
      *(undefined1 *)(psVar3 + 1) = 0x20;
      *(undefined1 *)((int)psVar3 + 3) = 1;
      *(char *)psVar1 = '0';
      goto LAB_0041ec16;
    }
  }
  *psVar3 = 0;
  *(undefined1 *)(psVar3 + 1) = 0x20;
  *(undefined1 *)((int)psVar3 + 3) = 1;
  *(undefined1 *)(psVar3 + 2) = 0x30;
LAB_0041ec16:
  *(undefined1 *)((int)psVar3 + 5) = 0;
  return 1;
}



/* 0041ec1f FUN_0041ec1f uint __thiscall FUN_0041ec1f(void * this, uint param_1) */

uint __thiscall FUN_0041ec1f(void *this,uint param_1)

{
  uint uVar1;
  uint uVar2;
  int iVar3;
  void *local_8;
  
  uVar1 = param_1;
  if (DAT_00468a0c == 0) {
    if ((0x60 < (int)param_1) && ((int)param_1 < 0x7b)) {
      uVar1 = param_1 - 0x20;
    }
  }
  else {
    local_8 = this;
    if ((int)param_1 < 0x100) {
      if (DAT_004293a0 < 2) {
        uVar2 = (byte)PTR_DAT_00428e00[param_1 * 2] & 2;
      }
      else {
        uVar2 = FUN_0041bd0b(this,param_1,2);
      }
      if (uVar2 == 0) {
        return uVar1;
      }
    }
    if ((PTR_DAT_00428e00[((int)uVar1 >> 8 & 0xffU) * 2 + 1] & 0x80) == 0) {
      param_1 = CONCAT31((int3)(param_1 >> 8),(char)uVar1) & 0xffff00ff;
      iVar3 = 1;
    }
    else {
      uVar2 = param_1 >> 0x10;
      param_1._0_2_ = CONCAT11((char)uVar1,(char)(uVar1 >> 8));
      param_1 = CONCAT22((short)uVar2,(undefined2)param_1) & 0xff00ffff;
      iVar3 = 2;
    }
    iVar3 = FUN_0041e0cb(DAT_00468a0c,0x200,(char *)&param_1,iVar3,(LPWSTR)&local_8,3,0,1);
    if (iVar3 != 0) {
      if (iVar3 == 1) {
        uVar1 = (uint)local_8 & 0xff;
      }
      else {
        uVar1 = (uint)local_8 & 0xffff;
      }
    }
  }
  return uVar1;
}



/* 0041eceb FUN_0041eceb int __cdecl FUN_0041eceb(LCID param_1, DWORD param_2, byte * param_3, int param_4, byte * param_5, int param_6, UINT param_7) */

int __cdecl
FUN_0041eceb(LCID param_1,DWORD param_2,byte *param_3,int param_4,byte *param_5,int param_6,
            UINT param_7)

{
  undefined1 *puVar1;
  int iVar2;
  BOOL BVar3;
  BYTE *pBVar4;
  int iVar5;
  _cpinfo local_40;
  undefined1 *local_2c;
  PCNZWCH local_28;
  int local_24;
  int local_20;
  undefined1 *local_1c;
  void *local_14;
  undefined1 *puStack_10;
  undefined *puStack_c;
  undefined4 local_8;
  
  local_8 = 0xffffffff;
  puStack_c = &DAT_00421040;
  puStack_10 = &LAB_0041b694;
  local_14 = ExceptionList;
  local_1c = &stack0xffffffb0;
  ExceptionList = &local_14;
  puVar1 = &stack0xffffffb0;
  if (DAT_00468bd0 == 0) {
    ExceptionList = &local_14;
    iVar2 = CompareStringW(0,0,L"",1,L"",1);
    if (iVar2 == 0) {
      iVar2 = CompareStringA(0,0,"",1,"",1);
      if (iVar2 == 0) {
        ExceptionList = local_14;
        return 0;
      }
      DAT_00468bd0 = 2;
      puVar1 = local_1c;
    }
    else {
      DAT_00468bd0 = 1;
      puVar1 = local_1c;
    }
  }
  local_1c = puVar1;
  if (0 < param_4) {
    param_4 = FUN_0041e2ef((char *)param_3,param_4);
  }
  if (0 < param_6) {
    param_6 = FUN_0041e2ef((char *)param_5,param_6);
  }
  if (DAT_00468bd0 == 2) {
    iVar2 = CompareStringA(param_1,param_2,(PCNZCH)param_3,param_4,(PCNZCH)param_5,param_6);
    ExceptionList = local_14;
    return iVar2;
  }
  if (DAT_00468bd0 == 1) {
    if (param_7 == 0) {
      param_7 = DAT_00468a1c;
    }
    if ((param_4 == 0) || (param_6 == 0)) {
      if (param_4 == param_6) {
        ExceptionList = local_14;
        return 2;
      }
      if (1 < param_6) {
        ExceptionList = local_14;
        return 1;
      }
      if (1 < param_4) {
        ExceptionList = local_14;
        return 3;
      }
      BVar3 = GetCPInfo(param_7,&local_40);
      if (BVar3 == 0) {
        ExceptionList = local_14;
        return 0;
      }
      if (0 < param_4) {
        if (local_40.MaxCharSize < 2) {
          ExceptionList = local_14;
          return 3;
        }
        pBVar4 = local_40.LeadByte;
        while( true ) {
          if (local_40.LeadByte[0] == 0) {
            ExceptionList = local_14;
            return 3;
          }
          if (pBVar4[1] == 0) break;
          if ((*pBVar4 <= *param_3) && (*param_3 <= pBVar4[1])) {
            ExceptionList = local_14;
            return 2;
          }
          pBVar4 = pBVar4 + 2;
          local_40.LeadByte[0] = *pBVar4;
        }
        ExceptionList = local_14;
        return 3;
      }
      if (0 < param_6) {
        if (local_40.MaxCharSize < 2) {
          ExceptionList = local_14;
          return 1;
        }
        pBVar4 = local_40.LeadByte;
        while( true ) {
          if (local_40.LeadByte[0] == 0) {
            ExceptionList = local_14;
            return 1;
          }
          if (pBVar4[1] == 0) break;
          if ((*pBVar4 <= *param_5) && (*param_5 <= pBVar4[1])) {
            ExceptionList = local_14;
            return 2;
          }
          pBVar4 = pBVar4 + 2;
          local_40.LeadByte[0] = *pBVar4;
        }
        ExceptionList = local_14;
        return 1;
      }
    }
    local_20 = MultiByteToWideChar(param_7,9,(LPCSTR)param_3,param_4,(LPWSTR)0x0,0);
    if (local_20 != 0) {
      local_8 = 0;
      FUN_00415f90();
      local_8 = 0xffffffff;
      if ((&stack0x00000000 != (undefined1 *)0x50) &&
         (local_28 = (PCNZWCH)&stack0xffffffb0, local_1c = &stack0xffffffb0,
         iVar2 = MultiByteToWideChar(param_7,1,(LPCSTR)param_3,param_4,(LPWSTR)&stack0xffffffb0,
                                     local_20), iVar2 != 0)) {
        iVar2 = MultiByteToWideChar(param_7,9,(LPCSTR)param_5,param_6,(LPWSTR)0x0,0);
        if (iVar2 != 0) {
          local_8 = 1;
          local_24 = iVar2;
          FUN_00415f90();
          local_8 = 0xffffffff;
          if ((&stack0x00000000 != (undefined1 *)0x50) &&
             (local_2c = &stack0xffffffb0, local_1c = &stack0xffffffb0,
             iVar5 = MultiByteToWideChar(param_7,1,(LPCSTR)param_5,param_6,(LPWSTR)&stack0xffffffb0,
                                         iVar2), iVar5 != 0)) {
            iVar2 = CompareStringW(param_1,param_2,local_28,local_20,(PCNZWCH)&stack0xffffffb0,iVar2
                                  );
            ExceptionList = local_14;
            return iVar2;
          }
        }
      }
    }
  }
  ExceptionList = local_14;
  return 0;
}



/* 0041ef68 FUN_0041ef68 undefined4 __cdecl FUN_0041ef68(uint * param_1, int param_2) */

undefined4 __cdecl FUN_0041ef68(uint *param_1,int param_2)

{
  uint *puVar1;
  int iVar2;
  int *piVar3;
  size_t sVar4;
  uint *lpName;
  byte *pbVar5;
  void *this;
  int *piVar6;
  bool bVar7;
  undefined *this_00;
  
  if (param_1 == (uint *)0x0) {
    return 0xffffffff;
  }
  puVar1 = (uint *)FUN_0041f44a((byte *)param_1,0x3d);
  if (puVar1 == (uint *)0x0) {
    return 0xffffffff;
  }
  if (param_1 == puVar1) {
    return 0xffffffff;
  }
  bVar7 = *(byte *)((int)puVar1 + 1) == 0;
  if (DAT_00468a4c == DAT_00468a50) {
    DAT_00468a4c = FUN_0041f147(DAT_00468a4c);
  }
  if (DAT_00468a4c == (int *)0x0) {
    if ((param_2 == 0) || (DAT_00468a54 == (undefined4 *)0x0)) {
      if (bVar7) {
        return 0;
      }
      DAT_00468a4c = _malloc(4);
      if (DAT_00468a4c == (int *)0x0) {
        return 0xffffffff;
      }
      *DAT_00468a4c = 0;
      if (DAT_00468a54 == (undefined4 *)0x0) {
        DAT_00468a54 = _malloc(4);
        if (DAT_00468a54 == (undefined4 *)0x0) {
          return 0xffffffff;
        }
        *DAT_00468a54 = 0;
      }
    }
    else {
      iVar2 = FUN_0041d9f3();
      if (iVar2 != 0) {
        return 0xffffffff;
      }
    }
  }
  piVar3 = DAT_00468a4c;
  this = (void *)((int)puVar1 - (int)param_1);
  iVar2 = FUN_0041f0ef((uchar *)param_1,(size_t)this);
  if ((iVar2 < 0) || (*piVar3 == 0)) {
    if (bVar7) {
      return 0;
    }
    if (iVar2 < 0) {
      iVar2 = -iVar2;
    }
    piVar3 = FUN_00415ce1(this,piVar3,(uint *)(iVar2 * 4 + 8));
    if (piVar3 == (int *)0x0) {
      return 0xffffffff;
    }
    piVar3[iVar2] = (int)param_1;
    piVar3[iVar2 + 1] = 0;
  }
  else {
    if (!bVar7) {
      piVar3[iVar2] = (int)param_1;
      goto LAB_0041f09c;
    }
    this_00 = (undefined *)piVar3[iVar2];
    piVar6 = piVar3 + iVar2;
    FUN_0041445b(this_00);
    for (; *piVar6 != 0; piVar6 = piVar6 + 1) {
      iVar2 = iVar2 + 1;
      *piVar6 = piVar6[1];
    }
    piVar3 = FUN_00415ce1(this_00,piVar3,(uint *)(iVar2 << 2));
    if (piVar3 == (int *)0x0) goto LAB_0041f09c;
  }
  DAT_00468a4c = piVar3;
LAB_0041f09c:
  if (param_2 != 0) {
    sVar4 = _strlen((char *)param_1);
    lpName = _malloc(sVar4 + 2);
    if (lpName != (uint *)0x0) {
      FUN_0041a4d0(lpName,param_1);
      pbVar5 = (byte *)(((int)lpName - (int)param_1) + (int)puVar1);
      *pbVar5 = 0;
      SetEnvironmentVariableA((LPCSTR)lpName,(LPCSTR)(~-(uint)bVar7 & (uint)(pbVar5 + 1)));
      FUN_0041445b((undefined *)lpName);
    }
  }
  return 0;
}



/* 0041f0ef FUN_0041f0ef int __cdecl FUN_0041f0ef(uchar * param_1, size_t param_2) */

int __cdecl FUN_0041f0ef(uchar *param_1,size_t param_2)

{
  uchar *_Str2;
  int iVar1;
  int *piVar2;
  
  _Str2 = (uchar *)*DAT_00468a4c;
  piVar2 = DAT_00468a4c;
  while( true ) {
    if (_Str2 == (uchar *)0x0) {
      return -((int)piVar2 - (int)DAT_00468a4c >> 2);
    }
    iVar1 = __mbsnbicoll(param_1,_Str2,param_2);
    if ((iVar1 == 0) &&
       ((*(char *)(*piVar2 + param_2) == '=' || (*(char *)(*piVar2 + param_2) == '\0')))) break;
    _Str2 = (uchar *)piVar2[1];
    piVar2 = piVar2 + 1;
  }
  return (int)piVar2 - (int)DAT_00468a4c >> 2;
}



/* 0041f147 FUN_0041f147 undefined4 * __cdecl FUN_0041f147(int * param_1) */

undefined4 * __cdecl FUN_0041f147(int *param_1)

{
  int iVar1;
  int *piVar2;
  undefined4 *puVar3;
  uint *puVar4;
  int iVar5;
  undefined4 *puVar6;
  
  iVar5 = 0;
  if (param_1 != (int *)0x0) {
    iVar1 = *param_1;
    piVar2 = param_1;
    while (iVar1 != 0) {
      piVar2 = piVar2 + 1;
      iVar5 = iVar5 + 1;
      iVar1 = *piVar2;
    }
    puVar3 = _malloc(iVar5 * 4 + 4);
    if (puVar3 == (undefined4 *)0x0) {
      __amsg_exit(9);
    }
    puVar4 = (uint *)*param_1;
    puVar6 = puVar3;
    while (puVar4 != (uint *)0x0) {
      param_1 = param_1 + 1;
      puVar4 = FUN_0041f4bd(puVar4);
      *puVar6 = puVar4;
      puVar6 = puVar6 + 1;
      puVar4 = (uint *)*param_1;
    }
    *puVar6 = 0;
    return puVar3;
  }
  return (undefined4 *)0x0;
}



/* 0041f1ae FUN_0041f1ae undefined __cdecl FUN_0041f1ae(int * param_1, int * param_2) */

void __cdecl FUN_0041f1ae(int *param_1,int *param_2)

{
  int *piVar1;
  short sVar2;
  int iVar3;
  int *piVar4;
  int *piVar5;
  ushort uVar6;
  uint uVar7;
  int iVar8;
  ushort uVar9;
  uint uVar10;
  ushort uVar11;
  byte local_28;
  undefined1 uStack_27;
  undefined2 uStack_26;
  short local_24;
  undefined2 uStack_22;
  undefined2 local_20;
  undefined1 uStack_1e;
  byte bStack_1d;
  int *local_1c;
  int local_18;
  int local_14;
  ushort *local_10;
  ushort *local_c;
  short *local_8;
  
  piVar5 = param_2;
  piVar4 = param_1;
  local_18 = 0;
  local_28 = 0;
  uStack_27 = 0;
  uStack_26 = 0;
  local_24 = 0;
  uStack_22 = 0;
  local_20 = 0;
  uStack_1e = 0;
  bStack_1d = 0;
  uVar7 = *(ushort *)((int)param_1 + 10) & 0x7fff;
  uVar10 = *(ushort *)((int)param_2 + 10) & 0x7fff;
  uVar11 = (*(ushort *)((int)param_2 + 10) ^ *(ushort *)((int)param_1 + 10)) & 0x8000;
  uVar6 = (ushort)uVar7;
  piVar1 = (int *)(uVar10 + uVar7);
  if (((uVar6 < 0x7fff) && (uVar9 = (ushort)uVar10, uVar9 < 0x7fff)) && ((ushort)piVar1 < 0xbffe)) {
    if ((ushort)piVar1 < 0x3fc0) {
LAB_0041f251:
      piVar4[2] = 0;
      piVar4[1] = 0;
      *piVar4 = 0;
      return;
    }
    if (((uVar6 != 0) || (piVar1 = (int *)((int)piVar1 + 1), (param_1[2] & 0x7fffffffU) != 0)) ||
       ((uVar6 = 0, param_1[1] != 0 || (*param_1 != 0)))) {
      param_1 = piVar1;
      if (((uVar9 == 0) && (param_1 = (int *)((int)param_1 + 1), (param_2[2] & 0x7fffffffU) == 0))
         && ((param_2[1] == 0 && (*param_2 == 0)))) goto LAB_0041f251;
      local_14 = 0;
      local_8 = &local_24;
      param_2 = (int *)0x5;
      do {
        if (0 < (int)param_2) {
          local_c = (ushort *)(local_14 * 2 + (int)piVar4);
          local_10 = (ushort *)(piVar5 + 2);
          local_1c = param_2;
          do {
            iVar8 = FUN_0041e31a(*(uint *)(local_8 + -2),(uint)*local_c * (uint)*local_10,
                                 (uint *)(local_8 + -2));
            if (iVar8 != 0) {
              *local_8 = *local_8 + 1;
            }
            local_c = local_c + 1;
            local_10 = local_10 + -1;
            local_1c = (int *)((int)local_1c + -1);
          } while (local_1c != (int *)0x0);
        }
        local_8 = local_8 + 1;
        local_14 = local_14 + 1;
        param_2 = (int *)((int)param_2 + -1);
      } while (0 < (int)param_2);
      param_1 = (int *)((int)param_1 + 0xc002);
      if ((short)(ushort)param_1 < 1) {
LAB_0041f305:
        param_1._0_2_ = (ushort)param_1 - 1;
        if ((short)(ushort)param_1 < 0) {
          iVar8 = -(int)(short)(ushort)param_1;
          param_1._0_2_ = (ushort)param_1 + (short)iVar8;
          do {
            if ((local_28 & 1) != 0) {
              local_18 = local_18 + 1;
            }
            FUN_0041e3c7((uint *)&local_28);
            iVar8 = iVar8 + -1;
          } while (iVar8 != 0);
          if (local_18 != 0) {
            local_28 = local_28 | 1;
          }
        }
      }
      else {
        do {
          if ((bStack_1d & 0x80) != 0) break;
          FUN_0041e399((uint *)&local_28);
          param_1 = (int *)((int)param_1 + 0xffff);
        } while (0 < (short)(ushort)param_1);
        if ((short)(ushort)param_1 < 1) goto LAB_0041f305;
      }
      if ((0x8000 < CONCAT11(uStack_27,local_28)) ||
         (sVar2 = CONCAT11(bStack_1d,uStack_1e), iVar3 = CONCAT22(local_20,uStack_22),
         iVar8 = CONCAT22(local_24,uStack_26),
         (CONCAT22(uStack_26,CONCAT11(uStack_27,local_28)) & 0x1ffff) == 0x18000)) {
        if (CONCAT22(local_24,uStack_26) == -1) {
          iVar8 = 0;
          if (CONCAT22(local_20,uStack_22) == -1) {
            if (CONCAT11(bStack_1d,uStack_1e) == -1) {
              param_1._0_2_ = (ushort)param_1 + 1;
              sVar2 = -0x8000;
              iVar3 = 0;
              iVar8 = 0;
            }
            else {
              sVar2 = CONCAT11(bStack_1d,uStack_1e) + 1;
              iVar3 = 0;
              iVar8 = 0;
            }
          }
          else {
            sVar2 = CONCAT11(bStack_1d,uStack_1e);
            iVar3 = CONCAT22(local_20,uStack_22) + 1;
          }
        }
        else {
          iVar8 = CONCAT22(local_24,uStack_26) + 1;
          sVar2 = CONCAT11(bStack_1d,uStack_1e);
          iVar3 = CONCAT22(local_20,uStack_22);
        }
      }
      local_24 = (short)((uint)iVar8 >> 0x10);
      uStack_26 = (undefined2)iVar8;
      local_20 = (undefined2)((uint)iVar3 >> 0x10);
      uStack_22 = (undefined2)iVar3;
      bStack_1d = (byte)((ushort)sVar2 >> 8);
      uStack_1e = (undefined1)sVar2;
      if (0x7ffe < (ushort)param_1) goto LAB_0041f3ae;
      uVar6 = (ushort)param_1 | uVar11;
      *(undefined2 *)piVar4 = uStack_26;
      *(uint *)((int)piVar4 + 2) = CONCAT22(uStack_22,local_24);
      *(uint *)((int)piVar4 + 6) = CONCAT13(bStack_1d,CONCAT12(uStack_1e,local_20));
    }
    *(ushort *)((int)piVar4 + 10) = uVar6;
  }
  else {
LAB_0041f3ae:
    piVar4[1] = 0;
    *piVar4 = 0;
    piVar4[2] = (-(uint)(uVar11 != 0) & 0x80000000) + 0x7fff8000;
  }
  return;
}



/* 0041f3ce FUN_0041f3ce undefined __cdecl FUN_0041f3ce(int * param_1, uint param_2, int param_3) */

void __cdecl FUN_0041f3ce(int *param_1,uint param_2,int param_3)

{
  uint uVar1;
  uint uVar2;
  int iVar3;
  int *piVar4;
  undefined2 local_10;
  undefined4 local_e;
  undefined2 uStack_a;
  int iStack_8;
  
  iVar3 = 0x4295e8;
  if (param_2 != 0) {
    if ((int)param_2 < 0) {
      param_2 = -param_2;
      iVar3 = 0x429748;
    }
    if (param_3 == 0) {
      *(undefined2 *)param_1 = 0;
    }
    while (param_2 != 0) {
      iVar3 = iVar3 + 0x54;
      uVar1 = (int)param_2 >> 3;
      uVar2 = param_2 & 7;
      param_2 = uVar1;
      if (uVar2 != 0) {
        piVar4 = (int *)(iVar3 + uVar2 * 0xc);
        if (0x7fff < *(ushort *)(iVar3 + uVar2 * 0xc)) {
          local_10 = (undefined2)*piVar4;
          local_e._0_2_ = (undefined2)((uint)*piVar4 >> 0x10);
          local_e._2_2_ = (undefined2)piVar4[1];
          uStack_a = (undefined2)((uint)piVar4[1] >> 0x10);
          iStack_8 = piVar4[2];
          local_e = CONCAT22(local_e._2_2_,(undefined2)local_e) + -1;
          piVar4 = (int *)&local_10;
        }
        FUN_0041f1ae(param_1,piVar4);
      }
    }
  }
  return;
}



/* 0041f44a FUN_0041f44a byte * __cdecl FUN_0041f44a(byte * param_1, uint param_2) */

byte * __cdecl FUN_0041f44a(byte *param_1,uint param_2)

{
  ushort uVar1;
  byte *pbVar2;
  
  if (DAT_00468bec == 0) {
    pbVar2 = (byte *)_strchr((char *)param_1,param_2);
    return pbVar2;
  }
  while( true ) {
    uVar1 = (ushort)*param_1;
    if (uVar1 == 0) break;
    if ((*(byte *)((int)&DAT_00468d00 + uVar1 + 1) & 4) == 0) {
      pbVar2 = param_1;
      if (param_2 == uVar1) break;
    }
    else {
      pbVar2 = param_1 + 1;
      if (param_1[1] == 0) {
        return (byte *)0x0;
      }
      if (param_2 == CONCAT11(*param_1,param_1[1])) {
        return param_1;
      }
    }
    param_1 = pbVar2 + 1;
  }
  return (byte *)(~-(uint)(param_2 != uVar1) & (uint)param_1);
}



/* 0041f4bd FUN_0041f4bd uint * __cdecl FUN_0041f4bd(uint * param_1) */

uint * __cdecl FUN_0041f4bd(uint *param_1)

{
  size_t sVar1;
  uint *puVar2;
  
  if (param_1 != (uint *)0x0) {
    sVar1 = _strlen((char *)param_1);
    puVar2 = _malloc(sVar1 + 1);
    if (puVar2 != (uint *)0x0) {
      puVar2 = FUN_0041a4d0(puVar2,param_1);
      return puVar2;
    }
  }
  return (uint *)0x0;
}



/* 0041f4e8 RtlUnwind void __stdcall RtlUnwind(PVOID TargetFrame, PVOID TargetIp, PEXCEPTION_RECORD ExceptionRecord, PVOID ReturnValue) */

void RtlUnwind(PVOID TargetFrame,PVOID TargetIp,PEXCEPTION_RECORD ExceptionRecord,PVOID ReturnValue)

{
                    /* WARNING: Could not recover jumptable at 0x0041f4e8. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  RtlUnwind(TargetFrame,TargetIp,ExceptionRecord,ReturnValue);
  return;
}


