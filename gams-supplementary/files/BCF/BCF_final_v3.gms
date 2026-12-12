$title Blockchain-enabled Cogeneration Framework (BCF): GICM grand coalition with a Stableswap liquidity pool
$onText
Changelog:
Origin: the original BCF model ("OCM with Stableswap invariant AMM", OCMTable.xlsx, CPLEX, one 24 h day,
former E2 tariff). From v2.1 the BCF is built on the finalised GICM (GICM_final.gms v2.1), so that the BCF
and the GICM use the same data, tariff, day types and unit model; only the settlement of the exchanges differs.
v2.1 (03/12/2026) - changes marked "*v2.1 [n]" in the code
1. [CHANGE] Base model = GICM_final.gms v2.1 (RP4 tariff per hub, weekday/weekend day types weighted by
   DWD/DWE days, MD metered on grid import only, standby on installed CHP capacity, retail charge, ESS
   cycling per day type, HiGHS, optcr = 0). Input file GICMTable_RP4.xlsx (same GDXXRW ranges), or
   --datainc=data.inc for runs without GDXXRW. Solved for the Base grand coalition C7 with CHP
   (EH1 2.0, EH2 1.5, EH3 1.0), the optimal coalition of the GICM.
2. [FIX] Pool balance (Eq. 4.35). The original solp1 added the grid supply of the hubs, Eg(t) = sum Eg_(eh,t),
   to the pool balance, although the same Eg_ was already delivered to the hubs through their grid connection
   (unit1 of v2.1) and paid at the TNB tariff (fin5). The grid energy was therefore counted twice: once in the hub
   energy balance and once as ElecTokens that the hubs could buy again from the pool. Grid supply is a
   bilateral TNB supply to each hub and is not traded through the pool, so Eg is removed from the pool
   balance: SOLP(d,t) = SOLP(d,t-1) + Teff*sum(eh, Eexp) - sum(eh, Eimp).
3. [FIX] Pool imports are no longer included in the MD of a hub (original grid2: MD >= Eimp_). MD is
   metered on TNB grid import only, as in the GICM (P2P exchange not metered by TNB).
4. [NEW] Inter-park efficiency Teff (0.95) applied to the pool exchange as in the GICM: one ElecToken is
   minted for each kWh delivered (Teff*Eexp), so the seller bears the loss.
5. [CHANGE v2.2] Carry-over pool (main case, as in the original BCF): the ElecTokens are a virtual ledger, so tokens
   deposited in one hour can be withdrawn in a later hour of the same day. SOLP(d,t) carries over the 24 h within
   minSOLP..maxSOLP, starts at the balanced point SOLP0 = D/2 and is fixed back to D/2 at t24 of each day type
   (SOLP.fx(d,'t24') = SOLP0, as SOLPE.fx('t24') = SOLPE_0 in the original). The net exchange of a day is therefore
   zero in tokens (Teff*sum Eexp = sum Eimp over the day), no surplus is sold to the Single Buyer and the pool
   account of item 7 is zero. The physical delivery is handled by the shared inter-park network/grid connection.
6. [CHANGE] Pegged price LPTariff = RP4 average of the peak and off-peak energy rates,
   (0.3132 + 0.2723)/2 = RM 0.29275/kWh (previously RM 0.287/kWh, AveTariff/AveTariffSale of the E2 data).
   One price is used for buying and selling (no spread).
7. [v2.1, hourly sensitivity only] Pool account: with --balance=hourly the day may end above D/2; the surplus Esb(d) is sold
   to the Single Buyer at the SMP (NEDA price taker, 2025 average RM 0.2030/kWh) and the pool account
   (LPTariff - SMP)*Esb is part of the coalition TAC. Zero in the carry-over main case.
8. [CHANGE] Pool limits from the data instead of the LiquidityPool sheet: minSOLP and maxSOLP are the
   minimum and maximum hourly aggregate electricity demand of the coalition over both day types, and
   D = minSOLP + maxSOLP (equilibrium supply), so SOLP0 = D/2 is the balanced point of the bonding curve.
9. [NEW] Post-processing of the bonding curves (Table 4.13): for the hourly ElecToken balance x, the
   MyrToken balance y of the Stableswap invariant (A = 25, Eq. 4.34, solved in closed form), of the CPMM
   (x*y = (D/2)^2) and of the CSMM (x + y = D). The original Table 4.13 Stableswap column was D - x (linear).
10. [NEW] Option --pool=open: pool limits 0 <= SOLP <= D (no stable-region limits), used to show the
   corner equilibrium of a constant-price (CSMM-like) pool. Default --pool=stable.
11. [CHANGE] Gas fees of the smart contracts are not in the TAC (reported separately, Table 4.12).
12. [CHANGE] HiGHS, optcr = 0, reslim = 1e6 (original: CPLEX, default gap).
13. Results per hub and park (RM/y), hourly results per day type, pool results r_lp, summary r_bcf.
14. [v2.1 -> switch in v2.2] Hourly balance of the pool exchange, --balance=hourly (default --balance=carry): in each hour the
   coalition can buy from the pool at most the electricity delivered to it in that hour,
   Teff*sum(Eexp) - sum(Eimp) >= 0; SOLP at t24 is free and Esb(d) = SOLP(d,'t24') - D/2 is sold at the SMP.
   Reported as a sensitivity only (no carry-over of tokens between hours).
v2.2 (03/12/2026): item 5 and 14 above; --netting replaced by --balance; the pool account is only active with --balance=hourly.
v3.0 (11/12/2026) - changes marked "*v3.0 [n]" in the code
15. [CHANGE] Transformers removed (set tr, Transformer sheet, n_tr, out_tr, Eg_tr, investment, O&M, equations
    eb7, unit1-unit3, unit13, tr entries of r_select), as in GICM_final_v3.gms. Fixed grid interface with
    efficiency GIeff = 0.98 (Grid sheet): Ep1 = GIeff x Eg (eb2); no capacity limit, no cost; energy charge,
    MD and grid carbon metered on the full import Eg. Inter-park efficiency Teff = 0.95 unchanged.
16. [CHANGE] Same input data as GICM_final_v3.gms (heat demand = the user's frozen Excel values, EH1 scaled
    by 2.0/2.5 for the Base case). Clean input file BCF_input_v3.xlsx; include file for runs without
    GDXXRW: --datainc=BCF_data_v3.inc. SMP is read from the Grid sheet (grid('SMP') = 0.2030 RM/kWh, 2025
    average SMP, Energy Commission Performance Booklet 2025, p. 7).
17. [NEW] Main case --balance=tnb (default): carry-over token ledger (item 5) plus explicit TNB balancing of
    the park in every hour (lp7): Teff*sum(eh, Eexp) + GIeff*EbI = sum(eh, Eimp) + EbX.
    EbI = balancing import of the park from TNB (metered kWh; GIeff x EbI delivered), EbX = export of the
    park surplus to the Single Buyer at the SMP. One park-level TNB account: energy charge TE x EbI,
    capacity + network charges on its own peak-window MD (MDb >= EbI(wd, t15..t22), lp8), retail charge
    RM 200/month, grid carbon on EbI (fin12); export credit SMP x EbX (fin11). BALE (fin11) is added to the
    TUC and BALC (fin12) to the TCC of the coalition. Because the ledger closes at D/2 every day,
    sum_t EbX = GIeff x sum_t EbI over each day type. For the individual-rationality check, the balancing
    cost BAL = BALE + BALC is allocated to the hubs in proportion to their annual pool withdrawals
    (sum w x Eimp), reported as r_obj(eh,'BALalloc') and r_obj(eh,'TACincBAL').
18. [LABEL] --balance=carry: carry-over ledger without physical balancing (v2.2 main case). Relaxed
    settlement: lower bound on the TAC of --balance=tnb (upper bound on the saving); comparison only.
    --balance=hourly (item 14) is unchanged and remains the hourly-balance sensitivity.
19. [NEW] Unknown --balance values abort. Result files: r_bcf adds the flags TNB and GIeff, EbI/EbX/MDb and
    the cost terms of the TNB account (BAL_energy, BAL_SMPcredit, BAL_MD, BAL_retail, BAL_carbon, BAL) and a
    check SimultIX_kWh (simultaneous import and export, expected 0); r_lp adds EbI and EbX per hour.
Input file: BCF_input_v3.xlsx
$offText
option mip = HiGHS;
option optcr = 0;
option reslim = 1e6;
$onecho > BCF_input1.txt
par=td rng=TimeData!a2:d74 rdim=2 cdim=1
par=tdwe rng=TimeData_WE!a2:d74 rdim=2 cdim=1
par=fd rng=FinancialData!a2:i3 cdim=1
par=grid rng=Grid!a2:g3 cdim=1
par=tariff rng=Tariff!a2:d26 rdim=1 cdim=1
par=b_data rng=Boiler!a2:g5 rdim=1 cdim=1
par=chp_data rng=CHP!a2:h5 rdim=1 cdim=1
par=ees_data rng=EES!a2:f4 rdim=1 cdim=1
$offecho
$onecho > BCF_output1.txt
par=r_obj rng=Result_P!a1 rdim=1 cdim=1
par=r_bcf rng=Result_BCF!a1 rdim=1
par=r_lp rng=Result_LP!a1 rdim=2 cdim=1
par=r_elec rng=Result_E!a1 rdim=3 cdim=1
par=r_heat rng=Result_H!a1 rdim=3 cdim=1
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
$call GDXXRW i=BCF_input_v3.xlsx o=BCF_input_v3.gdx trace=3 @BCF_input1.txt
$if errorlevel 1 $abort 'GDXXRW failed to read BCF_input_v3.xlsx'
$gdxin BCF_input_v3.gdx
$load td tdwe fd grid tariff b_data chp_data ees_data
$gdxin
;
$endIf
$if not set pool $set pool stable
*v3.0 [17] main case: carry-over ledger + explicit TNB balancing (--balance=tnb)
$if not set balance $set balance tnb

Scalar
    SOCE_0, SOCH_0          'initial state of EES'
    CRF                     'capital recovery factor'
    MPY                     'months per year'   /12/
*v2.1 [6] RP4 average energy rate; v3.0 [16] average SMP 2025 from the Grid sheet; Stableswap amplification
    LPTariff                'pegged price of ElecToken, RM/kWh'
    SMP                     'export price to the Single Buyer (2025 average SMP), RM/kWh'
    Aamp                    'amplification coefficient A'                                    /25/
    minSOLP, maxSOLP, Dpool 'pool limits and equilibrium supply D, tokens (kWh)'
    SOLP0                   'balanced point D/2'
    hourly                  'v2.2 1 = hourly balance sensitivity (--balance=hourly), 0 = carry-over of tokens within the day' /0/
    tnb                     'v3.0 [17] 1 = carry-over ledger + TNB balancing of the park (--balance=tnb, main case)' /0/
;
Parameters
    w(d)            'days per year of each day type'
    De(eh,d,t)      'electricity demand kW'
    Dh(eh,d,t)      'heat demand kW'
    TE(d,t)         'grid electricity energy tariff RM/kWh'
    TNG(t)          'natural gas tariff RM/kWh'
;
CRF=(fd('i')*power((1+fd('i')),fd('N')))/(power((1+fd('i')),fd('N'))-1);
w('wd') = fd('DWD');
w('we') = fd('DWE');
abort$(abs(sum(d, w(d)) - fd('AOD')) > 1e-6) 'DWD + DWE must equal AOD';
De(eh,'wd',t) = td(eh,t,'De');  De(eh,'we',t) = tdwe(eh,t,'De_WE');
Dh(eh,'wd',t) = td(eh,t,'Dh');  Dh(eh,'we',t) = tdwe(eh,t,'Dh_WE');
TE('wd',t)   = tariff(t,'TariffE');   TE('we',t)   = tariff(t,'TariffE_WE');
TNG(t)       = tariff(t,'TariffNG');
SMP          = grid('SMP');
abort$(SMP <= 0) 'Grid: SMP missing or zero';
abort$(grid('GIeff') <= 0 or grid('GIeff') > 1) 'Grid: GIeff missing or out of range';
*v2.1 [6] peg = RP4 average of the weekday peak and off-peak energy rates
LPTariff = (smax(t, TE('wd',t)) + smin(t, TE('wd',t)))/2;
*v2.1 [8] pool limits from the aggregate hourly electricity demand of the coalition
minSOLP = smin((d,t), sum(eh, De(eh,d,t)));
maxSOLP = smax((d,t), sum(eh, De(eh,d,t)));
Dpool   = minSOLP + maxSOLP;
SOLP0   = Dpool/2;
*v2.1 [1] four boilers of each type per hub, as in the GICM Base case
b_data(b,'MaxUnit') = 4;
$ifThen "%balance%" == "hourly"
hourly = 1;
$elseIf "%balance%" == "tnb"
tnb = 1;
$elseIf "%balance%" == "carry"
hourly = 0;
$else
$abort 'v3.0: --balance must be tnb (default), carry or hourly'
$endIf
abort$(sum((eh,t), De(eh,'we',t)) = 0) 'TimeData: weekend demand column De_WE missing or empty';

Variable
    TAC                                                                     'objective, RM/y'
    TIC_(eh), TIC, TOM_(eh), TOM, TUC_(eh), TUC, TCC_(eh), TCC, TAC_(eh)    'financial'
    Etariff(eh), NGtariff(eh)                                               'grid'
    POOL                                                                    'v2.1 [7] net cost of the pool account, RM/y'
    BALE                                                                    'v3.0 [17] TNB balancing account: energy, MD and retail charges less SMP credit, RM/y'
    BALC                                                                    'v3.0 [17] TNB balancing account: carbon cost of the balancing import, RM/y'
;
Positive Variable
    MD(eh)          'peak-period maximum demand, kW'
    MCHP(eh)        'standby capacity, kW'
    Eg(eh,d,t), NG(eh,d,t), NG1(eh,d,t), NG2(eh,d,t), Ep1(eh,d,t), Ep2(eh,d,t), Hp1(eh,d,t), Hp2(eh,d,t)                                'energy balance'
    SOCE(eh,d,t), Ech(eh,d,t), Edch(eh,d,t), SOCH(eh,d,t), Hch(eh,d,t), Hdch(eh,d,t)                                                    'ESS balance'
    Eexp(eh,d,t), Eimp(eh,d,t)                                                                                                          'sold to / bought from the pool'
    SOLP(d,t)       'ElecToken balance of the pool (state of liquidity pool), tokens = kWh'
    Esb(d)          'v2.1 [5] net export of the day sold to the Single Buyer at reset, kWh/d'
    EbI(d,t)        'v3.0 [17] TNB balancing import of the park (metered), kWh'
    EbX(d,t)        'v3.0 [17] export of the park surplus to the Single Buyer at the SMP, kWh'
    MDb             'v3.0 [17] peak-period maximum demand of the park balancing account, kW'
    out_b(eh,b,d,t), out_chpe(eh,c,d,t), out_chph(eh,c,d,t), NG2_b(eh,b,d,t), NG1_chp(eh,c,d,t)   'unit balance'
;
Integer Variable
    n_b(eh,b), n_chp(eh,c)                                                  'number of unit'
;
Binary Variable
    Bat_on(eh), TES_on(eh)                                                  'ESS investment'
    IEch(eh,d,t), IEdch(eh,d,t), IHch(eh,d,t), IHdch(eh,d,t)                'ESS decision'
    IEexp(eh,d,t), IEimp(eh,d,t)                                            'pool trading decision'
;

*ESS bounds (end-of-day SOC fixed after .up/.lo, as in GICM v2.1 [15])
SOCE_0=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;SOCE.up(eh,d,t)=ees_data('Bat','Max')
;SOCE.lo(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;Ech.up(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;Edch.up(eh,d,t)=ees_data('Bat','LimitRatio')*ees_data('Bat','Max')
;SOCE.fx(eh,d,'t24')=SOCE_0
;SOCH_0=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;SOCH.up(eh,d,t)=ees_data('TES','Max')
;SOCH.lo(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;Hch.up(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;Hdch.up(eh,d,t)=ees_data('TES','LimitRatio')*ees_data('TES','Max')
;SOCH.fx(eh,d,'t24')=SOCH_0
;
*v2.1 [8] [10] pool limits (Eq. 4.36): stable region of the bonding curve, or 0..D (open pool)
$ifThen "%pool%" == "open"
SOLP.lo(d,t) = 0;        SOLP.up(d,t) = Dpool;
$else
SOLP.lo(d,t) = minSOLP;  SOLP.up(d,t) = maxSOLP;
$endIf
*v2.2 carry-over: the pool returns to the balanced point at the end of each day type (original SOLPE.fx('t24') = SOLPE_0)
if(not hourly, SOLP.fx(d,'t24') = SOLP0; Esb.fx(d) = 0);
*v3.0 [17] TNB balancing only in the main case
if(not tnb, EbI.fx(d,t) = 0; EbX.fx(d,t) = 0; MDb.fx = 0);

Equation
    obj1
    fin1, fin2, fin3, fin4, fin5, fin6, fin7, fin8, fin9, fin10, fin11, fin12
    grid1, grid2, grid3, grid4, grid5, grid6, grid7, grid8
    eb1, eb2, eb3, eb4, eb5, eb6, eb8, eb9, eb10
    ess1, ess2, ess3, ess4, ess5, ess6, ess7, ess8
    lp1, lp2, lp3, lp4, lp5, lp6, lp7, lp8
    unit4, unit5, unit6, unit7, unit8, unit9, unit10, unit11, unit12, unit14, unit15
;
obj1.. TAC =e= CRF*TIC + TOM + TUC + TCC;
*v3.0 [15] no transformer investment or O&M (fixed grid interface, no cost)
fin1(eh).. TIC_(eh) =e= sum(b, b_data(b,'IC')*n_b(eh,b)) + sum(c, chp_data(c,'IC')*n_chp(eh,c)) + ees_data('Bat','IC')*Bat_on(eh) + ees_data('TES','IC')*TES_on(eh);
fin2.. TIC =e= sum(eh, TIC_(eh));
fin3(eh).. TOM_(eh) =e= sum(d, w(d)*( sum((b,t), b_data(b,'OMC')*out_b(eh,b,d,t)) + sum((c,t), chp_data(c,'OMC')*(out_chpe(eh,c,d,t)+out_chph(eh,c,d,t))) ));
fin4.. TOM =e= sum(eh, TOM_(eh));
*v2.1 [4] [6] Eq. (4.37): pool trades settled at the pegged price; the seller is paid for the delivered kWh
fin5(eh).. TUC_(eh) =e= Etariff(eh) + NGtariff(eh) + sum((d,t), w(d)*LPTariff*(Eimp(eh,d,t) - grid('Teff')*Eexp(eh,d,t)));
*v2.1 [7] pool account (hourly sensitivity only; zero in the carry-over case)
fin10.. POOL =e= hourly*sum(d, w(d)*(LPTariff - SMP)*Esb(d));
*v3.0 [17] TNB balancing account of the park (zero unless --balance=tnb)
fin11.. BALE =e= tnb*( sum((d,t), w(d)*(TE(d,t)*EbI(d,t) - SMP*EbX(d,t)))
                     + MPY*( MDb*(grid('Cap') + grid('Net')) + grid('Retail') ) );
fin12.. BALC =e= tnb*sum((d,t), w(d)*EbI(d,t)*fd('GridCO2'));
fin6.. TUC =e= sum(eh, TUC_(eh)) + POOL + BALE;
fin7(eh).. TCC_(eh) =e= sum((d,t), w(d)*(Eg(eh,d,t)*fd('GridCO2') + NG(eh,d,t)*fd('NGCO2')));
fin8.. TCC =e= sum(eh, TCC_(eh)) + BALC;
fin9(eh).. TAC_(eh) =e= CRF*TIC_(eh) + TOM_(eh) + TUC_(eh) + TCC_(eh);
*grid (RP4, per hub); v2.1 [3] MD on TNB grid import only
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
*v3.0 [15] fixed grid interface: delivered electricity = GIeff x grid import
eb2(eh,d,t).. Ep1(eh,d,t) =e= grid('GIeff')*Eg(eh,d,t);
eb3(eh,d,t).. sum(c, out_chpe(eh,c,d,t)) =e= Ep2(eh,d,t);
eb4(eh,d,t).. Dh(eh,d,t) + Hch(eh,d,t) =e= Hdch(eh,d,t) + Hp1(eh,d,t) + Hp2(eh,d,t);
eb5(eh,d,t).. sum(b, out_b(eh,b,d,t)) =e= Hp2(eh,d,t);
eb6(eh,d,t).. sum(c, out_chph(eh,c,d,t)) =e= Hp1(eh,d,t);
eb8(eh,d,t).. NG(eh,d,t) =e= NG1(eh,d,t) + NG2(eh,d,t);
eb9(eh,d,t).. NG1(eh,d,t) =e= sum(c, NG1_chp(eh,c,d,t));
eb10(eh,d,t).. NG2(eh,d,t) =e= sum(b, NG2_b(eh,b,d,t));
*EES operation
ess1(eh,d,t).. SOCE(eh,d,t) =e= SOCE_0$(ord(t)=1) + SOCE(eh,d,t-1)$(ord(t)>1) + Ech(eh,d,t)*ees_data('Bat','ceff') - Edch(eh,d,t)/ees_data('Bat','dceff');
ess2(eh,d,t).. Edch(eh,d,t) =l= ees_data('Bat','LimitRatio')*ees_data('Bat','Max')*IEdch(eh,d,t);
ess3(eh,d,t).. Ech(eh,d,t) =l= ees_data('Bat','LimitRatio')*ees_data('Bat','Max')*IEch(eh,d,t);
ess4(eh,d,t).. IEch(eh,d,t) + IEdch(eh,d,t) =l= 1;
ess5(eh,d,t).. SOCH(eh,d,t) =e= SOCH_0$(ord(t)=1) + SOCH(eh,d,t-1)$(ord(t)>1) + Hch(eh,d,t)*ees_data('TES','ceff') - Hdch(eh,d,t)/ees_data('TES','dceff');
ess6(eh,d,t).. Hdch(eh,d,t) =l= ees_data('TES','LimitRatio')*ees_data('TES','Max')*IHdch(eh,d,t);
ess7(eh,d,t).. Hch(eh,d,t) =l= ees_data('TES','LimitRatio')*ees_data('TES','Max')*IHch(eh,d,t);
ess8(eh,d,t).. IHch(eh,d,t) + IHdch(eh,d,t) =l= 1;
*v2.1 [2] [4] [5] v2.2 liquidity pool, Eq. (4.35); limits Eq. (4.36) as bounds on SOLP; SOLP(t24) = D/2 (carry-over)
lp1(d,t).. SOLP(d,t) =e= SOLP0$(ord(t)=1) + SOLP(d,t-1)$(ord(t)>1) + sum(eh, grid('Teff')*Eexp(eh,d,t)) - sum(eh, Eimp(eh,d,t));
lp2(d).. Esb(d) =e= SOLP(d,'t24') - SOLP0;
lp3(eh,d,t).. Eexp(eh,d,t) =l= 1000000*IEexp(eh,d,t);
lp4(eh,d,t).. Eimp(eh,d,t) =l= 1000000*IEimp(eh,d,t);
lp5(eh,d,t).. IEimp(eh,d,t) + IEexp(eh,d,t) =l= 1;
*v2.1 [14] hourly sensitivity (--balance=hourly): in every hour the electricity bought from the pool cannot exceed the
*electricity delivered to it; the hourly surplus is credited at the daily reset (sold to the SB at the SMP)
lp6(d,t)$hourly.. sum(eh, grid('Teff')*Eexp(eh,d,t)) - sum(eh, Eimp(eh,d,t)) =g= 0;
*v3.0 [17] main case (--balance=tnb): physical balance of the exchange in every hour, closed by the TNB account
lp7(d,t)$tnb.. sum(eh, grid('Teff')*Eexp(eh,d,t)) + grid('GIeff')*EbI(d,t) =e= sum(eh, Eimp(eh,d,t)) + EbX(d,t);
lp8(pt)$tnb..  MDb =g= EbI('wd',pt);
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

Model BCF / all /;
solve BCF us mip min TAC;
abort$(BCF.modelstat <> 1) 'v2.1: the BCF was not solved to proven optimality';

Parameter
    r_obj(*,*)          'annual cost breakdown per hub and park, RM/y'
    r_bcf(*)            'BCF summary'
    r_lp(d,t,*)         'pool results per hour'
    r_elec(eh,d,t,*), r_heat(eh,d,t,*), r_select(eh,*,*)
    xS, aq, bq          'v2.1 [9] closed-form Stableswap balance'
    EimpTot             'v3.0 [17] annual pool withdrawals of the park, kWh/y'
;
Set objcol 'park totals' / GridEnergy, NGcost, Pool, MDcharge, StdbyCap, StdbyCharge, Retail, Eg_MWh, Eimp_MWh, Eexp_MWh, NG_MWh /;
r_bcf('ModelStat') = BCF.modelstat;  r_bcf('SolveStat') = BCF.solvestat;
r_bcf('Gap') = abs(BCF.objval - BCF.objest)/max(1, abs(BCF.objval));
r_bcf('TAC') = TAC.l;  r_bcf('ATIC') = CRF*TIC.l;  r_bcf('TIC') = TIC.l;  r_bcf('TOM') = TOM.l;  r_bcf('TUC') = TUC.l;  r_bcf('TCC') = TCC.l;
r_bcf('PoolAccount') = POOL.l;
r_bcf('Hourly') = hourly;  r_bcf('TNB') = tnb;  r_bcf('GIeff') = grid('GIeff');  r_bcf('LPTariff') = LPTariff;  r_bcf('SMP') = SMP;  r_bcf('A') = Aamp;
r_bcf('minSOLP') = minSOLP;  r_bcf('maxSOLP') = maxSOLP;  r_bcf('D') = Dpool;  r_bcf('SOLP0') = SOLP0;
r_bcf('Esb_wd') = Esb.l('wd');  r_bcf('Esb_we') = Esb.l('we');
r_bcf('Esb_MWh') = sum(d, w(d)*Esb.l(d))/1000;
r_bcf('SMPrevenue') = sum(d, w(d)*SMP*Esb.l(d));
*v3.0 [17] TNB balancing account of the park
r_bcf('EbI_MWh')     = sum((d,t), w(d)*EbI.l(d,t))/1000;
r_bcf('EbX_MWh')     = sum((d,t), w(d)*EbX.l(d,t))/1000;
r_bcf('MDb')         = MDb.l;
r_bcf('BAL_energy')  = sum((d,t), w(d)*TE(d,t)*EbI.l(d,t));
r_bcf('BAL_SMPcredit') = sum((d,t), w(d)*SMP*EbX.l(d,t));
r_bcf('BAL_MD')      = tnb*MPY*MDb.l*(grid('Cap') + grid('Net'));
r_bcf('BAL_retail')  = tnb*MPY*grid('Retail');
r_bcf('BAL_carbon')  = BALC.l;
r_bcf('BALE')        = BALE.l;
r_bcf('BAL')         = BALE.l + BALC.l;
r_bcf('EbI_CO2_t')   = sum((d,t), w(d)*EbI.l(d,t)*fd('GridCO2Coe'))/1000;
r_bcf('SimultIX_kWh') = sum((d,t), min(EbI.l(d,t), EbX.l(d,t)));
r_bcf('Eimp_MWh') = sum((eh,d,t), w(d)*Eimp.l(eh,d,t))/1000;
r_bcf('Eexp_MWh') = sum((eh,d,t), w(d)*Eexp.l(eh,d,t))/1000;
r_bcf('Trades_wd') = sum((eh,t), IEexp.l(eh,'wd',t)$(Eexp.l(eh,'wd',t) > 1e-6) + IEimp.l(eh,'wd',t)$(Eimp.l(eh,'wd',t) > 1e-6));
r_bcf('Trades_we') = sum((eh,t), IEexp.l(eh,'we',t)$(Eexp.l(eh,'we',t) > 1e-6) + IEimp.l(eh,'we',t)$(Eimp.l(eh,'we',t) > 1e-6));
r_bcf('Trades_y') = fd('DWD')*r_bcf('Trades_wd') + fd('DWE')*r_bcf('Trades_we');

r_obj(eh,'TAC') = TAC_.l(eh);  r_obj(eh,'TIC') = TIC_.l(eh);  r_obj(eh,'ATIC') = CRF*TIC_.l(eh);
r_obj(eh,'TOM') = TOM_.l(eh);  r_obj(eh,'TUC') = TUC_.l(eh);  r_obj(eh,'TCC') = TCC_.l(eh);
r_obj(eh,'GridEnergy')  = sum((d,t), w(d)*TE(d,t)*Eg.l(eh,d,t));
r_obj(eh,'NGcost')      = NGtariff.l(eh);
r_obj(eh,'Pool')        = sum((d,t), w(d)*LPTariff*(Eimp.l(eh,d,t) - grid('Teff')*Eexp.l(eh,d,t)));
r_obj(eh,'MD')          = MD.l(eh);
r_obj(eh,'MDcharge')    = MPY*MD.l(eh)*(grid('Cap') + grid('Net'));
r_obj(eh,'StdbyCap')    = MCHP.l(eh);
r_obj(eh,'StdbyCharge') = MPY*MCHP.l(eh)*grid('Stdby');
r_obj(eh,'Retail')      = MPY*grid('Retail');
r_obj(eh,'Eg_MWh')      = sum((d,t), w(d)*Eg.l(eh,d,t))/1000;
r_obj(eh,'Eimp_MWh')    = sum((d,t), w(d)*Eimp.l(eh,d,t))/1000;
r_obj(eh,'Eexp_MWh')    = sum((d,t), w(d)*Eexp.l(eh,d,t))/1000;
r_obj(eh,'NG_MWh')      = sum((d,t), w(d)*NG.l(eh,d,t))/1000;
r_obj(eh,'CO2_t')       = sum((d,t), w(d)*(Eg.l(eh,d,t)*fd('GridCO2Coe') + NG.l(eh,d,t)*fd('NGCO2Coe')))/1000;
r_obj('Park',objcol)    = sum(eh, r_obj(eh,objcol));
r_obj('Park','CO2_t')   = sum(eh, r_obj(eh,'CO2_t')) + r_bcf('EbI_CO2_t');
r_obj('Park','PoolAccount') = POOL.l;
*v3.0 [17] balancing cost allocated to the hubs in proportion to their annual pool withdrawals
EimpTot = sum((eh,d,t), w(d)*Eimp.l(eh,d,t));
r_obj(eh,'Eimp_share')$EimpTot = sum((d,t), w(d)*Eimp.l(eh,d,t))/EimpTot;
r_obj(eh,'BALalloc')  = r_obj(eh,'Eimp_share')*(BALE.l + BALC.l);
r_obj(eh,'TACincBAL') = TAC_.l(eh) + r_obj(eh,'BALalloc');
r_bcf('BAL_unallocated')$(EimpTot = 0) = BALE.l + BALC.l;
r_obj('Park','BAL')     = BALE.l + BALC.l;
r_obj('Park','EbI_MWh') = r_bcf('EbI_MWh');
r_obj('Park','EbX_MWh') = r_bcf('EbX_MWh');
r_obj('Park','MDb')     = MDb.l;
r_obj('Park','TAC') = TAC.l;

*v2.1 [9] pool balances under the three bonding curves for the optimised flows (Table 4.13)
r_lp(d,t,'Eexp')  = sum(eh, Eexp.l(eh,d,t));
r_lp(d,t,'Eimp')  = sum(eh, Eimp.l(eh,d,t));
r_lp(d,t,'Net')   = sum(eh, grid('Teff')*Eexp.l(eh,d,t)) - sum(eh, Eimp.l(eh,d,t));
r_lp(d,t,'SOLP')  = SOLP.l(d,t);
r_lp(d,t,'EbI')   = EbI.l(d,t);
r_lp(d,t,'EbX')   = EbX.l(d,t);
r_lp(d,t,'y_CSMM') = Dpool - SOLP.l(d,t);
r_lp(d,t,"y_CPMM")$(SOLP.l(d,t) > 1e-6) = sqr(SOLP0)/SOLP.l(d,t);
* Stableswap (n = 2): 4A(x+y) + D = 4AD + D^3/(4xy)  <=>  16A x y^2 + (16A x^2 + 4D x - 16A D x) y - D^3 = 0
loop((d,t),
  xS = SOLP.l(d,t);
  if(xS > 1e-6,
    aq = 16*Aamp*xS;  bq = 16*Aamp*sqr(xS) + 4*Dpool*xS - 16*Aamp*Dpool*xS;
    r_lp(d,t,'y_Stableswap') = (-bq + sqrt(sqr(bq) + 4*aq*power(Dpool,3)))/(2*aq);
  );
);

r_elec(eh,d,t,'De')   = De(eh,d,t);     r_elec(eh,d,t,'Eg')   = Eg.l(eh,d,t);   r_elec(eh,d,t,'Ep1')  = Ep1.l(eh,d,t);   r_elec(eh,d,t,'Ep2')  = Ep2.l(eh,d,t);
r_elec(eh,d,t,'Ech')  = Ech.l(eh,d,t);  r_elec(eh,d,t,'Edch') = Edch.l(eh,d,t);
r_elec(eh,d,t,'Eimp') = Eimp.l(eh,d,t); r_elec(eh,d,t,'Eexp') = Eexp.l(eh,d,t); r_elec(eh,d,t,'SOCE') = SOCE.l(eh,d,t);
r_elec(eh,d,t,'TariffE') = TE(d,t);
r_heat(eh,d,t,'Dh')   = Dh(eh,d,t);     r_heat(eh,d,t,'Hp1')  = Hp1.l(eh,d,t);  r_heat(eh,d,t,'Hp2')  = Hp2.l(eh,d,t);
r_heat(eh,d,t,'Hch')  = Hch.l(eh,d,t);  r_heat(eh,d,t,'Hdch') = Hdch.l(eh,d,t); r_heat(eh,d,t,'SOCH') = SOCH.l(eh,d,t);
r_select(eh,b,'n') = n_b.l(eh,b);  r_select(eh,c,'n') = n_chp.l(eh,c);
r_select(eh,'Bat','n') = Bat_on.l(eh);  r_select(eh,'TES','n') = TES_on.l(eh);

option r_bcf:4, r_obj:2:1:1, r_lp:2:2:1;
display r_bcf, r_obj, r_lp, r_select;
execute_unload "BCFresult1.gdx", r_bcf, r_obj, r_lp, r_elec, r_heat, r_select;
$ifThen not set datainc
execute 'gdxxrw.exe i=BCFresult1.gdx o=BCFresult1.xlsx @BCF_output1.txt'
$endIf
