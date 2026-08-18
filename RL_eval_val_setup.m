% --- 1. Lock the Agent and Simulate ---
% Turn off exploration so the agent strictly follows its optimal learned policy
simOpts = rlSimulationOptions('MaxSteps', 400, 'StopOnError', 'on');

disp('Running final validation simulation with trained DDPG agent...');
experiences = sim(env, agent, simOpts);

% --- 2. Extract Data ---
% Assuming your 'To Workspace' blocks are saving as arrays inside the 'out' object
t = out.sim_time;
y = out.sim_response;
target_value = 900;

% --- 3. Calculate Percentage Deviation ---
deviation_pct = ((y - target_value) / target_value) * 100;

% --- 4. Define the Exact Requirement Bounds ---
t_req = [-5, 0, 0, 5, 5, 10, 10, 20];
req1_upper = [0.8, 0.8, 12, 12, 1, 1, 0.8, 0.8]; 
req2_lower = [-0.8, -0.8, -20, -20, -1, -1, -0.8, -0.8];

% --- 5. Generate the Validation Plot ---
figure('Name', 'RL Agent Validation vs Requirements', 'Color', 'w');
hold on; grid on;

% Plot the bounds
plot(t_req, req1_upper, 'b-', 'LineWidth', 2, 'DisplayName', 'Upper Limit');
plot(t_req, req2_lower, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 2, 'DisplayName', 'Lower Limit');

% Plot the AI's actual performance
plot(t, deviation_pct, 'k-', 'LineWidth', 2, 'DisplayName', 'RL Agent Response');

% Formatting
xlabel('Time [sec]', 'FontWeight', 'bold');
ylabel('Actual Value Deviation [%]', 'FontWeight', 'bold');
title('DDPG Agent Performance vs Strict Requirements', 'FontSize', 14);
xlim([-1 20]);
ylim([-25 15]);
legend('Location', 'southwest');