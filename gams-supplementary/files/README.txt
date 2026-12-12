GAMS SUPPLEMENTARY PACKAGE - Zhi Xin Tay, PhD thesis (UTM)
"A Comprehensive Framework to Design and Optimise Macro-Level Cogeneration"
Prepared 11 Dec 2026 (MYT, UTC+8). Transformers removed; fixed grid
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
  Verified 11 Dec 2026 (Phase 5, independent script): every parameter read from each .xlsx through its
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
        (A --cl=C1..C7 single-coalition switch exists for debugging only; do NOT use it for thesis results.)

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

RESULTS USED IN THE THESIS were produced on 11 Dec 2026 with these models
(GAMS 54.7, Linux, HiGHS, optcr = 0, all solves Optimal, Normal completion):
  OCM; GICM --hs=Base / SA / SB; BCF --balance=tnb / carry / hourly; --balance=tnb --pool=open;
  --balance=carry --pool=open.

CHECKSUMS (MD5)
504453f41a723db0b5461c3b792ba0a6  BCF/BCF_data.inc
57d54f5666a52ace9053c554db595cf6  BCF/BCF.gms
14fcaed14b3e679c93213a3402ae58ab  BCF/BCF_input.xlsx
f287916ec480cb2752c1c091880c7118  GICM/GICM_data.inc
c248f21659499f7efb6b455ed9040d48  GICM/GICM.gms
fcb08193011b4b2db99c6f3251e916bc  GICM/GICM_input.xlsx
04909338b308e7e86aa97e17fc3ae44b  OCM/OCM_data.inc
abafd7f5f4cabf75db42a9961a94b590  OCM/OCM.gms
8d3814200ddba8576254fa5cb3f12354  OCM/OCM_input.xlsx

CHECKSUMS (SHA-256)
1b8aa3afb3f508a4e0bb4cc088f6663bcf370880cf8a4648a6e4d0ee99ba392d  BCF/BCF_data.inc
88be9174228832d87e3cdf378f0344e07081f3fefe07cda8b7f9af2b9a72d50e  BCF/BCF.gms
4c4f6d5e8a56d1712b3c6da44d464f39e3568c0ba05b678362acb1c47a2438fb  BCF/BCF_input.xlsx
c53ef6b3725c4ec10036cd29f032664366426b41487763b1d5bf775ede8e2f1d  GICM/GICM_data.inc
8bf03d3fa9d79575e4ab7e424304642b9d50475f58e0293e51126d617046ad23  GICM/GICM.gms
c35601cfa1d4c4743ef23be0ac49af29787ecfdcac31cb562cddafce6c5f80a2  GICM/GICM_input.xlsx
88bbefa05642b7577e8d39907e24bbfa0507845238e14580749ad0ebe2423542  OCM/OCM_data.inc
4d4a12349893bcb0b8ef1cc6be13aead6ce34519e5934f575dc26ff2d520f0db  OCM/OCM.gms
f36fb8990732e15756c1f6877db98cb2ecf71aaaeb253b50382c55dfa1c31960  OCM/OCM_input.xlsx
