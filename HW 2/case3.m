function mpc = case3
%   MATPOWER
%% MATPOWER Case Format : Version 2
mpc.version = '2';

%%-----  Power Flow Data  -----%%
%% system MVA base
line_voltage = 115;
mpc.baseMVA = 100;

zbase = line_voltage^2/mpc.baseMVA;

Vmax = mpc.baseMVA * 1.1;
Vmin =  mpc.baseMVA * 0.9;


%% bus data
%	bus_i	type Pd	Qd	Gs	Bs	area	Vm	Va	baseKV	zone	Vmax	Vmin
mpc.bus = [
	1	2	50    0	  0	  0	  1	  1	  0  line_voltage	1	Vmax   Vmin;
    2   3   60    0   0   0   1   1   0  line_voltage  1   Vmax   Vmin;
    3   2   300   0   0   0   1   1   0  line_voltage  1   Vmax   Vmin;
];

%% generator data
%	bus	Pg	Qg	Qmax	Qmin	Vg	mBase	status	Pmax	Pmin	Pc1	Pc2	Qc1min	Qc1max	Qc2min	Qc2max	ramp_agc	ramp_10	ramp_30	ramp_q	apf
mpc.gen = [
	1	0 0  100 -100  1  100 1  140    0  0  0	0	0	0	0	0	0	0	0	0;
    1   0 0  100 -100  1  100 1  285	0  0  0	0	0	0	0	0	0	0	0	0; 
    2   0 0  100 -100  1  100 1  90	    0  0  0	0	0	0	0	0	0	0	0	0; 
    3   0 0  100 -100  1  100 1  85	    0  0  0	0	0	0	0	0	0	0	0	0; 
];

%% branch data
x1 = 0.2/zbase;
x2 = 0.2/zbase;
x3 = 0.1/zbase;
r = 0.1;

%	fbus	tbus	r	x	b	rateA	rateB	rateC	ratio	angle	status	angmin	angmax
mpc.branch = [
 	1	2	r*x1	x1	0   250	250	250	0	0	1	-360	360;
    1	3   r*x2	x2	0   250	250	250	0	0	1	-360	360;
 	2   3   r*x3	x3	0   250	250	250	0	0	1	-360	360;
 ];

%% generator cost data
% 1 startup shutdown n x1 y1 ... xn yn
% 2 startup shutdown n c(n-1) ... c0
mpc.gencost = [
    2 0 0 2 7.5 0;
    2 0 0 2 6 0;
    2 0 0 2 14 0;
    2 0 0 2 10 0;
];