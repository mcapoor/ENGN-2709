
define_constants;   % import matpower constants
   
added_gen_mw = 500;
added_gen_cost = 38; % $/MWh

plot_all = false; % plots a map of the system and line loads for each bus site
curtail_load = true; % true to enable load curtailment with demand and PV curtailment with irradiance factor
 
casefile = 'case39';
mpc_base = loadcase(casefile);

if strcmp(casefile, 'case39')
    mpc_base.gencost = [
        2 0 0 2 100 0 % 30 - hydro
        2 0 0 2 141 0 % 31 - nuclear
        2 0 0 2 141 0 % 32 - nuclear
        2 0 0 2 71  0 % 33 - fossil
        2 0 0 2 71  0 % 34 - fossil
        2 0 0 2 141 0 % 35 - nuclear
        2 0 0 2 71  0 % 36 - fossil
        2 0 0 2 141 0 % 37 - nuclear
        2 0 0 2 141 0 % 38 - nuclear
        2 0 0 2 80  0 % 39 - grid interconnect
    ];

    newgencost = [2 0 0 2 added_gen_cost 0 ]; 
    %newgencost = [2 0 0 3 0.01 0.3 0.2]; % case39 original uniform cost
else
    newgencost = [2 0 0 3 0 added_gen_cost 0]; % added for compatibility with casefiles with 3 cost components
end


annual_demand_curve = [ % months x hours from NREL Cambium 2022 Fig. 2
    0.97 0.92 0.88 0.86 0.86 0.86 0.89 0.95 1.02 1.06 1.06 1.05 1.04 1.03 1.01 1.00 0.99 0.99 1.02 1.08 1.11 1.10 1.07 1.03;
    0.94 0.89 0.86 0.84 0.83 0.84 0.86 0.92 0.99 1.03 1.03 1.03 1.02 1.01 1.00 0.98 0.97 0.97 0.99 1.03 1.07 1.07 1.04 1.00;
    0.87 0.81 0.77 0.75 0.74 0.75 0.78 0.84 0.90 0.93 0.94 0.96 0.97 0.97 0.97 0.97 0.97 0.97 0.97 0.98 1.00 1.01 0.99 0.94;
    0.85 0.79 0.75 0.73 0.72 0.72 0.75 0.80 0.85 0.88 0.91 0.93 0.95 0.96 0.97 0.97 0.98 0.98 0.98 0.98 0.97 0.98 0.97 0.92;
    0.93 0.85 0.80 0.77 0.75 0.75 0.77 0.82 0.87 0.92 0.97 1.02 1.06 1.09 1.11 1.13 1.15 1.16 1.16 1.14 1.11 1.10 1.08 1.02;
    1.03 0.95 0.89 0.85 0.82 0.81 0.83 0.86 0.91 0.98 1.05 1.11 1.17 1.22 1.25 1.28 1.30 1.31 1.31 1.29 1.25 1.22 1.18 1.13;
    1.16 1.07 1.00 0.95 0.92 0.91 0.92 0.94 0.99 1.06 1.15 1.23 1.30 1.36 1.41 1.44 1.46 1.47 1.47 1.44 1.40 1.36 1.32 1.25;
    1.10 1.01 0.95 0.90 0.88 0.87 0.89 0.93 0.97 1.03 1.10 1.17 1.24 1.29 1.34 1.38 1.40 1.41 1.41 1.38 1.34 1.30 1.26 1.19;
    0.96 0.89 0.84 0.80 0.78 0.78 0.81 0.85 0.90 0.94 0.99 1.04 1.09 1.13 1.16 1.19 1.20 1.21 1.21 1.19 1.17 1.15 1.11 1.03;
    0.85 0.79 0.76 0.73 0.72 0.73 0.76 0.82 0.87 0.90 0.93 0.95 0.97 0.98 0.99 1.00 1.00 1.00 1.00 1.01 1.03 1.02 0.98 0.92;
    0.89 0.84 0.79 0.79 0.78 0.79 0.81 0.87 0.93 0.96 0.97 0.97 0.96 0.96 0.95 0.94 0.94 0.94 0.97 1.02 1.04 1.02 0.99 0.95;
    0.96 0.90 0.86 0.83 0.82 0.83 0.85 0.90 0.96 1.00 1.01 1.02 1.01 1.00 0.99 0.98 0.98 0.98 1.02 1.09 1.10 1.09 1.07 1.02
];

irradiance = [
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.10 0.53 0.71 0.82 0.89 0.83 0.79 0.71 0.57 0.25 0.00 0.00 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.01 0.23 0.47 0.51 0.62 0.68 0.65 0.68 0.65 0.56 0.37 0.09 0.00 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.19 0.51 0.71 0.81 0.81 0.75 0.68 0.66 0.66 0.57 0.48 0.29 0.01 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.07 0.37 0.53 0.65 0.65 0.67 0.65 0.64 0.66 0.64 0.58 0.47 0.33 0.09 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.02 0.25 0.47 0.59 0.66 0.73 0.75 0.76 0.76 0.76 0.74 0.62 0.54 0.44 0.21 0.01 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.05 0.33 0.58 0.69 0.75 0.79 0.79 0.76 0.75 0.69 0.61 0.58 0.48 0.41 0.30 0.05 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.03 0.37 0.67 0.75 0.88 0.96 0.98 0.96 0.89 0.95 0.94 0.90 0.76 0.67 0.39 0.06 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.12 0.40 0.56 0.66 0.72 0.80 0.81 0.86 0.86 0.84 0.80 0.73 0.56 0.21 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.03 0.31 0.42 0.59 0.51 0.56 0.53 0.59 0.55 0.50 0.41 0.38 0.23 0.02 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.15 0.38 0.44 0.60 0.58 0.60 0.64 0.58 0.59 0.63 0.44 0.04 0.00 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.02 0.27 0.52 0.62 0.61 0.55 0.56 0.44 0.46 0.43 0.14 0.00 0.00 0.00 0.00 0.00 0.00 ;
    0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.00 0.15 0.59 0.83 0.95 1.00 0.90 0.84 0.68 0.49 0.10 0.00 0.00 0.00 0.00 0.00 0.00 
 ];

%%% IEEE case39 baseline
base_pf = runopf(mpc_base);
base_pf_cost = base_pf.f;

fprintf('Original case39 OPF cost = %.2f\n', base_pf_cost)

summary = struct();

r = runopf(mpc_base);

Sf = sqrt(r.branch(:, PF).^2 + r.branch(:, QF).^2);
loading = Sf ./ r.branch(:, RATE_A);
idx_over = loading >= 0.9;

bus_idx = 1;
if curtail_load 
        summary(bus_idx).bus = 0;
        summary(bus_idx).success_ratio = 0;
        summary(bus_idx).avg_dispatch =0;
        summary(bus_idx).avg_lmp = 0;
        summary(bus_idx).total_profit = 0;
        summary(bus_idx).avg_max_load = 0;
else 
    summary(bus_idx).bus = 0;
    summary(bus_idx).success = r.success;
    summary(bus_idx).cost = r.f;
    summary(bus_idx).cost_change = r.f - base_pf_cost;
    summary(bus_idx).new_gen_dispatch = 0;
    
    summary(bus_idx).added_gen_profit = 0;
    summary(bus_idx).added_gen_lmp = 0;
    
    summary(bus_idx).total_losses = sum(r.branch(:,PF)) - sum(r.bus(:,PD));
    summary(bus_idx).n_overloaded = nnz(idx_over);
    summary(bus_idx).max_loading = max(loading);
end

T_over = table( ...
    r.branch(idx_over, F_BUS), ...
    r.branch(idx_over, T_BUS), ...
    Sf(idx_over), ...
    r.branch(idx_over, RATE_A), ...
    loading(idx_over), ...
    'VariableNames', {'From','To','Flow','Limit','Loading'} ...
    );

branch_events(bus_idx).bus = 0;
branch_events(bus_idx).table = T_over;

dispatch_profiles = struct();

function plot_case(opf_results_struct, bus_number) 
    % Helper function to plot map of casefile with branches annoted by
    % capacity utilization
    define_constants;
    figure;
    
    f = opf_results_struct.branch(:, F_BUS);
    t = opf_results_struct.branch(:, T_BUS);
    
    G = graph(f, t);
    
    Sf = sqrt(opf_results_struct.branch(:, PF).^2 + ...
        opf_results_struct.branch(:, QF).^2);
    loading = Sf ./ opf_results_struct.branch(:, RATE_A);
    
    p = plot(G);
    
    p.LineWidth = 1 + 5*loading;
    p.EdgeCData = loading;
    
    colormap(jet);
    clim([0 1.5]);
    colorbar;
    
    hold on;
 
    x = p.XData;
    y = p.YData;

    bus_ids = opf_results_struct.bus(:, BUS_I);
    gen_buses = unique(opf_results_struct.gen(:, GEN_BUS));

    [~, gen_idx] = ismember(gen_buses, bus_ids);

    % remove invalid matches
    gen_idx(gen_idx == 0 | gen_idx == bus_number) = [];

    scatter(x(gen_idx), y(gen_idx), 60, 'black', 'filled');

    if bus_number ~= 0
        [~, idx] = ismember(bus_number, bus_ids);
        highlight(p, idx, 'NodeColor', 'r', 'MarkerSize', 8);

        title(sprintf('Branch load %% with added generation at bus %d', bus_number));
    else
        title('Branch load % for IEEE case39');
    end

    hold off;
end

plot_case(r, 0)

%%% RUN ADDED GENERATION SIMS
for bus = 1:size(mpc_base.bus, 1)
    fprintf('Adding generation at bus %d\n', bus);

    mpc = mpc_base;

    newgen = [
        bus ...          % bus
        0 ...          % Pg
        0 ...          % Qg
        999 ...        % Qmax
        -999 ...       % Qmin
        1.0 ...        % Vg
        100 ...        % mBase
        1 ...          % status
        added_gen_mw ... % Pmax
        0 ...          % Pmin
        0 ...          %Pc1
        0 ...          %Pc2
        0 ...          % Qc1min
        0 ...          % Qc1max
        0 ...          % Qc2min
        0 ...          % Qc2max
        0 ...          % ramp_agc
        0 ...           % ramp_10
        0 ...           % ramp_30
        0 ...           % ramp_q
        0 ...           % apf
        ];

    mpc.gen = [mpc.gen; newgen];
    gen_idx = size(mpc.gen, 1);

    mpc.gencost = [mpc.gencost; newgencost];

    bus_idx = bus + 1;

    if curtail_load
        total_profit = 0; 
        lmp_sum = 0;
        num_success = 0;
        max_load_sum = 0;
        total_dispatch = 0;
        for month = 1:size(annual_demand_curve, 1)
            for hour = 1:size(annual_demand_curve, 2)
                mpc.bus = mpc_base.bus;
                mpc = scale_load(annual_demand_curve(month, hour), mpc);

                chgtab = [
                    1 1 CT_TGEN gen_idx PMAX CT_REL irradiance(month, hour)
                ];
                %mpc = apply_changes(1, mpc, chgtab);

                r = runopf(mpc, mpoption('verbose', 0, 'out.all', 0));

                total_profit = total_profit + (r.bus(bus, LAM_P) - margcost(newgencost, r.gen(end, PG))) * r.gen(end, PG);
                lmp_sum = lmp_sum + r.bus(bus, LAM_P); 
                num_success = num_success + r.success;
                total_dispatch = total_dispatch + r.gen(end, PG);

                Sf = sqrt(r.branch(:, PF).^2 + r.branch(:, QF).^2);
                loading = Sf ./ r.branch(:, RATE_A);
                max_load_sum = max_load_sum + max(loading); 
            end
        end  
         timesteps = size(annual_demand_curve, 1) * size(annual_demand_curve, 2);
        summary(bus_idx).bus = bus;
        summary(bus_idx).success_ratio = num_success / timesteps;
        summary(bus_idx).avg_dispatch = total_dispatch / timesteps;
        summary(bus_idx).avg_lmp = lmp_sum / timesteps;
        summary(bus_idx).total_profit = total_profit;
        summary(bus_idx).avg_max_load = max_load_sum / timesteps;
    else 

        r = runopf(mpc, mpoption('verbose', 0, 'out.all', 0));
        fprintf('Dispatch at bus %d (MW): %.2f\n', [bus, r.gen(end, PG)]);

        Sf = sqrt(r.branch(:, PF).^2 + r.branch(:, QF).^2);
        loading = Sf ./ r.branch(:, RATE_A);
        idx_over = loading >= 0.9;

        summary(bus_idx).bus = bus;
        summary(bus_idx).success = r.success;
        summary(bus_idx).cost = r.f;
        summary(bus_idx).cost_change = r.f - base_pf_cost;
        summary(bus_idx).new_gen_dispatch = r.gen(end, PG);

        summary(bus_idx).added_gen_lmp = r.bus(bus, LAM_P);
        summary(bus_idx).added_gen_profit = (r.bus(bus, LAM_P) - margcost(newgencost, r.gen(end, PG))) * r.gen(end, PG);

        summary(bus_idx).total_losses = sum(r.branch(:,PF)) - sum(r.bus(:,PD));

        summary(bus_idx).n_overloaded = nnz(idx_over);
        summary(bus_idx).max_loading = max(loading);

        T_over = table( ...
            r.branch(idx_over, F_BUS), ...
            r.branch(idx_over, T_BUS), ...
            Sf(idx_over), ...
            r.branch(idx_over, RATE_A), ...
            loading(idx_over), ...
            'VariableNames', {'From','To','Flow','Limit','Loading'} ...
            );

        branch_events(bus_idx).bus = bus;
        branch_events(bus_idx).table = T_over;
    end
end

if curtail_load
  
        T = struct2table(summary);
        T = T(2:end, :);

        %%% Bus profit vs congestion plot
        x = T.total_profit;
        y = T.avg_max_load;

        figure;
        hold on;
        scatter(x, y, 'filled', 'blue');
        for i = 1:height(T)
            text(x(i), y(i), sprintf('%d', T.bus(i)), ...
                'VerticalAlignment','bottom', ...
                'HorizontalAlignment','right');
        end

        xlabel('Added generator total profit ($)');
        ylabel('Yearly average of hourly highest line usage (%)');
        title('Generator profit vs Congestion');
        grid on;
        hold off;

        writetable(T, 'opf_curtailed_bus_scan.csv');
        fprintf('Wrote results to file opf_bus_scan.csv\n')
         
else 
        T = struct2table(summary);

   
        %%% Dispatch vs congestion plot %%%
        feas = T(T.success == 1, :);
        feas = feas(2:end, :);

        x = feas.cost_change;
        y = feas.max_loading;

        figure;
        hold on;
        scatter(x, y, 'filled', 'blue');
        for i = 1:height(feas)
            text(x(i), y(i), sprintf('%d', feas.bus(i)), ...
                'VerticalAlignment','bottom', ...
                'HorizontalAlignment','right');
        end
        yline(T.max_loading(1), '--r', 'Baseline max loading');

        xlabel('Change in total dispatch cost from baseline ($)');
        ylabel('Max line loading (%)');
        title('Total Dispatch Cost vs Congestion');
        grid on;
        hold off;

        %%% Bus profit vs congestion plot
        feas = T(T.success == 1, :);
        feas = feas(2:end, :);

        x = feas.added_gen_profit;
        y = feas.max_loading;

        figure;
        hold on;
        scatter(x, y, 'filled', 'blue');
        yline(T.max_loading(1), '--r', 'Baseline max loading');
        for i = 1:height(feas)
            text(x(i), y(i), sprintf('%d', feas.bus(i)), ...
                'VerticalAlignment','bottom', ...
                'HorizontalAlignment','right');
        end

        xlabel('Added generator profit ($)');
        ylabel('Max line loading (%)');
        title('Generator profit vs Congestion');
        grid on;
        hold off;

        writetable(T, 'opf_bus_scan.csv');
        fprintf('Wrote results to file opf_bus_scan.csv\n')
end