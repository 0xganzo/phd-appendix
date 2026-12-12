GAMS CLEAN PACKAGE v4 - Zhi Xin (Alex) Tay, PhD thesis (UTM)
"A Comprehensive Framework to Design and Optimise Macro-Level Cogeneration"
Prepared 11 Dec 2026 (MYT, UTC+8). Model version v3.0 (transformers removed; fixed grid
interface GIeff = 0.98; electricity demand = Angizeh et al. (2020) profiles; heat demand =
frozen NORMINV (OCM) and RANDBETWEEN (GICM/BCF) series).

Note: the storage input sheet is named "EES" in the workbooks because the GAMS code reads
that range name; in the thesis the abbreviation is ESS (energy storage system).

CONTENTS
  OCM/   OCM_final_v3.gms   Optimal Cogeneration Model (Scenarios A, B, C, S1, S2, S3 in one run)
         OCM_input_v3.xlsx  clean input (5 sheets: TimeData, FinancialData, Grid, Boiler, CHP)
         OCM_data_v3.inc    the same data as a GAMS include (for runs without GDXXRW, e.g. Linux)
  GICM/  GICM_final_v3.gms  Game-theoretical Integrated Cogeneration Model (C1-C7 x {no CHP, CHP} + Stage 2)
         GICM_input_v3.xlsx clean input (8 sheets: TimeData, TimeData_WE, FinancialData, Grid, Tariff, Boiler, CHP, EES)
         GICM_data_v3.inc
  BCF/   BCF_final_v3.gms   Blockchain-enabled Cogeneration Framework (GICM grand coalition C7 + Stableswap pool)
         BCF_input_v3.xlsx  clean input (8 sheets, as GICM; Grid sheet adds SMP = RM 0.2030/kWh; no IP tariff)
         BCF_data_v3.inc

INPUT FILES - WHAT IS IN THEM
  Each workbook holds only the data read by its model through the GDXXRW ranges written in the
  $onecho block of the .gms file. No formulas (values only), no transformer sheet, no scratch sheets.
  Row 1 (units) and the right-hand "Notes" column are documentation only and lie outside the GDXXRW ranges.
  Verified 11 Dec 2026 (Phase 5, independent script): every parameter read from each .xlsx through its
  GDXXRW range is identical to the matching *_data_v3.inc (OCM 221 values, GICM 472, BCF 425); every
  column read is used by the model; every sheet is read.
  Demand values are FROZEN (pasted as values): OCM heat from Excel NORMINV (thesis Appendix B);
  GICM/BCF heat from Excel RANDBETWEEN (+/-5%) scaled by the heat-to-power ratio (thesis Appendix C).
  Electricity demand = Angizeh et al. (2020) profiles.

HOW TO RUN  (solver HiGHS, optcr = 0; results in RM/y)
  Windows with Excel/GDXXRW: put the .gms and .xlsx in the same folder and run, e.g.
      gams OCM_final_v3.gms
  Without GDXXRW (Linux/macOS), read the include file instead:
      gams OCM_final_v3.gms --datainc=OCM_data_v3.inc
  (With --datainc the final export of the result .gdx to .xlsx via gdxxrw is skipped; the .gdx is still written.)

  OCM   gams OCM_final_v3.gms                      -> all 6 scenarios in one run (~10 s)
        output: OCMv3.0result.gdx (/.xlsx)

  GICM  gams GICM_final_v3.gms --hs=Base           -> C1-C7 (no CHP and CHP) + Stage 2 allocation, Base (~30 min)
        gams GICM_final_v3.gms --hs=SA             -> same, heat-to-power Scenario A (~30 min)
        gams GICM_final_v3.gms --hs=SB             -> same, Scenario B (~19 min)
        gams GICM_final_v3.gms                     -> no switch = all 3 scenarios, 21 coalition cases, one session
        output: GICMresult1.gdx (/.xlsx). Hourly/hub reports are for the Base grand coalition C7 with CHP.
        (A --cl=C1..C7 single-coalition switch exists for debugging only; do NOT use it for thesis results.)

  BCF   gams BCF_final_v3.gms --balance=tnb        -> MAIN CASE (default if no switch): carry-over token ledger +
                                                      explicit TNB balancing of the park, costed hourly
        gams BCF_final_v3.gms --balance=carry      -> carry-over pool, uncosted (relaxed upper bound)
        gams BCF_final_v3.gms --balance=hourly     -> strict hourly balance (surplus sold at SMP)
        optional --pool=open                       -> pool limits 0..D instead of the stable region (corner test)
        output: BCFresult1.gdx (/.xlsx). Runtimes 0.5-4 min each.

LICENCE NOTE - RUN ONE GAMS JOB AT A TIME
  The GAMS free personal / academic network licence caps concurrent sessions ("Node limit exceeded", 403).
  Never start two GAMS jobs in parallel and do not split GICM into single-coalition runs. Run GICM per
  scenario (--hs=Base, then SA, then SB) or once with no switch. HiGHS is used because commercial solvers
  (e.g. CPLEX) run only in demo (size-limited) mode under the free licence.

RESULTS USED IN THE THESIS (v4) were produced on 11 Dec 2026 with exactly these .gms and .inc files
(GAMS 54.7, Linux, HiGHS, optcr = 0, all solves Optimal, Normal completion):
  OCM; GICM --hs=Base / SA / SB; BCF --balance=tnb / carry / hourly; --balance=tnb --pool=open;
  --balance=carry --pool=open.

CHECKSUMS (MD5)
eebe7e0414e40768f2cd80df994fff38  BCF/BCF_data_v3.inc
9cc791156f565f6eb5c4b3b26f0262ba  BCF/BCF_final_v3.gms
14fcaed14b3e679c93213a3402ae58ab  BCF/BCF_input_v3.xlsx
58dcdc391b64e413023ea8da098d6997  GICM/GICM_data_v3.inc
7dd8482cc5e1fe69dfb3d3fd708d277e  GICM/GICM_final_v3.gms
fcb08193011b4b2db99c6f3251e916bc  GICM/GICM_input_v3.xlsx
499a1d47d297f8b1d95dfdae9c476b75  OCM/OCM_data_v3.inc
40af6837f2e6a47e3c2acbc04425bc2b  OCM/OCM_final_v3.gms
8d3814200ddba8576254fa5cb3f12354  OCM/OCM_input_v3.xlsx

CHECKSUMS (SHA-256)
2e1483c8f9644001f3db508990eef0b8b8be0b0e4e0e82c80cbff014a2cf4ee7  BCF/BCF_data_v3.inc
7db31ed7cb2719aa56c37932c67f3ef573e7f6fa92beaaff4b66d398271180b8  BCF/BCF_final_v3.gms
4c4f6d5e8a56d1712b3c6da44d464f39e3568c0ba05b678362acb1c47a2438fb  BCF/BCF_input_v3.xlsx
81ccc1dbbf99ddfd997ca02e4275512b42ce0d3eb1aff70e1c9041fb1cb91d87  GICM/GICM_data_v3.inc
f36f6c16e9ba5a50a0ba20b781de2ca3efec488c93612455d7584e33157e76e3  GICM/GICM_final_v3.gms
c35601cfa1d4c4743ef23be0ac49af29787ecfdcac31cb562cddafce6c5f80a2  GICM/GICM_input_v3.xlsx
6a382df3ac32f2ed1b6a022d0ec45bdc186cd33f3e494d757e625ce0e82b8027  OCM/OCM_data_v3.inc
979c843a95716cba05b6d84345c75b553970ffdca6047d687d230c71fde9bf16  OCM/OCM_final_v3.gms
f36fb8990732e15756c1f6877db98cb2ecf71aaaeb253b50382c55dfa1c31960  OCM/OCM_input_v3.xlsx
