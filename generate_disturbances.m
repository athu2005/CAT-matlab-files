% --- Disturbance Profile Generator ---
t_sim = 0:0.1:1000; % Simulation time: 0 to 1000 seconds

% 1. The Final Evaluation "Large Step" Profile
dist_large = 0.9 * ones(size(t_sim));
dist_large(t_sim >= 400) = 0.2;
ts_large = timeseries(dist_large, t_sim);

% 2. Function to create Staircase (Shed) Profiles
function ts_stair = create_staircase(step_pct, t_array)
    step_val = step_pct / 100;
    num_steps = 1 / step_val;
    time_per_step = 400 / num_steps; % Reaches peak at t=400s
    
    dist = zeros(size(t_array));
    
    for i = 1:length(t_array)
        t = t_array(i);
        if t < 400
            % Stepping up
            current_step = floor(t / time_per_step) + 1;
            dist(i) = min(1.0, current_step * step_val);
        elseif t < 800
            % Stepping down
            time_down = t - 400;
            current_step = num_steps - floor(time_down / time_per_step);
            dist(i) = max(0.0, current_step * step_val);
        else
            % Flat at 0
            dist(i) = 0;
        end
    end
    ts_stair = timeseries(dist, t_array);
end

% Generate all required staircase profiles
ts_5_pct  = create_staircase(5, t_sim);
ts_10_pct = create_staircase(10, t_sim);
ts_15_pct = create_staircase(15, t_sim);
ts_20_pct = create_staircase(20, t_sim);
ts_30_pct = create_staircase(30, t_sim);

disp('All disturbance profiles loaded into workspace as timeseries objects.');