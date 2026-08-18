% ==========================================
% Step 1: Load and Extract Data
% ==========================================
% Load your workspace variables
load('Simulink_data.mat'); 

% Extract signals from the Simulink.SimulationData.Dataset object
% Based on your screenshot, Error is element 'Error' and Dist A is 'Disturbance A'
error_signal = SimulinkData.getElement('Error').Values;
distA_signal = SimulinkData.getElement('Disturbance A').Values;

% Ensure both vectors are aligned in time
time_vector = error_signal.Time;
error_data = error_signal.Data;
distA_data = distA_signal.Data;

% Create Feature Matrix X
% Columns: [Error, Disturbance A]
X = [error_data, distA_data];

% ==========================================
% Step 2: Generate Target Labels (y)
% ==========================================
% Since we don't have the "true" optimal correction factor logged, 
% we use a heuristic rule for supervised training:
% If Error is high, increase gain (correction > 1) to react faster.
% If Error is near zero, keep baseline gain (correction = 1).
% Adjust the scaling factor (0.05) based on your system's magnitude.
baseline_factor = 1.0;
y_synthetic = baseline_factor + (0.05 * abs(error_data)); 

% ==========================================
% Step 3: Train / Test Split
% ==========================================
cv = cvpartition(size(X,1), 'HoldOut', 0.2);
idx_train = training(cv);
idx_test = test(cv);

X_train = X(idx_train, :);
y_train = y_synthetic(idx_train);
X_test = X(idx_test, :);
y_test = y_synthetic(idx_test);

% ==========================================
% Step 4: Train Models
% ==========================================
disp('Training ML Models...');

% 1. Linear Regression (Baseline)
mdl_linear = fitlm(X_train, y_train);

% 2. Regression Tree (Good for non-linear, sharp boundaries)
mdl_tree = fitrtree(X_train, y_train);

% 3. Random Forest (Robust, handles noise well)
% Uses fitrensemble to create an ensemble of bagged trees
mdl_rf = fitrensemble(X_train, y_train, 'Method', 'Bag');

% ==========================================
% Step 5: Predict and Evaluate Metrics
% ==========================================
y_pred_linear = predict(mdl_linear, X_test);
y_pred_tree = predict(mdl_tree, X_test);
y_pred_rf = predict(mdl_rf, X_test);

% Calculate Root Mean Squared Error (RMSE)
rmse_linear = sqrt(mean((y_test - y_pred_linear).^2));
rmse_tree = sqrt(mean((y_test - y_pred_tree).^2));
rmse_rf = sqrt(mean((y_test - y_pred_rf).^2));

% Display Results
fprintf('\n--- Model Comparison (RMSE) ---\n');
fprintf('Linear Regression: %.4f\n', rmse_linear);
fprintf('Decision Tree:     %.4f\n', rmse_tree);
fprintf('Random Forest:     %.4f\n', rmse_rf);

% ==========================================
% Step 6: Visualization
% ==========================================
figure('Name', 'Model Validation on Test Data', 'Color', 'w');
hold on; grid on;
plot(y_test(1:500), 'k-', 'LineWidth', 1.5, 'DisplayName', 'Target Correction Factor');
plot(y_pred_rf(1:500), 'b--', 'LineWidth', 1.5, 'DisplayName', 'Random Forest Prediction');
xlabel('Test Samples');
ylabel('Gain Correction Factor');
title('Random Forest Performance (First 500 Test Samples)');
legend('Location', 'best');