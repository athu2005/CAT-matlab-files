%{
 % --- Automated Evaluation Pipeline ---
profiles = {'ts_5_pct', 'ts_10_pct', 'ts_15_pct', 'ts_20_pct', 'ts_30_pct', 'ts_large'};
target = 900;
simOpts = rlSimulationOptions('MaxSteps', 10000);

for i = 1:length(profiles)
    profile_name = profiles{i};
    evalin('base', sprintf('current_dist = %s;', profile_name));
    
    % 1. Run Baseline (Fixed Gains)
    disp(['Evaluating Baseline on ', profile_name, '...']);
    out_base = sim('Baseline_Environment');
    y_base_pct = ((out_base.sim_response - target) / target) * 100;
    
    % 2. Run RL Agent
    disp(['Evaluating ML Agent on ', profile_name, '...']);
    exp = sim(env, agent, simOpts);
    % (Assuming you save the agent's output to workspace as 'out_rl')
    out_rl = sim('ProblemState_v3_RL_21_march.slx'); 
    y_rl_pct = ((out_rl.sim_response - target) / target) * 100;
    t = out_rl.sim_time;
    
    % 3. Calculate Metrics (Agent)
    max_overshoot = max(y_rl_pct);
    max_undershoot = min(y_rl_pct);
    
    % 4. Generate & Save Comparison Plot
    fig = figure('Name', sprintf('Test Case: %s', profile_name), 'Color', 'w', 'Position', [100 100 900 500]);
    hold on; grid on;
    plot(t, y_base_pct, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Fixed PI Baseline');
    plot(t, y_rl_pct, 'b-', 'LineWidth', 2, 'DisplayName', 'ML Adaptive PI');
    
    xlabel('Time [sec]', 'FontWeight', 'bold');
    ylabel('Deviation [%]', 'FontWeight', 'bold');
    title(sprintf('Performance Comparison: %s Disturbance', strrep(profile_name, '_', ' ')));
    legend('Location', 'best');
    
    % Add metric text box to the plot for the report
    dim = [.15 .6 .3 .3];
    str = sprintf('ML Metrics:\nMax OS: %.2f%%\nMax US: %.2f%%', max_overshoot, max_undershoot);
    annotation('textbox', dim, 'String', str, 'FitBoxToText', 'on', 'BackgroundColor', 'w');
    
    % Save high-res image
    filename = sprintf('Result_%s.png', profile_name);
    exportgraphics(fig, filename, 'Resolution', 300);
    close(fig);
end

disp('All evaluations complete. High-res plots saved to current folder.');

%} 

% --- Automated Evaluation Pipeline (Fixed) ---
profiles = {'ts_5_pct', 'ts_10_pct', 'ts_15_pct', 'ts_20_pct', 'ts_30_pct', 'ts_large'};
target = 900;
simOpts = rlSimulationOptions('MaxSteps', 10000);

for i = 1:length(profiles)
    profile_name = profiles{i};
    evalin('base', sprintf('current_dist = %s;', profile_name));
    
    % 1. Run Baseline (Fixed Gains)
    disp(['Evaluating Baseline on ', profile_name, '...']);
    out_base = sim('Baseline_Environment');
    
    % EXTRACT BASELINE TIME AND DATA SEPARATELY
    t_base = out_base.sim_time; 
    y_base_pct = ((out_base.sim_response - target) / target) * 100;
    
    % 2. Run RL Agent
    disp(['Evaluating ML Agent on ', profile_name, '...']);
    % Run the RL simulation with the greedy policy locked
    exp = sim(env, agent, simOpts); 
    out_rl = sim('ProblemState_v3_RL_21_march.slx'); 
    
    % EXTRACT RL TIME AND DATA SEPARATELY
    t_rl = out_rl.sim_time;
    y_rl_pct = ((out_rl.sim_response - target) / target) * 100;
    




    % 3. Calculate Metrics (Agent) - IGNORING STARTUP TRANSIENT
    valid_idx = t_rl > 50; % Only look at data after t=50 seconds
    max_overshoot = max(y_rl_pct(valid_idx));
    max_undershoot = min(y_rl_pct(valid_idx));
    
    % 4. Generate & Save Comparison Plot
    fig = figure('Name', sprintf('Test Case: %s', profile_name), 'Color', 'w', 'Position', [100 100 900 500]);
    hold on; grid on;
    plot(t_base, y_base_pct, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Fixed PI Baseline');
    plot(t_rl, y_rl_pct, 'b-', 'LineWidth', 2, 'DisplayName', 'ML Adaptive PI');
    
    xlabel('Time [sec]', 'FontWeight', 'bold');
    ylabel('Deviation [%]', 'FontWeight', 'bold');
    title(sprintf('Performance Comparison: %s Disturbance', strrep(profile_name, '_', ' ')));
    legend('Location', 'best');
    
    % Force the Y-axis to zoom in on the actual disturbance limits
    ylim([-2 2]); 
    xlim([0 1000]); % Hide the startup transient

    % Add metric text box to the plot for the report
    dim = [.15 .6 .3 .3];
    str = sprintf('ML Metrics:\nMax OS: %.2f%%\nMax US: %.2f%%', max_overshoot, max_undershoot);
    annotation('textbox', dim, 'String', str, 'FitBoxToText', 'on', 'BackgroundColor', 'w');
    
    % Save high-res image
    filename = sprintf('Result_%s.png', profile_name);
    exportgraphics(fig, filename, 'Resolution', 300);
    close(fig);
end
disp('All evaluations complete. High-res plots saved to current folder.');