%clc; clear; close all;

%% =========================================================
% Generate disturbance profiles (self contained)
%% =========================================================

t_sim = 0:0.1:1000;

dist_large = 0.9 * ones(size(t_sim));
dist_large(t_sim >= 400) = 0.2;
ts_large = timeseries(dist_large, t_sim);

function ts_stair = create_staircase(step_pct, t_array)
    step_val = step_pct / 100;
    num_steps = 1 / step_val;
    time_per_step = 400 / num_steps;

    dist = zeros(size(t_array));

    for i = 1:length(t_array)
        t = t_array(i);
        if t < 400
            current_step = floor(t / time_per_step) + 1;
            dist(i) = min(1.0, current_step * step_val);
        elseif t < 800
            time_down = t - 400;
            current_step = num_steps - floor(time_down / time_per_step);
            dist(i) = max(0.0, current_step * step_val);
        else
            dist(i) = 0;
        end
    end

    ts_stair = timeseries(dist, t_array);
end

ts_5_pct  = create_staircase(5, t_sim);
ts_10_pct = create_staircase(10, t_sim);
ts_15_pct = create_staircase(15, t_sim);
ts_20_pct = create_staircase(20, t_sim);
ts_30_pct = create_staircase(30, t_sim);

%% =========================================================
% Evaluation
%% =========================================================

mdl = 'ProblemState_v4_RL_23_march';

profiles = { ...
    'ts_5_pct', ts_5_pct;
    'ts_10_pct', ts_10_pct;
    'ts_15_pct', ts_15_pct;
    'ts_20_pct', ts_20_pct;
    'ts_30_pct', ts_30_pct};

results = [];

for i = 1:size(profiles,1)

    name = profiles{i,1};
    profile = profiles{i,2};

    fprintf('\nRunning %s\n', name);

    % assign disturbance to model variable
    assignin('base','ts_30_pct',profile);

    simOut = sim(mdl);

    y_sig = simOut.logsout.get('Actual Response').Values;
    r_sig = simOut.logsout.get('Desired Response').Values;

    t = y_sig.Time;
    y = squeeze(y_sig.Data);
    r = squeeze(r_sig.Data);

    setpoint = r(1);

    dev = ((y - setpoint)/setpoint)*100;

    OS = max(dev);
    US = abs(min(dev));

    % requirement limits
    if contains(name,'5')
        band = 1; Ts_req = 3; OS_req = 15;
    elseif contains(name,'10') || contains(name,'15')
        band = 1; Ts_req = 5; OS_req = 20;
    else
        band = 1.75; Ts_req = 10; OS_req = 25;
    end

    idx = find(abs(dev) > band);
    if isempty(idx)
        Ts = 0;
    else
        Ts = t(idx(end));
    end

    SSE = abs((y(end)-setpoint)/setpoint)*100;

    results = [results; {name, OS, US, Ts, SSE}];

    figure('Color','w')
    plot(t,r,'LineWidth',2); hold on
    plot(t,y,'LineWidth',2)
    grid on
    legend('Desired','Actual')
    xlabel('Time (s)')
    ylabel('RPM')
    title(['Response - ' name])

    saveas(gcf,['response_' name '.png'])

    fprintf("Overshoot : %.2f (limit %.2f)\n",OS,OS_req)
    fprintf("Undershoot: %.2f (limit %.2f)\n",US,OS_req)
    fprintf("Settling  : %.2f (limit %.2f)\n",Ts,Ts_req)
    fprintf("SSE       : %.3f\n",SSE)

end

results_table = cell2table(results,...
'VariableNames',{'Profile','Overshoot_%','Undershoot_%','SettlingTime_s','SSE_%'});

disp(results_table)

writetable(results_table,'RL_Evaluation.csv')

disp('Evaluation complete')