GAMS SUPPLEMENTARY PACKAGE - Zhi Xin Tay, PhD thesis (UTM)
"A Comprehensive Framework to Design and Optimise Macro-Level Cogeneration"
Prepared 30 Dec 2026 (MYT, UTC+8). Fixed grid
interface GIeff = 0.98; electricity demand = Angizeh et al. (2020) profiles; heat demand =
frozen NORMINV (OCM) and RANDBETWEEN (GICM/BCF) series.

Note: the storage input sheet is named "EES" in the workbooks because the GAMS code reads
that range name; in the thesis the abbreviation is ESS (energy storage system).

CONTENTS
  OCM/   OCM.gms         Optimal Cogeneration Model (Scenarios A, B, C, S1, S2, S3 in one run)
         OCM_input.xlsx  clean input (5 sheets: TimeData, FinancialData, Grid, Boiler, CHP)
         OCM_data.inc    the same data as a GAMS include (for runs without GDXXRW, e.g. Linux)
  GICM/  GICM.gms        Game-theoretical Integrated Cogeneration Model (C1-C7 x {no CHP, CHP} + Stage 2)
         GICM_input.xlsx clean input (8 sheets: TimeData, TimeData_WE, FinancialData, Grid, Tariff, Boiler, CHP, EES)
         GICM_data.inc
  BCF/   BCF.gms         Blockchain-enabled Cogeneration Framework (GICM grand coalition C7 + Stableswap pool)
         BCF_input.xlsx  clean input (8 sheets, as GICM; Grid sheet adds SMP = RM 0.2030/kWh; no IP tariff)
         BCF_data.inc

INPUT FILES - WHAT IS IN THEM
  Each workbook holds only the data read by its model through the GDXXRW ranges written in the
  $onecho block of the .gms file. No formulas (values only), no transformer sheet, no scratch sheets.
  Row 1 (units) and the right-hand "Notes" column are documentation only and lie outside the GDXXRW ranges.
  Verified 11 Dec 2026 (independent script): every parameter read from each .xlsx through its
  GDXXRW range is identical to the matching *_data.inc (OCM 221 values, GICM 472, BCF 425); every
  column read is used by the model; every sheet is read.
  Demand values are FROZEN (pasted as values): OCM heat from Excel NORMINV (thesis Appendix B);
  GICM/BCF heat from Excel RANDBETWEEN (+/-5%) scaled by the heat-to-power ratio (thesis Appendix C).
  Electricity demand = Angizeh et al. (2020) profiles.

HOW TO RUN  (solver HiGHS, optcr = 0; results in RM/y)
  Windows with Excel/GDXXRW: put the .gms and .xlsx in the same folder and run, e.g.
      gams OCM.gms
  Without GDXXRW (Linux/macOS), read the include file instead:
      gams OCM.gms --datainc=OCM_data.inc
  (With --datainc the final export of the result .gdx to .xlsx via gdxxrw is skipped; the .gdx is still written.)

  OCM   gams OCM.gms                      -> all 6 scenarios in one run (~10 s)
        output: OCMresult.gdx (/.xlsx)

  GICM  gams GICM.gms --hs=Base           -> C1-C7 (no CHP and CHP) + Stage 2 allocation, Base (~30 min)
        gams GICM.gms --hs=SA             -> same, heat-to-power Scenario A (~30 min)
        gams GICM.gms --hs=SB             -> same, Scenario B (~19 min)
        gams GICM.gms                     -> no switch = all 3 scenarios, 21 coalition cases, one session
        output: GICMresult1.gdx (/.xlsx). Hourly/hub reports are for the Base grand coalition C7 with CHP.
        (A --cl=C1..C7 single-coalition switch exists for debugging only; do not use it for thesis results.)

  BCF   gams BCF.gms --balance=tnb        -> MAIN CASE (default if no switch): carry-over token ledger +
                                            explicit TNB balancing of the park, costed hourly
        gams BCF.gms --balance=carry      -> carry-over pool, uncosted (relaxed upper bound)
        gams BCF.gms --balance=hourly     -> strict hourly balance (surplus sold at SMP)
        optional --pool=open              -> pool limits 0..D instead of the stable region (corner test)
        output: BCFresult1.gdx (/.xlsx). Runtimes 0.5-4 min each.

LICENCE NOTE - RUN ONE GAMS JOB AT A TIME
  The GAMS free personal / academic network licence caps concurrent sessions ("Node limit exceeded", 403).
  Never start two GAMS jobs in parallel and do not split GICM into single-coalition runs. Run GICM per
  scenario (--hs=Base, then SA, then SB) or once with no switch. HiGHS is used because commercial solvers
  (e.g. CPLEX) run only in demo (size-limited) mode under the free licence.

RUNS OF THIS PACKAGE (solver HiGHS, optcr = 0):
  OCM is unchanged from the 11 Dec 2026 package.
  GICM settles inter-park exchange on delivered electricity: fin5 and P2Pnet use
  IPTariff x (Eimp - Teff x Eexp). The GICM and BCF figures on the appendix site are
  results of these revised models solved with HiGHS at optcr = 0 (30 Dec 2026).
  Runs:
  OCM; GICM --hs=Base / SA / SB; BCF --balance=tnb / carry / hourly; --balance=tnb --pool=open;
  --balance=carry --pool=open.

CHECKSUMS (MD5)
be77090b94c2ad2362a617fe4806421b  BCF/BCF_data.inc
4e0d4c7aee995d20b015d1be2d29b171  BCF/BCF.gms
95f76e36eee39a5ca16dd0937d095e03  BCF/BCF_input.xlsx
6827b838445b460e8cec8c838cb3f06c  GICM/GICM_data.inc
6889ceab89582d579314bac72c349f5f  GICM/GICM.gms
10e26702f421ae7570390584072cf5fd  GICM/GICM_input.xlsx
16479bedd16d3d932d55515e313fd9fd  OCM/OCM_data.inc
47db440e265f3319d661cc42859edd07  OCM/OCM.gms
8d3814200ddba8576254fa5cb3f12354  OCM/OCM_input.xlsx

CHECKSUMS (SHA-256)
62ae8b41d70e07e49431e06dd4d45205d9d5a28535bdd95575c7dcdae74079ed  BCF/BCF_data.inc
dc068a926daeacf190749d16f114ac3bace5616a47ad4dec29dbd972e2c19f8b  BCF/BCF.gms
780d2f0e7fc1a4d1ca3a98b0b165be67dd5117b8dbaf9a75ec99c5ee0adb6599  BCF/BCF_input.xlsx
aeda415b1176fe526a023820babc96a4ca33f5ceefe6d2e7c55271883a985a22  GICM/GICM_data.inc
d852343094f00c9af159a12a97a83a47febc8b5627fda57e6d5106a542f3746f  GICM/GICM.gms
d9352459fd4261e73254e9f70135ecb8c5ed33a167585f00018de6cb2f1e5892  GICM/GICM_input.xlsx
e64a5f1028f0413056e47b41eaaca227df6eeb026ec1a70372a0bdca9beb2d6c  OCM/OCM_data.inc
18e05a7c2d1a8fb5269608afc8ecfe2e1b4823901dec3fae828430ff9a5ffe99  OCM/OCM.gms
f36fb8990732e15756c1f6877db98cb2ecf71aaaeb253b50382c55dfa1c31960  OCM/OCM_input.xlsx
