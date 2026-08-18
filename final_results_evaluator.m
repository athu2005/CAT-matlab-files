% --- Extract Frozen Steady-State Gains ---
% 1. Automatically locate the data (whether loose in workspace or inside 'out')
if exist('out', 'var') && isprop(out, 'Kp_log')
    Kp_raw = out.Kp_log;
    Ki_raw = out.Ki_log;
else
    Kp_raw = Kp_log;
    Ki_raw = Ki_log;
end

% 2. Extract the final value based on the data type
if isa(Kp_raw, 'timeseries')
    Kp_steady = Kp_raw.Data(end);
    Ki_steady = Ki_raw.Data(end);
else
    Kp_steady = Kp_raw(end);
    Ki_steady = Ki_raw(end);
end

fprintf('AI Steady-State Gains -> Kp: %.4f, Ki: %.4f\n', double(Kp_steady), double(Ki_steady));

% --- Define the System ---
s = tf('s');
G = 1 / (s + 3);                                     % Plant
C = pid(double(Kp_steady), double(Ki_steady));       % Frozen AI Controller

% Open-Loop Transfer Function (L = C * G)
L = C * G;

% --- Calculate Margins and Bandwidth ---
[Gm_mag, Pm, Wcg, Wcp] = margin(L);
BW = bandwidth(feedback(L, 1));

% Convert Gain Margin from absolute magnitude to Decibels (dB)
if isinf(Gm_mag)
    Gm_dB = Inf;
else
    Gm_dB = 20*log10(Gm_mag);
end

% --- Output Results for Report ---
fprintf('\n--- Frequency Response Metrics ---\n');
fprintf('Gain Margin:  %.2f dB\n', Gm_dB);
fprintf('Phase Margin: %.2f degrees\n', Pm);
fprintf('Bandwidth:    %.2f rad/s\n', BW);

% Generate Bode Plot
figure('Name', 'Bode Plot of AI Tuned System', 'Color', 'w');
margin(L);
grid on;