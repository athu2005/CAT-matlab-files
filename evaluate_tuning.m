% --- 1. Load the data from Simulink ---
% (Make sure you have run your Simulink model at least once before running this!)
t = out.sim_time;          % Time array from Simulink
y = out.sim_response;      % Actual response array from Simulink
target_value = 900;        % Your desired reference

% --- 2. Convert raw response to Percentage Deviation ---
% This matches the Y-axis of your requirements figure
deviation_pct = ((y - target_value) / target_value) * 100;

% --- 3. Define the Requirement Bounds ---
t_req = [-5, 0, 0, 5, 5, 10, 10, 20];
req1_upper = [0.8, 0.8, 12, 12, 1, 1, 0.8, 0.8]; 
req2_lower = [-0.8, -0.8, -20, -20, -1, -1, -0.8, -0.8];

% --- 4. Plotting ---
figure('Name', 'Disturbance Rejection Evaluation', 'Color', 'w');
hold on; grid on;

% Plot the bounds
plot(t_req, req1_upper, 'b-', 'LineWidth', 2, 'DisplayName', 'Upper Limit');
plot(t_req, req2_lower, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 2, 'DisplayName', 'Lower Limit');

% Plot YOUR Simulink data
plot(t, deviation_pct, 'k-', 'LineWidth', 2, 'DisplayName', 'Actual System Deviation');

% Formatting
xlabel('Time [sec]', 'FontWeight', 'bold');
ylabel('Actual Value Deviation [%]', 'FontWeight', 'bold');
title('System Performance vs Requirements', 'FontSize', 14);
xlim([-1 20]); % Focused x-axis
ylim([-25 15]);
legend('Location', 'southwest');