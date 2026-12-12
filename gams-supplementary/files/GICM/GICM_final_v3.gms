$title Game-theoretical Integrated Cogeneration Model (GICM)
$onText
Changelog:
20/11/2026
v2.0
1. RP4 electricity tariff (TNB, effective 1 Jul 2025 - 31 Dec 2027) included:
   Co-Generator, Non-Domestic Medium Voltage ToU, applied to each energy hub (facility account).
   - Energy: peak 0.3132 RM/kWh, off-peak 0.2723 RM/kWh (Tariff sheet).
   - Peak window 14:00-22:00, Monday-Friday only (pt = t15*t22, assuming t1 = 00:00-01:00).
   - Capacity 30.19 + Network 66.87 RM/kW/month on the peak-period MD of each hub (replaces E2 MD 37 RM/kW/month).
   - Standby 14.00 RM/kW/month on the installed CHP capacity of each hub.
   - Retail charge RM 200/month per hub.
   - MD is metered on grid import (Eg) only; P2P exchange through the inter-park connection is not metered by TNB.
2. Two representative day types: weekday (wd) and weekend/public holiday (we).
   Operating costs are weighted by DWD and DWE days (FinancialData sheet); unit sizing is shared.
   All operational variables and equations (energy balance, ESS, P2P exchange, units) are indexed by day type d.
   Each day type cycles the ESS back to its starting SOC.
3. Inter-park (P2P) tariff given for both day types (TariffE_ weekday, TariffE__WE weekend), with the
   weekday peak window aligned to t15*t22.
4. Standby charge now based on total installed CHP capacity of each hub (previously max single-type CHP output).
5. Bat_on and TES_on declared Binary; MD and MCHP declared Positive.
6. Monthly demand, standby and retail charges annualised with x12 directly (DOM removed).
7. ESS charge and discharge binaries both linked to Bat_on/TES_on (grid5-grid8), so no charge or
   discharge flag is reported when storage is not installed.
8. TAC_(eh) uses the investment of its own hub, CRF*TIC_(eh) (previously CRF*TIC of the whole park).
9. CHP III (c3) included in the CHP results (Result_CHP).
10. Results reported as annual values (RM/y) per hub and for the park, and hourly results per day type.
11. Uses HiGHS instead of CPLEX (option mip = HiGHS), relative gap 0.01% (optcr = 0.0001).
12. Unused MINLP solver option removed.
13. Explicit gdxxrw ranges matching GICMTable_RP4.xlsx. Weekend demands (Dh_WE, De_WE) are read as tdwe
    from TimeData!M2:P74, because TimeData columns E:K hold the load-generation helper columns.
    Tariff sheet: TariffE_WE (G), TariffE__WE (H); FinancialData: DWD (J), DWE (K); Grid: Cap, Net, Retail (D:F).
v2.1 (02/12/2026) - changes marked "*v2.1" in the code
14. [FIX] Inter-park tariff labels: the code read tariff(t,'TariffE_') and tariff(t,'TariffE__WE'), which do
    not exist in GICMTable_RP4.xlsx (Tariff sheet columns are IPTariff and IPTariff_WE). The model did not
    compile (error 116, label unknown). Now reads IPTariff / IPTariff_WE.
15. [FIX] ESS bound order: SOCE.fx/SOCH.fx(eh,d,'t24') were set before the .up/.lo lines, which then
    overwrote them, so the end-of-day SOC was free. The .fx lines are now after .up/.lo, so each day type
    ends at its starting SOC (20% of capacity), as stated in the text.
16. [CHANGE] optcr = 0 (proven optimum) instead of 0.0001.
17. [NEW] Stage 1 of the GICM: all 7 coalitions C1..C7 of the three hubs are solved in a loop, each
    (a) without CHP (current practice): each facility alone, n_chp fixed at 0 (grid, boilers and ESS);
        solved for C1..C3, and the TAC without CHP of C4..C7 is the sum over the members, and
    (b) with CHP (grid, boilers, CHP, ESS and P2P inside the coalition).
    ESS is allowed without CHP because boilers have a 20% minimum load and no on/off switching: the heat
    demand of EH2 falls to 19.7% of its peak, so boilers alone cannot follow it (infeasible). Hubs outside the coalition have zero demand and
    no exchange, so the coalition TAC is the sum of TAC_(eh) over its members.
    TS(C) = TAC without CHP - TAC with CHP (Table 4.9).
18. [NEW] Heat-to-power sensitivity (Table 4.11): Base (2.0/1.5/1.0), SA (1.5/2.0/1.0), SB (2.5/1.5/1.0).
    Heat demand Dh = Dh(Excel) x HPR(scenario)/HPR(Base), so the +-5% random variation is kept.
19. [NEW] Stage 2: cooperative game (Maali, 2009; Eq. 2.14-2.18): strategic weight Wf, then the LP
    max lambda s.t. CSAll(f) >= lambda*Wf(f), CSAll(f) >= TS(f), sum CSAll(f) = TS(C7). Core check added
    (r_core), and a variant ALLOCC that also imposes the core conditions of C4..C6 (r_allocc).
20. [NEW] Optional data include for runs without GDXXRW (Linux): gams GICM_final.gms --datainc=data.inc
    Optional single-case runs: --hs=Base --cl=C7 (default: all scenarios and coalitions).
21. Hourly/hub reports (r_obj, r_elec, ...) are for the Base grand coalition C7 with CHP.
22. [FIX] Up to four boilers of each type per hub (bmax = 4; five in scenario SB). With the three of the
    Boiler sheet, EH1 cannot meet its peak heat demand of 4,065 kW without CHP (boiler maximum
    3 x (400 + 350 + 450) = 3,600 kW), so the case without CHP is infeasible. In SB (EH1 ratio 2.5) the
    peak heat demand of EH1 is 5,082 kW, above 4 x 1,200 = 4,800 kW, so five are allowed in SB.
v3.0 (11/12/2026) - changes marked "*v3.0" in the code; base: the file used for the 7 Dec runs
    (GICM_final_patched.gms = GICM_final.gms v2.1 + $onImplicitAssign + al4 with sum(hsN, r_TS(hsN,cl))).
23. [CHANGE] Transformers removed (set tr, Transformer sheet, n_tr, out_tr, Eg_tr, investment, O&M, equations
    eb7, unit1-unit3, unit13, results r_tr and the tr entries of r_des/r_select). Replaced by a fixed grid
    interface with efficiency GIeff = 0.98 (Grid sheet): Ep1 = GIeff x Eg (eb2). No capacity limit and no cost.
    Energy charge, MD (capacity + network) and grid carbon are metered on the full import Eg. The inter-park
    efficiency Teff = 0.95 is unchanged.
24. [CHANGE] Heat demand Dh = the user's frozen Excel values (TimeData column C of the original workbook,
    RANDBETWEEN(0.95*H, 1.05*H) kW with H = De x heat-to-power ratio), replacing the values of 02/12/2026.
    The workbook built EH1 at a ratio of 2.5; for the Base case (2.0) the EH1 values are scaled by 2.0/2.5.
    With item 18, SB (EH1 2.5) therefore uses the frozen EH1 values as generated, and SA uses
    EH1 x 1.5/2.0 and EH2 x 2.0/1.5 of the Base values. Electricity demand (x3 / x1 / x10) unchanged.
    Peak heat demand of EH1: Base 3,953.6 kW (> 3,600 kW, so bmax = 4 is still needed), SB 4,942 kW
    (> 4,800 kW, so bmax = 5 is still needed in SB); SA peak of EH2: 3,700 kW (bmax = 4). The minimum heat
    demand of EH2 is 19.5% of its peak (item 17: below the 20% boiler minimum load, so ESS stays allowed without CHP).
25. [CHANGE] Clean input file GICM_input_v3.xlsx (only the data read by the model; weekend demand in sheet
    TimeData_WE); include file for runs without GDXXRW: gams GICM_final_v3.gms --datainc=GICM_data_v3.inc
Input file: GICM_input_v3.xlsx
$offText
$onImplicitAssign
option mip = HiGHS;
*v2.1 [16] proven optimum
option optcr = 0;
option reslim = 1e6;
$onecho > GICM_input1.txt
par=td rng=TimeData!a2:d74 rdim=2 cdim=1
par=tdwe rng=TimeData_WE!a2:d74 rdim=2 cdim=1
par=fd rng=FinancialData!a2:i3 cdim=1
par=grid rng=Grid!a2:f3 cdim=1
par=tariff rng=Tariff!a2:f26 rdim=1 cdim=1
par=b_data rng=Boiler!a2:g5 rdim=1 cdim=1
par=chp_data rng=CHP!a2:h5 rdim=1 cdim=1
par=ees_data rng=EES!a2:f4 rdim=1 cdim=1
$offecho
$onecho > GICM_output1.txt
par=r_obj rng=Result_P!a1 rdim=1 cdim=1
par=r_elec rng=Result_E!a1 rdim=3 cdim=1
par=r_heat rng=Result_H!a1 rdim=3 cdim=1
par=r_b rng=Result_B!a1 rdim=3 cdim=1
par=r_chp rng=Result_CHP!a1 rdim=3 cdim=1
par=r_select rng=Result_Selection!a1 rdim=2
$offecho
Sets
    d       'day type'          / wd 'weekday', we 'weekend and public holiday' /
    t       '24h'               / t1*t24    /
    pt(t)   'RP4 peak 14-22h'   / t15*t22   /
    b       'boiler'            / b1*b3     /
    c       'chp'               / c1*c3     /
    eh      'energy hub'        / eh1*eh3   /
;
*v2.1 [20] data from include file (Linux runs) or from Excel via GDXXRW (Windows)
$ifThen set datainc
$include %datainc%
$else
Parameters
    td(eh,t,*)                                  'time data, weekday'
    tdwe(eh,t,*)                                'time data, weekend and public holiday'
    fd(*)                                       'financial data'
    grid(*)                                     'grid'
    tariff(t,*)                                 'tariff'
    b_data(b,*), chp_data(c,*)                  'unit data'
    ees_data(*,*)                               'ees data'
;
$call GDXXRW i=GICM_input_v3.xlsx o=GICM_input_v3.gdx trace=3 @GICM_input1.txt
$if errorlevel 1 $abort 'GDXXRW failed to read GICM_input_v3.xlsx'
$gdxin GICM_input_v3.gdx
$load td tdwe fd grid tariff b_data chp_data ees_data
$gdxin
;
$endIf


Scalar
*ESS
    SOCE_0, SOCH_0          'initial state of EES'
    CRF                     'capital recovery factor'
    MPY                     'months per year'   /12/
;
Parameters
    w(d)            'days per year of each day type'
    De(eh,d,t)      'electricity demand kW'
    Dh(eh,d,t)      'heat demand kW'
    TE(d,t)         'grid electricity energy tariff RM/kWh'
    TP2P(d,t)       'inter-park (P2P) electricity tariff RM/kWh'
    TNG(t)          'natural gas tariff RM/kWh'
;
*capital recovery factor
CRF=(fd('i')*power((1+fd('i')),fd('N')))/(power((1+fd('i')),fd('N'))-1);
*day-type weights (days per year)
w('wd') = fd('DWD');
w('we') = fd('DWE');
abort$(abs(sum(d, w(d)) - fd('AOD')) > 1e-6) 'DWD + DWE must equal AOD';
De(eh,'wd',t) = td(eh,t,'De');  De(eh,'we',t) = tdwe(eh,t,'De_WE');
Dh(eh,'wd',t) = td(eh,t,'Dh');  Dh(eh,'we',t) = tdwe(eh,t,'Dh_WE');
TE('wd',t)   = tariff(t,'TariffE');   TE('we',t)   = tariff(t,'TariffE_WE');
*v2.1 [14] inter-park tariff columns of GICMTable_RP4.xlsx are IPTariff and IPTariff_WE
TP2P('wd',t) = tariff(t,'IPTariff');  TP2P('we',t) = tariff(t,'IPTariff_WE');
TNG(t)       = tariff(t,'TariffNG');
*v2.1 [22] boiler MaxUnit is set per heat-to-power scenario in the coalition loop (bmax: 4, or 5 in SB)
abort$(sum((d,t), TP2P(d,t)) = 0) 'Tariff: inter-park columns IPTariff / IPTariff_WE missing or empty';
abort$(sum((eh,t), De(eh,'we',t)) = 0) 'TimeData: weekend demand column De_WE missing or empty';
abort$(sum(t, TE('we',t)*TP2P('we',t)) = 0) 'Tariff: weekend columns TariffE_WE / IPTariff_WE missing or empty';

Variable
    TAC                                                                     'objective, RM/y'
    TIC_(eh), TIC, TOM_(eh), TOM, TUC_(eh), TUC, TCC_(eh), TCC, TAC_(eh)    'financial'
    Etariff(eh), NGtariff(eh)                                               'grid'
;
Positive Variable
    MD(eh)          'peak-period maximum demand, kW'
    MCHP(eh)        'standby capacity, kW'
    Eg(eh,d,t), NG(eh,d,t), NG1(eh,d,t), NG2(eh,d,t), Ep1(eh,d,t), Ep2(eh,d,t), Hp1(eh,d,t), Hp2(eh,d,t)                                'energy balance'
    SOCE(eh,d,t), Ech(eh,d,t), Edch(eh,d,t), SOCH(eh,d,t), Hch(eh,d,t), Hdch(eh,d,t)                                                    'ESS balance'
    Eexp(eh,d,t), Eimp(eh,d,t)                                                                                                          'microgrid balance'
    out_b(eh,b,d,t), out_chpe(eh,c,d,t), out_chph(eh,c,d,t), NG2_b(eh,b,d,t), NG1_chp(eh,c,d,t)   'unit balance'
;
Integer Variable
    n_b(eh,b), n_chp(eh,c)                                                  'number of unit'
;
Binary Variable
    Bat_on(eh), TES_on(eh)                                                  'ESS investment'
    IEch(eh,d,t), IEdch(eh,d,t), IHch(eh,d,t), IHdch(eh,d,t)                'ESS decision'
    IEexp(eh,d,t), IEimp(eh,d,t)                                            'microgrid decision'
;

*ESS bounds
SOCE_0=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;SOCE.up(eh,d,t)=ees_data('Bat','Max')
;SOCE.lo(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;Ech.up(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;Ech.lo(eh,d,t)=0
;Edch.up(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;Edch.lo(eh,d,t)=0
*v2.1 [15] fix the end-of-day SOC after the .up/.lo bounds (previously overwritten)
;SOCE.fx(eh,d,'t24')=SOCE_0
;SOCH_0=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;SOCH.up(eh,d,t)=ees_data('TES','Max')
;SOCH.lo(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;Hch.up(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;Hch.lo(eh,d,t)=0
;Hdch.up(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;Hdch.lo(eh,d,t)=0
;SOCH.fx(eh,d,'t24')=SOCH_0
;

Equation
    obj1
    fin1, fin2, fin3, fin4, fin5, fin6, fin7, fin8, fin9
    grid1, grid2, grid3, grid4, grid5, grid6, grid7, grid8
    eb1, eb2, eb3, eb4, eb5, eb6, eb8, eb9, eb10
    ess1, ess2, ess3, ess4, ess5, ess6, ess7, ess8
    mg1, mg2, mg3, mg4
    unit4, unit5, unit6, unit7, unit8, unit9, unit10, unit11, unit12, unit14, unit15
;
*objective function (RM/y)
obj1.. TAC =e= CRF*TIC + TOM + TUC + TCC;
*financial (annual values: daily costs weighted by days per year of each day type)
*v3.0 [23] no transformer investment or O&M (fixed grid interface, no cost)
fin1(eh).. TIC_(eh) =e= sum(b, b_data(b,'IC')*n_b(eh,b)) + sum(c, chp_data(c,'IC')*n_chp(eh,c)) + ees_data('Bat','IC')*Bat_on(eh) + ees_data('TES','IC')*TES_on(eh);
fin2.. TIC =e= sum(eh, TIC_(eh));
fin3(eh).. TOM_(eh) =e= sum(d, w(d)*( sum((b,t), b_data(b,'OMC')*out_b(eh,b,d,t)) + sum((c,t), chp_data(c,'OMC')*(out_chpe(eh,c,d,t)+out_chph(eh,c,d,t))) ));
fin4.. TOM =e= sum(eh, TOM_(eh));
fin5(eh).. TUC_(eh) =e= Etariff(eh) + NGtariff(eh) + sum((d,t), w(d)*TP2P(d,t)*Eimp(eh,d,t)) - sum((d,t), w(d)*TP2P(d,t)*Eexp(eh,d,t));
fin6.. TUC =e= sum(eh, TUC_(eh));
fin7(eh).. TCC_(eh) =e= sum((d,t), w(d)*(Eg(eh,d,t)*fd('GridCO2') + NG(eh,d,t)*fd('NGCO2')));
fin8.. TCC =e= sum(eh, TCC_(eh));
fin9(eh).. TAC_(eh) =e= CRF*TIC_(eh) + TOM_(eh) + TUC_(eh) + TCC_(eh);
*grid (RP4, per hub): energy charge + (capacity + network) on peak MD + standby on CHP capacity + retail
grid1(eh,pt).. MD(eh) =g= Eg(eh,'wd',pt);
grid2(eh).. MCHP(eh) =e= sum(c, n_chp(eh,c)*chp_data(c,'Max'));
grid3(eh).. Etariff(eh) =e= sum((d,t), w(d)*TE(d,t)*Eg(eh,d,t)) + MPY*( MD(eh)*(grid('Cap') + grid('Net')) + MCHP(eh)*grid('Stdby') + grid('Retail') );
grid4(eh).. NGtariff(eh) =e= sum((d,t), w(d)*TNG(t)*NG(eh,d,t));
grid5(eh,d,t).. Bat_on(eh) =g= IEch(eh,d,t);
grid6(eh,d,t).. TES_on(eh) =g= IHch(eh,d,t);
grid7(eh,d,t).. Bat_on(eh) =g= IEdch(eh,d,t);
grid8(eh,d,t).. TES_on(eh) =g= IHdch(eh,d,t);
*energy balance
eb1(eh,d,t).. De(eh,d,t) + Ech(eh,d,t) + Eexp(eh,d,t) =e= Edch(eh,d,t) + Ep1(eh,d,t) + Ep2(eh,d,t) + Eimp(eh,d,t);
*v3.0 [23] fixed grid interface: delivered electricity = GIeff x grid import
eb2(eh,d,t).. Ep1(eh,d,t) =e= grid('GIeff')*Eg(eh,d,t);
eb3(eh,d,t).. sum(c, out_chpe(eh,c,d,t)) =e= Ep2(eh,d,t);
eb4(eh,d,t).. Dh(eh,d,t) + Hch(eh,d,t) =e= Hdch(eh,d,t) + Hp1(eh,d,t) + Hp2(eh,d,t);
eb5(eh,d,t).. sum(b, out_b(eh,b,d,t)) =e= Hp2(eh,d,t);
eb6(eh,d,t).. sum(c, out_chph(eh,c,d,t)) =e= Hp1(eh,d,t);
eb8(eh,d,t).. NG(eh,d,t) =e= NG1(eh,d,t) + NG2(eh,d,t);
eb9(eh,d,t).. NG1(eh,d,t) =e= sum(c, NG1_chp(eh,c,d,t));
eb10(eh,d,t).. NG2(eh,d,t) =e= sum(b, NG2_b(eh,b,d,t));
*EES operation (each day type cycles back to its starting SOC)
ess1(eh,d,t).. SOCE(eh,d,t) =e= SOCE_0$(ord(t)=1) + SOCE(eh,d,t-1)$(ord(t)>1) + Ech(eh,d,t)*ees_data('Bat','ceff') - Edch(eh,d,t)/ees_data('Bat','dceff');
ess2(eh,d,t).. Edch(eh,d,t) =l= ees_data('Bat','LimitRatio')*ees_data('Bat','Max')*IEdch(eh,d,t);
ess3(eh,d,t).. Ech(eh,d,t) =l= ees_data('Bat','LimitRatio')*ees_data('Bat','Max')*IEch(eh,d,t);
ess4(eh,d,t).. IEch(eh,d,t) + IEdch(eh,d,t) =l= 1;
ess5(eh,d,t).. SOCH(eh,d,t) =e= SOCH_0$(ord(t)=1) + SOCH(eh,d,t-1)$(ord(t)>1) + Hch(eh,d,t)*ees_data('TES','ceff') - Hdch(eh,d,t)/ees_data('TES','dceff');
ess6(eh,d,t).. Hdch(eh,d,t) =l= ees_data('TES','LimitRatio')*ees_data('TES','Max')*IHdch(eh,d,t);
ess7(eh,d,t).. Hch(eh,d,t) =l= ees_data('TES','LimitRatio')*ees_data('TES','Max')*IHch(eh,d,t);
ess8(eh,d,t).. IHch(eh,d,t) + IHdch(eh,d,t) =l= 1;
*microgrid (inter-park P2P exchange)
mg1(d,t).. sum(eh, Eexp(eh,d,t)*grid('Teff')) =e= sum(eh, Eimp(eh,d,t));
mg2(eh,d,t).. Eexp(eh,d,t) =l= 1000000*IEexp(eh,d,t);
mg3(eh,d,t).. Eimp(eh,d,t) =l= 1000000*IEimp(eh,d,t);
mg4(eh,d,t).. IEimp(eh,d,t) + IEexp(eh,d,t) =l= 1;
*Unit
unit4(eh,b,d,t).. out_b(eh,b,d,t) =e= b_data(b,'Heff')*NG2_b(eh,b,d,t);
unit5(eh,b,d,t).. out_b(eh,b,d,t) =l= n_b(eh,b)*b_data(b,'Max');
unit6(eh,b,d,t).. out_b(eh,b,d,t) =g= n_b(eh,b)*b_data(b,'Min');
unit7(eh,c,d,t).. out_chpe(eh,c,d,t) =e= chp_data(c,'Eeff')*NG1_chp(eh,c,d,t);
unit8(eh,c,d,t).. out_chph(eh,c,d,t) =e= chp_data(c,'Heff')*NG1_chp(eh,c,d,t);
unit9(eh,c,d,t).. out_chpe(eh,c,d,t) =l= n_chp(eh,c)*chp_data(c,'Max');
unit10(eh,c,d,t).. out_chpe(eh,c,d,t) =g= n_chp(eh,c)*chp_data(c,'Min');
unit11(eh,c,d,t).. out_chph(eh,c,d,t) =l= n_chp(eh,c)*chp_data(c,'Max');
unit12(eh,c,d,t).. out_chph(eh,c,d,t) =g= n_chp(eh,c)*chp_data(c,'Min');
unit14(eh,c).. n_chp(eh,c) =l= chp_data(c,'MaxUnit');
unit15(eh,b).. n_b(eh,b) =l= b_data(b,'MaxUnit');

Model
    GICM / all /
;
Parameter
    r_obj(*,*)          'annual cost breakdown per hub and park, RM/y'
    r_elec(eh,d,t,*)
    r_heat(eh,d,t,*)
    r_b(eh,d,t,*)
    r_chp(eh,d,t,*)
    r_select(eh,*,*)
;
Set objcol 'park totals' / GridEnergy, NGcost, P2Pnet, MDcharge, StdbyCap, StdbyCharge, Retail, Eg_MWh, Eimp_MWh, Eexp_MWh, NG_MWh /;
*v2.1 [17]-[19] Stage 1: coalitions x {without CHP, with CHP} x heat-to-power scenarios; Stage 2: allocation
Sets
    cl      'coalition'                 / C1*C7 /
    hs      'heat-to-power scenario'    / Base 'EH1 2.0, EH2 1.5, EH3 1.0'
                                          SA   'EH1 1.5, EH2 2.0, EH3 1.0'
                                          SB   'EH1 2.5, EH2 1.5, EH3 1.0' /
    mo      'operating mode'            / noCHP 'without CHP, each facility alone (grid, boilers, ESS)', CHP 'with CHP (grid, boilers, CHP, ESS, P2P)' /
    clrun(cl)  'coalitions to run'
    hsrun(hs)  'scenarios to run'
;
Alias (cl,cl2), (eh,eh2);
Table cm(cl,eh) 'coalition membership'
        eh1  eh2  eh3
    C1   1
    C2        1
    C3             1
    C4   1    1
    C5   1         1
    C6        1    1
    C7   1    1    1
;
Table hpr(hs,eh) 'heat-to-power ratio of each hub'
         eh1  eh2  eh3
    Base 2.0  1.5  1.0
    SA   1.5  2.0  1.0
    SB   2.5  1.5  1.0
;
Parameter bmax(hs) 'v2.1 [22] maximum number of boilers of each type per hub' / Base 4, SA 4, SB 5 /;
$if not set cl $set cl ''
$if not set hs $set hs ''
$ifThen "%cl%" == ""
clrun(cl) = yes;
$else
clrun('%cl%') = yes;
$endIf
$ifThen "%hs%" == ""
hsrun(hs) = yes;
$else
hsrun('%hs%') = yes;
$endIf
Parameters
    De0(eh,d,t), Dh0(eh,d,t)    'demands from the Excel input'
    act(eh)                     'hub in the coalition being solved (1/0)'
    r_coal(hs,cl,mo,*)          'coalition results: TAC (RM/y), model status, gap'
    r_hub(hs,cl,mo,eh,*)        'hub results'
    r_des(hs,cl,mo,eh,*)        'design: number of units per hub'
    r_TS(hs,cl)                 'coalition cost saving TS = TAC(noCHP) - TAC(CHP), RM/y'
    Wf(hs,eh)                   'strategic weight, Eq. (2.14)'
    r_alloc(hs,*,*)             'allocation of the grand-coalition saving'
    r_core(hs,cl)               'core check: allocation to members - TS(C), >= 0 if stable'
;
De0(eh,d,t) = De(eh,d,t);  Dh0(eh,d,t) = Dh(eh,d,t);

loop(hsrun(hs),
  loop(clrun(cl),
    act(eh) = cm(cl,eh);
    b_data(b,'MaxUnit') = bmax(hs);
    De(eh,d,t) = De0(eh,d,t)*act(eh);
    Dh(eh,d,t) = Dh0(eh,d,t)*hpr(hs,eh)/hpr('Base',eh)*act(eh);
*   no exchange for hubs outside the coalition (and none for a single-hub coalition)
    Eexp.lo(eh,d,t) = 0;  Eexp.up(eh,d,t) = inf;  Eimp.lo(eh,d,t) = 0;  Eimp.up(eh,d,t) = inf;
    Eexp.fx(eh,d,t)$(act(eh) = 0 or sum(eh2, cm(cl,eh2)) = 1) = 0;
    Eimp.fx(eh,d,t)$(act(eh) = 0 or sum(eh2, cm(cl,eh2)) = 1) = 0;
    loop(mo,
      if(sameas(mo,'noCHP'),
        n_chp.fx(eh,c) = 0;
      else
        n_chp.lo(eh,c) = 0;  n_chp.up(eh,c) = chp_data(c,'MaxUnit');
      );
*     v2.1 [17] the TAC without CHP of a coalition is the sum of the stand-alone TAC without CHP of its
*     members (current practice: each facility alone, no CHP), so it is solved for C1..C3 only
      if(sameas(mo,'noCHP') and sum(eh2, cm(cl,eh2)) > 1,
        r_coal(hs,cl,mo,'TAC') = sum((cl2,eh)$(cm(cl,eh) and cm(cl2,eh) and sum(eh2, cm(cl2,eh2)) = 1),
                                     r_hub(hs,cl2,mo,eh,'TAC'));
      else
      solve GICM us mip min TAC;
      r_coal(hs,cl,mo,'TAC')       = sum(eh$act(eh), TAC_.l(eh));
      r_coal(hs,cl,mo,'ModelStat') = GICM.modelstat;
      r_coal(hs,cl,mo,'SolveStat') = GICM.solvestat;
      r_coal(hs,cl,mo,'Gap')       = abs(GICM.objval - GICM.objest)/max(1, abs(GICM.objval));
      r_coal(hs,cl,mo,'P2P_MWh')   = sum((eh,d,t)$act(eh), w(d)*Eimp.l(eh,d,t))/1000;
      r_hub(hs,cl,mo,eh,'TAC')$act(eh)  = TAC_.l(eh);
      r_hub(hs,cl,mo,eh,'ATIC')$act(eh) = CRF*TIC_.l(eh);
      r_hub(hs,cl,mo,eh,'TOM')$act(eh)  = TOM_.l(eh);
      r_hub(hs,cl,mo,eh,'TUC')$act(eh)  = TUC_.l(eh);
      r_hub(hs,cl,mo,eh,'TCC')$act(eh)  = TCC_.l(eh);
      r_hub(hs,cl,mo,eh,'Eg_MWh')$act(eh)   = sum((d,t), w(d)*Eg.l(eh,d,t))/1000;
      r_hub(hs,cl,mo,eh,'Eimp_MWh')$act(eh) = sum((d,t), w(d)*Eimp.l(eh,d,t))/1000;
      r_hub(hs,cl,mo,eh,'Eexp_MWh')$act(eh) = sum((d,t), w(d)*Eexp.l(eh,d,t))/1000;
      r_hub(hs,cl,mo,eh,'MD')$act(eh)       = MD.l(eh);
      r_hub(hs,cl,mo,eh,'NG_MWh')$act(eh)   = sum((d,t), w(d)*NG.l(eh,d,t))/1000;
      r_hub(hs,cl,mo,eh,'CO2_t')$act(eh)    = sum((d,t), w(d)*(Eg.l(eh,d,t)*fd('GridCO2Coe') + NG.l(eh,d,t)*fd('NGCO2Coe')))/1000;
      r_des(hs,cl,mo,eh,b)$act(eh)  = n_b.l(eh,b);
      r_des(hs,cl,mo,eh,c)$act(eh)  = n_chp.l(eh,c);
      r_des(hs,cl,mo,eh,'Bat')$act(eh) = Bat_on.l(eh);
      r_des(hs,cl,mo,eh,'TES')$act(eh) = TES_on.l(eh);
      abort$(GICM.modelstat <> 1) 'v2.1: a coalition was not solved to proven optimality', r_coal;
      );
*     hourly and hub reports for the Base grand coalition with CHP
      if(sameas(hs,'Base') and sameas(cl,'C7') and sameas(mo,'CHP'),
        r_obj('Park','ModelStat') = GICM.modelstat;
        r_obj('Park','TAC')       = TAC.l;
        r_obj('Park','TIC')       = TIC.l;
        r_obj('Park','ATIC')      = CRF*TIC.l;
        r_obj('Park','TOM')       = TOM.l;
        r_obj('Park','TUC')       = TUC.l;
        r_obj('Park','TCC')       = TCC.l;
        r_obj(eh,'TAC')           = TAC_.l(eh);
        r_obj(eh,'TIC')           = TIC_.l(eh);
        r_obj(eh,'ATIC')          = CRF*TIC_.l(eh);
        r_obj(eh,'TOM')           = TOM_.l(eh);
        r_obj(eh,'TUC')           = TUC_.l(eh);
        r_obj(eh,'TCC')           = TCC_.l(eh);
        r_obj(eh,'GridEnergy')    = sum((d,t), w(d)*TE(d,t)*Eg.l(eh,d,t));
        r_obj(eh,'NGcost')        = NGtariff.l(eh);
        r_obj(eh,'P2Pnet')        = sum((d,t), w(d)*TP2P(d,t)*(Eimp.l(eh,d,t) - Eexp.l(eh,d,t)));
        r_obj(eh,'MD')            = MD.l(eh);
        r_obj(eh,'MDcharge')      = MPY*MD.l(eh)*(grid('Cap') + grid('Net'));
        r_obj(eh,'StdbyCap')      = MCHP.l(eh);
        r_obj(eh,'StdbyCharge')   = MPY*MCHP.l(eh)*grid('Stdby');
        r_obj(eh,'Retail')        = MPY*grid('Retail');
        r_obj(eh,'Eg_MWh')        = sum((d,t), w(d)*Eg.l(eh,d,t))/1000;
        r_obj(eh,'Eimp_MWh')      = sum((d,t), w(d)*Eimp.l(eh,d,t))/1000;
        r_obj(eh,'Eexp_MWh')      = sum((d,t), w(d)*Eexp.l(eh,d,t))/1000;
        r_obj(eh,'NG_MWh')        = sum((d,t), w(d)*NG.l(eh,d,t))/1000;
        r_obj('Park',objcol)      = sum(eh, r_obj(eh,objcol));
        r_obj(eh,'CO2_t')         = sum((d,t), w(d)*(Eg.l(eh,d,t)*fd('GridCO2Coe') + NG.l(eh,d,t)*fd('NGCO2Coe')))/1000;
        r_obj('Park','CO2_t')     = sum(eh, r_obj(eh,'CO2_t'));

        r_elec(eh,d,t,'De')    = De(eh,d,t);
        r_elec(eh,d,t,'Eg')    = Eg.l(eh,d,t);
        r_elec(eh,d,t,'Ep1')   = Ep1.l(eh,d,t);
        r_elec(eh,d,t,'NG')    = NG.l(eh,d,t);
        r_elec(eh,d,t,'NG1')   = NG1.l(eh,d,t);
        r_elec(eh,d,t,'Ep2')   = Ep2.l(eh,d,t);
        r_elec(eh,d,t,'IEch')  = IEch.l(eh,d,t);
        r_elec(eh,d,t,'Ech')   = Ech.l(eh,d,t);
        r_elec(eh,d,t,'IEdch') = IEdch.l(eh,d,t);
        r_elec(eh,d,t,'Edch')  = Edch.l(eh,d,t);
        r_elec(eh,d,t,'IEimp') = IEimp.l(eh,d,t);
        r_elec(eh,d,t,'Eimp')  = Eimp.l(eh,d,t);
        r_elec(eh,d,t,'IEexp') = IEexp.l(eh,d,t);
        r_elec(eh,d,t,'Eexp')  = Eexp.l(eh,d,t);
        r_elec(eh,d,t,'SOCE')  = SOCE.l(eh,d,t);
        r_elec(eh,d,t,'TariffE')  = TE(d,t);
        r_elec(eh,d,t,'IPTariff') = TP2P(d,t);

        r_heat(eh,d,t,'Dh')    = Dh(eh,d,t);
        r_heat(eh,d,t,'NG')    = NG.l(eh,d,t);
        r_heat(eh,d,t,'NG1')   = NG1.l(eh,d,t);
        r_heat(eh,d,t,'Hp1')   = Hp1.l(eh,d,t);
        r_heat(eh,d,t,'NG2')   = NG2.l(eh,d,t);
        r_heat(eh,d,t,'Hp2')   = Hp2.l(eh,d,t);
        r_heat(eh,d,t,'IHch')  = IHch.l(eh,d,t);
        r_heat(eh,d,t,'Hch')   = Hch.l(eh,d,t);
        r_heat(eh,d,t,'IHdch') = IHdch.l(eh,d,t);
        r_heat(eh,d,t,'Hdch')  = Hdch.l(eh,d,t);
        r_heat(eh,d,t,'SOCH')  = SOCH.l(eh,d,t);

        r_b(eh,d,t,'NG2_b1')   = NG2_b.l(eh,'b1',d,t);
        r_b(eh,d,t,'NG2_b2')   = NG2_b.l(eh,'b2',d,t);
        r_b(eh,d,t,'NG2_b3')   = NG2_b.l(eh,'b3',d,t);
        r_b(eh,d,t,'out_b1')   = out_b.l(eh,'b1',d,t);
        r_b(eh,d,t,'out_b2')   = out_b.l(eh,'b2',d,t);
        r_b(eh,d,t,'out_b3')   = out_b.l(eh,'b3',d,t);

        r_chp(eh,d,t,'NG1_chp1')  = NG1_chp.l(eh,'c1',d,t);
        r_chp(eh,d,t,'out_chpe1') = out_chpe.l(eh,'c1',d,t);
        r_chp(eh,d,t,'out_chph1') = out_chph.l(eh,'c1',d,t);
        r_chp(eh,d,t,'NG1_chp2')  = NG1_chp.l(eh,'c2',d,t);
        r_chp(eh,d,t,'out_chpe2') = out_chpe.l(eh,'c2',d,t);
        r_chp(eh,d,t,'out_chph2') = out_chph.l(eh,'c2',d,t);
        r_chp(eh,d,t,'NG1_chp3')  = NG1_chp.l(eh,'c3',d,t);
        r_chp(eh,d,t,'out_chpe3') = out_chpe.l(eh,'c3',d,t);
        r_chp(eh,d,t,'out_chph3') = out_chph.l(eh,'c3',d,t);

        r_select(eh,b,'n')     = n_b.l(eh,b);
        r_select(eh,c,'n')     = n_chp.l(eh,c);
        r_select(eh,'Bat','n') = Bat_on.l(eh);
        r_select(eh,'TES','n') = TES_on.l(eh);
      );
    );
    r_TS(hs,cl) = r_coal(hs,cl,'noCHP','TAC') - r_coal(hs,cl,'CHP','TAC');
  );
);
De(eh,d,t) = De0(eh,d,t);  Dh(eh,d,t) = Dh0(eh,d,t);

Alias (hs,hs2);
*v2.1 [19] Stage 2: cooperative game (Maali, 2009), for scenarios with all coalitions solved
Set hsall(hs) 'scenarios with all coalitions solved';
hsall(hs) = yes$(sum(cl$r_coal(hs,cl,'CHP','TAC'), 1) = card(cl));
*Eq. (2.14): Wf = sum over coalitions C containing f of [TS(C) - TS(C without f)] / TS(grand coalition)
Wf(hs,eh) = 0;
loop((hsall(hs),cl,eh)$cm(cl,eh),
  Wf(hs,eh) = Wf(hs,eh) + r_TS(hs,cl)
            - sum(cl2$(sum(eh2, abs(cm(cl2,eh2) - cm(cl,eh2)$(not sameas(eh2,eh)))) = 0), r_TS(hs,cl2));
);
Wf(hsall,eh)$r_TS(hsall,'C7') = Wf(hsall,eh)/r_TS(hsall,'C7');
Parameters TSs(eh) 'stand-alone saving TS(f)', Wfs(eh) 'strategic weight', r_allocc(hs,*,*) 'allocation with core conditions';
Set hsN(hs) 'scenario being allocated';
Scalar TSN 'grand-coalition saving';
Positive Variable CSAll(eh) 'cost-saving allocation, RM/y';
Variable lam 'fairness index lambda';
Equations al1(eh) 'Eq. (2.16)', al2(eh) 'Eq. (2.17)', al3 'Eq. (2.18)';
al1(eh).. CSAll(eh) =g= lam*Wfs(eh);
al2(eh).. CSAll(eh) =g= TSs(eh);
al3..     sum(eh, CSAll(eh)) =e= TSN;
Equation al4(cl) 'v2.1 core condition of the two-facility coalitions (optional variant)';
al4(cl)$(sum(eh2, cm(cl,eh2)) = 2).. sum(eh$cm(cl,eh), CSAll(eh)) =g= sum(hsN, r_TS(hsN,cl));
Model ALLOC  'Eq. (2.15)-(2.18), as in the cooperative game Excel model' / al1, al2, al3 /
      ALLOCC 'Eq. (2.15)-(2.18) with the core conditions of C4..C6'        / al1, al2, al3, al4 /;
loop(hsall(hs),
  TSs(eh) = sum(cl$(cm(cl,eh) and sum(eh2, cm(cl,eh2)) = 1), r_TS(hs,cl));
  Wfs(eh) = Wf(hs,eh);  TSN = r_TS(hs,'C7');
  solve ALLOC us lp max lam;
  r_alloc(hs,eh,'HPR')   = hpr(hs,eh);
  r_alloc(hs,eh,'TSf')   = TSs(eh);
  r_alloc(hs,eh,'Wf')    = Wfs(eh);
  r_alloc(hs,eh,'CSAll') = CSAll.l(eh);
  r_alloc(hs,eh,'Pct')   = 100*CSAll.l(eh)/TSN;
  r_alloc(hs,'Park','TS')     = TSN;
  r_alloc(hs,'Park','lambda') = lam.l;
  r_alloc(hs,'Park','ModelStat') = ALLOC.modelstat;
  r_core(hs,cl) = sum(eh$cm(cl,eh), CSAll.l(eh)) - r_TS(hs,cl);
  hsN(hs2) = no;  hsN(hs) = yes;
  solve ALLOCC us lp max lam;
  r_allocc(hs,eh,'CSAll') = CSAll.l(eh);
  r_allocc(hs,eh,'Pct')   = 100*CSAll.l(eh)/TSN;
  r_allocc(hs,'Park','lambda')    = lam.l;
  r_allocc(hs,'Park','ModelStat') = ALLOCC.modelstat;
);
option r_coal:2:3:1, r_alloc:4:2:1, r_TS:2, Wf:6;
option r_allocc:4:2:1;
display r_coal, r_TS, Wf, r_alloc, r_core, r_allocc;
display r_obj, r_select;
*v2.1 coalition, allocation and sensitivity results added to the output
execute_unload "GICMresult1.gdx", r_obj, r_elec, r_heat, r_b, r_chp, r_select, r_coal, r_hub, r_des, r_TS, Wf, r_alloc, r_core, r_allocc;
$ifThen not set datainc
execute 'gdxxrw.exe i=GICMresult1.gdx o=GICMresult1.xlsx @GICM_output1.txt'
$endIf
