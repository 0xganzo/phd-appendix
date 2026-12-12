$title Optimal Cogeneration Model (OCM)
$onText
Changelog:
20/11/2026
v2.0
1. RP4 electricity tariff (TNB, effective 1 Jul 2025 - 31 Dec 2027) included:
   Co-Generator, Non-Domestic Medium Voltage ToU.
   - Energy: peak 0.3132 RM/kWh, off-peak 0.2723 RM/kWh.
   - Peak window 14:00-22:00, Monday-Friday only (pt = t15*t22, assuming t1 = 00:00-01:00).
   - Capacity 30.19 + Network 66.87 RM/kW/month on peak-period MD (replaces E2 MD 37 RM/kW/month).
   - Standby 14.00 RM/kW/month on installed CHP capacity.
   - Retail charge RM 200/month.
2. Two representative day types: weekday (wd) and weekend/public holiday (we).
   Operating costs are weighted by DWD and DWE days (FinancialData sheet); unit sizing is shared.
3. Standby charge now based on total installed CHP capacity (previously max single-type CHP output).
4. CHP III (c3) added to the candidate set.
5. Bat_on and TES_on declared Binary; MD and MCHP declared Positive.
6. Monthly demand, standby and retail charges annualised with x12 directly (DOM removed).
7. All scenarios solved in one run:
   A  = grid + boilers only
   B  = A + CHP
   C  = B + battery + TES
   S1 = C, electricity energy tariff +25%
   S2 = C, natural gas tariff +25%
   S3 = C, social carbon cost +25%
8. Results reported as annual values (RM/y) per scenario.
9. ESS discharge binaries linked to Bat_on/TES_on (grid5, grid6), so no discharge flag is reported when storage is not installed.
10. Unused MINLP solver option removed.
11. Uses HiGHS instead of CPLEX for personal academic license use.
v3.0 (11/12/2026) - changes marked "*v3.0" in the code
12. [CHANGE] Transformers removed (set tr, Transformer sheet, n_tr, out_tr, Eg_tr, investment, O&M, equations
    eb7, unit1-unit3, unit13, result r_tr). Replaced by a fixed grid interface with efficiency GIeff = 0.98
    (Grid sheet): delivered electricity Ep1 = GIeff x Eg (eb2). No capacity limit and no cost. The energy
    charge, the MD (capacity + network charges) and the grid carbon cost are metered on the full import Eg.
13. [CHANGE] Demand columns: electricity De = Angizeh et al. (2020) Industrial-Pharmaceutical hours 1-24;
    heat Dh = frozen NORMINV series (previously the other way round). Cost data unchanged.
14. [CHANGE] Clean input file OCM_input_v3.xlsx with only the data read by the model and explicit GDXXRW
    ranges; optional include file for runs without GDXXRW: gams OCM_final_v3.gms --datainc=OCM_data_v3.inc
Input file: OCM_input_v3.xlsx
$offText
option mip = HiGHS;
option optcr = 0;
$onecho > OCM_input.txt
par=td rng=TimeData!a2:h26 rdim=1 cdim=1
par=fd rng=FinancialData!a2:i3 cdim=1
par=grid rng=Grid!a2:e3 cdim=1
par=b_data rng=Boiler!a2:g5 rdim=1 cdim=1
par=chp_data rng=CHP!a2:h5 rdim=1 cdim=1
$offecho
$onecho > OCM_output.txt
par=r_obj rng=Result_P!a1 rdim=1 cdim=1
par=r_select rng=Result_Selection!a1 rdim=1 cdim=1
par=r_elec rng=Result_E!a1 rdim=3 cdim=1
par=r_heat rng=Result_H!a1 rdim=3 cdim=1
par=r_b rng=Result_B!a1 rdim=4 cdim=1
par=r_chp rng=Result_CHP!a1 rdim=4 cdim=1
$offecho
Sets
    sc      'scenario'          / A, B, C, S1, S2, S3 /
    d       'day type'          / wd 'weekday', we 'weekend and public holiday' /
    t       '24h'               / t1*t24    /
    pt(t)   'RP4 peak 14-22h'   / t15*t22   /
    b       'boiler'            / b1*b3     /
    c       'chp'               / c1*c3     /
;
*v3.0 [14] data from include file (Linux runs) or from Excel via GDXXRW (Windows)
$ifThen set datainc
$include %datainc%
$else
Parameters
    td(t,*)                 'time data'
    fd(*)                   'financial data'
    b_data(b,*), chp_data(c,*) 'unit data'
    grid(*)                 'grid'
;
$call GDXXRW i=OCM_input_v3.xlsx o=OCM_input_v3.gdx trace=3 @OCM_input.txt
$if errorlevel 1 $abort 'GDXXRW failed to read OCM_input_v3.xlsx'
$gdxin OCM_input_v3.gdx
$load td fd grid b_data chp_data
$gdxin
$endIf
Scalar
*ESS
    SOCE_0
    SOCE_max    /600/
    SOCE_lim    /0.2/
    SOCE_ceff   /0.9/
    SOCE_dceff  /0.9/
    Bat_IC      /180000/
    SOCH_0
    SOCH_max    /800/
    SOCH_lim    /0.2/
    SOCH_ceff   /0.85/
    SOCH_dceff  /0.85/
    TES_IC      /100000/
    CRF                     'capital recovery factor'
    MPY                     'months per year'   /12/
    GCO2                    'grid carbon cost RM/kWh (scenario value)'
    NCO2                    'natural gas carbon cost RM/kWh (scenario value)'
;
Parameters
    w(d)        'days per year of each day type'
    De(d,t)     'electricity demand kW'
    Dh(d,t)     'heat demand kW'
    TE0(d,t)    'base electricity energy tariff RM/kWh'
    TE(d,t)     'electricity energy tariff RM/kWh (scenario value)'
    TNG0(t)     'base natural gas tariff RM/kWh'
    TNG(t)      'natural gas tariff RM/kWh (scenario value)'
    fE(sc)      'electricity tariff multiplier'   / A 1, B 1, C 1, S1 1.25, S2 1,    S3 1    /
    fNG(sc)     'natural gas tariff multiplier'   / A 1, B 1, C 1, S1 1,    S2 1.25, S3 1    /
    fCO2(sc)    'carbon cost multiplier'          / A 1, B 1, C 1, S1 1,    S2 1,    S3 1.25 /
    allowCHP(sc) / A 0, B 1, C 1, S1 1, S2 1, S3 1 /
    allowESS(sc) / A 0, B 0, C 1, S1 1, S2 1, S3 1 /
;
CRF=(fd('i')*power((1+fd('i')),fd('N')))/(power((1+fd('i')),fd('N'))-1);
w('wd') = fd('DWD');
w('we') = fd('DWE');
abort$(abs(sum(d, w(d)) - fd('AOD')) > 1e-6) 'DWD + DWE must equal AOD';
De('wd',t) = td(t,'De');       De('we',t) = td(t,'De_WE');
Dh('wd',t) = td(t,'Dh');       Dh('we',t) = td(t,'Dh_WE');
TE0('wd',t) = td(t,'TariffE'); TE0('we',t) = td(t,'TariffE_WE');
TNG0(t) = td(t,'TariffNG');
TE(d,t) = TE0(d,t); TNG(t) = TNG0(t);
GCO2 = fd('GridCO2'); NCO2 = fd('NGCO2');

Variable
    TAC                                 'objective, RM/y'
    TIC                                 'total investment cost, RM'
    TOM, TUC, TCC                       'annual O&M, utility and carbon cost, RM/y'
;
Positive Variable
    MD                                  'peak-period maximum demand, kW'
    MCHP                                'standby capacity, kW'
    Eg(d,t), NG(d,t), NG1(d,t), NG2(d,t), Ep1(d,t), Ep2(d,t), Hp1(d,t), Hp2(d,t) 'energy balance'
    SOCE(d,t), Ech(d,t), Edch(d,t), SOCH(d,t), Hch(d,t), Hdch(d,t) 'ESS balance'
    out_b(b,d,t), out_chpe(c,d,t), out_chph(c,d,t), NG2_b(d,t,b), NG1_chp(d,t,c) 'unit balance'
;
Integer Variable
    n_b(b), n_chp(c) 'number of unit'
;
Binary Variable
    Bat_on, TES_on                      'ESS investment'
    IEch(d,t), IEdch(d,t), IHch(d,t), IHdch(d,t) 'ESS decision'
;
*ESS bounds
SOCE_0=SOCE_lim*SOCE_Max;
SOCE.up(d,t)=SOCE_Max; SOCE.lo(d,t)=SOCE_lim*SOCE_Max; SOCE.fx(d,'t24')=SOCE_0;
Ech.up(d,t)=SOCE_lim*SOCE_Max;
Edch.up(d,t)=SOCE_lim*SOCE_Max;
SOCH_0=SOCH_lim*SOCH_Max;
SOCH.up(d,t)=SOCH_Max; SOCH.lo(d,t)=SOCH_lim*SOCH_Max; SOCH.fx(d,'t24')=SOCH_0;
Hch.up(d,t)=SOCH_lim*SOCH_Max;
Hdch.up(d,t)=SOCH_lim*SOCH_Max;

Equation
    obj1
    fin1, fin2, fin3, fin4
    grid1, grid2, grid3, grid4, grid5, grid6
    eb1, eb2, eb3, eb4, eb5, eb6, eb8, eb9, eb10
    ess1, ess2, ess3, ess4, ess5, ess6, ess7, ess8
    unit4, unit5, unit6, unit7, unit8, unit9, unit10, unit11, unit12, unit14, unit15
;
*objective function (RM/y)
obj1.. TAC =e= CRF*TIC + TOM + TUC + TCC;
*financial
*v3.0 [12] no transformer investment or O&M (fixed grid interface, no cost)
fin1.. TIC =e= sum(b, b_data(b,'IC')*n_b(b)) + sum(c, chp_data(c,'IC')*n_chp(c)) + Bat_IC*Bat_on + TES_IC*TES_on;
fin2.. TOM =e= sum(d, w(d)*( sum((b,t), b_data(b,'OMC')*out_b(b,d,t)) + sum((c,t), chp_data(c,'OMC')*(out_chpe(c,d,t)+out_chph(c,d,t))) ));
*RP4: energy charge + (capacity + network) on peak MD + standby on CHP capacity + retail
fin3.. TUC =e= sum((d,t), w(d)*(TE(d,t)*Eg(d,t) + TNG(t)*NG(d,t)))
             + MPY*( MD*(grid('Cap') + grid('Net')) + MCHP*grid('Stdby') + grid('Retail') );
fin4.. TCC =e= sum((d,t), w(d)*(Eg(d,t)*GCO2 + NG(d,t)*NCO2));
*grid
grid1(pt).. MD =g= Eg('wd',pt);
grid2.. MCHP =e= sum(c, n_chp(c)*chp_data(c,'Max'));
grid3(d,t).. Bat_on =g= IEch(d,t);
grid4(d,t).. TES_on =g= IHch(d,t);
grid5(d,t).. Bat_on =g= IEdch(d,t);
grid6(d,t).. TES_on =g= IHdch(d,t);
*energy balance
eb1(d,t).. De(d,t) + Ech(d,t) =e= Edch(d,t) + Ep1(d,t) + Ep2(d,t);
*v3.0 [12] fixed grid interface: delivered electricity = GIeff x grid import
eb2(d,t).. Ep1(d,t) =e= grid('GIeff')*Eg(d,t);
eb3(d,t).. sum(c, out_chpe(c,d,t)) =e= Ep2(d,t);
eb4(d,t).. Dh(d,t) + Hch(d,t) =e= Hdch(d,t) + Hp1(d,t) + Hp2(d,t);
eb5(d,t).. sum(b, out_b(b,d,t)) =e= Hp2(d,t);
eb6(d,t).. sum(c, out_chph(c,d,t)) =e= Hp1(d,t);
eb8(d,t).. NG(d,t) =e= NG1(d,t) + NG2(d,t);
eb9(d,t).. NG2(d,t) =e= sum(b, NG2_b(d,t,b));
eb10(d,t).. NG1(d,t) =e= sum(c, NG1_chp(d,t,c));
*ESS operation (each day type cycles back to its starting SOC)
ess1(d,t).. SOCE(d,t) =e= SOCE_0$(ord(t)=1) + SOCE(d,t-1)$(ord(t)>1) + Ech(d,t)*SOCE_ceff - Edch(d,t)/SOCE_dceff;
ess2(d,t).. Edch(d,t) =l= SOCE_lim*SOCE_max*IEdch(d,t);
ess3(d,t).. Ech(d,t) =l= SOCE_lim*SOCE_max*IEch(d,t);
ess4(d,t).. IEch(d,t) + IEdch(d,t) =l= 1;
ess5(d,t).. SOCH(d,t) =e= SOCH_0$(ord(t)=1) + SOCH(d,t-1)$(ord(t)>1) + Hch(d,t)*SOCH_ceff - Hdch(d,t)/SOCH_dceff;
ess6(d,t).. Hdch(d,t) =l= SOCH_lim*SOCH_max*IHdch(d,t);
ess7(d,t).. Hch(d,t) =l= SOCH_lim*SOCH_max*IHch(d,t);
ess8(d,t).. IHch(d,t) + IHdch(d,t) =l= 1;
*Unit
unit4(b,d,t).. out_b(b,d,t) =e= b_data(b,'Heff')*NG2_b(d,t,b);
unit5(b,d,t).. out_b(b,d,t) =l= n_b(b)*b_data(b,'Max');
unit6(b,d,t).. out_b(b,d,t) =g= n_b(b)*b_data(b,'Min');
unit7(c,d,t).. out_chpe(c,d,t) =e= chp_data(c,'Eeff')*NG1_chp(d,t,c);
unit8(c,d,t).. out_chph(c,d,t) =e= chp_data(c,'Heff')*NG1_chp(d,t,c);
unit9(c,d,t).. out_chpe(c,d,t) =l= n_chp(c)*chp_data(c,'Max');
unit10(c,d,t).. out_chpe(c,d,t) =g= n_chp(c)*chp_data(c,'Min');
unit11(c,d,t).. out_chph(c,d,t) =l= n_chp(c)*chp_data(c,'Max');
unit12(c,d,t).. out_chph(c,d,t) =g= n_chp(c)*chp_data(c,'Min');
unit14(c).. n_chp(c) =l= chp_data(c,'maxunit');
unit15(b).. n_b(b) =l= b_data(b,'maxunit');
Model
    OCM / all /
;
*display td, fd, grid, b_data, chp_data

Parameter
    r_obj(sc,*)             'annual cost breakdown, RM/y'
    r_select(sc,*)          'selected units'
    r_elec(sc,d,t,*)
    r_heat(sc,d,t,*)
    r_b(sc,d,t,b,*)
    r_chp(sc,d,t,c,*)
;
loop(sc,
*   scenario prices
    TE(d,t) = TE0(d,t)*fE(sc);
    TNG(t)  = TNG0(t)*fNG(sc);
    GCO2    = fd('GridCO2')*fCO2(sc);
    NCO2    = fd('NGCO2')*fCO2(sc);
*   scenario technology switches (reset, then fix)
    n_chp.lo(c) = 0; n_chp.up(c) = chp_data(c,'maxunit');
    Bat_on.lo = 0; Bat_on.up = 1;
    TES_on.lo = 0; TES_on.up = 1;
    if(allowCHP(sc) = 0, n_chp.fx(c) = 0;);
    if(allowESS(sc) = 0, Bat_on.fx = 0; TES_on.fx = 0;);

    solve OCM us mip min TAC;

    r_obj(sc,'ModelStat') = OCM.modelstat;
    r_obj(sc,'TAC')  = TAC.l;
    r_obj(sc,'TIC')  = TIC.l;
    r_obj(sc,'ATIC') = CRF*TIC.l;
    r_obj(sc,'TOM')  = TOM.l;
    r_obj(sc,'TUC')  = TUC.l;
    r_obj(sc,'TCC')  = TCC.l;
    r_obj(sc,'MD')   = MD.l;
    r_obj(sc,'MDcharge')   = MPY*MD.l*(grid('Cap') + grid('Net'));
    r_obj(sc,'StdbyCap')   = MCHP.l;
    r_obj(sc,'StdbyCharge')= MPY*MCHP.l*grid('Stdby');
    r_obj(sc,'Retail')     = MPY*grid('Retail');
    r_obj(sc,'CO2_t')      = sum((d,t), w(d)*(Eg.l(d,t)*fd('GridCO2Coe') + NG.l(d,t)*fd('NGCO2Coe')))/1000;

    r_select(sc,b)  = n_b.l(b);
    r_select(sc,c)  = n_chp.l(c);
    r_select(sc,'Bat') = Bat_on.l;
    r_select(sc,'TES') = TES_on.l;

    r_elec(sc,d,t,'De')    = De(d,t);
    r_elec(sc,d,t,'Eg')    = Eg.l(d,t);
    r_elec(sc,d,t,'Ep1')   = Ep1.l(d,t);
    r_elec(sc,d,t,'Ep2')   = Ep2.l(d,t);
    r_elec(sc,d,t,'IEch')  = IEch.l(d,t);
    r_elec(sc,d,t,'Ech')   = Ech.l(d,t);
    r_elec(sc,d,t,'IEdch') = IEdch.l(d,t);
    r_elec(sc,d,t,'Edch')  = Edch.l(d,t);
    r_elec(sc,d,t,'SOCE')  = SOCE.l(d,t);
    r_elec(sc,d,t,'TariffE') = TE(d,t);

    r_heat(sc,d,t,'Dh')    = Dh(d,t);
    r_heat(sc,d,t,'NG')    = NG.l(d,t);
    r_heat(sc,d,t,'NG1')   = NG1.l(d,t);
    r_heat(sc,d,t,'NG2')   = NG2.l(d,t);
    r_heat(sc,d,t,'Hp1')   = Hp1.l(d,t);
    r_heat(sc,d,t,'Hp2')   = Hp2.l(d,t);
    r_heat(sc,d,t,'IHch')  = IHch.l(d,t);
    r_heat(sc,d,t,'Hch')   = Hch.l(d,t);
    r_heat(sc,d,t,'IHdch') = IHdch.l(d,t);
    r_heat(sc,d,t,'Hdch')  = Hdch.l(d,t);
    r_heat(sc,d,t,'SOCH')  = SOCH.l(d,t);

    r_b(sc,d,t,b,'NG2_b')     = NG2_b.l(d,t,b);
    r_b(sc,d,t,b,'out_b')     = out_b.l(b,d,t);
    r_chp(sc,d,t,c,'NG1_chp') = NG1_chp.l(d,t,c);
    r_chp(sc,d,t,c,'out_chpe')= out_chpe.l(c,d,t);
    r_chp(sc,d,t,c,'out_chph')= out_chph.l(c,d,t);
);

display r_obj, r_select;
execute_unload "OCMv3.0result.gdx", r_obj, r_select, r_elec, r_heat, r_b, r_chp;
$ifThen not set datainc
execute 'gdxxrw.exe i=OCMv3.0result.gdx o=OCMv3.0result.xlsx @OCM_output.txt'
$endIf
