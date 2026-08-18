% --- 1. Load Disturbance Profiles ---
current_dist = ts_large; 

% --- 2. Define Environment ---
mdl = 'ProblemState_v4_RL_23_march';
open_system(mdl);

obsInfo = rlNumericSpec([2 1]);
obsInfo.Name = 'States';

actInfo = rlNumericSpec([2 1], ...
    'LowerLimit', 0.1, ...
    'UpperLimit', 15.0);

actInfo.Name = 'Gains';

blk = [mdl, '/RL Agent'];
env = rlSimulinkEnv(mdl, blk, obsInfo, actInfo);

env.ResetFcn = @(in) localResetFcn(in);

% --- 3. DDPG Agent Setup ---

agentOpts = rlDDPGAgentOptions;

agentOpts.SampleTime = 0.1;
agentOpts.TargetSmoothFactor = 1e-3;
agentOpts.DiscountFactor = 0.99;

% Replay buffer
agentOpts.ExperienceBufferLength = 1e6;
agentOpts.MiniBatchSize = 128;

% Exploration noise (reduced)
agentOpts.NoiseOptions.Variance = 0.15;
agentOpts.NoiseOptions.VarianceDecayRate = 5e-5;

% Learning rates
agentOpts.ActorOptimizerOptions.LearnRate = 1e-4;
agentOpts.CriticOptimizerOptions.LearnRate = 1e-3;

% Gradient clipping (prevents divergence)
agentOpts.ActorOptimizerOptions.GradientThreshold = 1;
agentOpts.CriticOptimizerOptions.GradientThreshold = 1;

agent = rlDDPGAgent(obsInfo, actInfo, agentOpts);

% --- 4. Training Options ---
trainOpts = rlTrainingOptions(...
    'MaxEpisodes', 1000, ...
    'MaxStepsPerEpisode', 5000, ...
    'ScoreAveragingWindowLength', 30, ...
    'Verbose', false, ...
    'Plots', 'training-progress', ...
    'StopTrainingCriteria', 'AverageReward', ...
    'StopTrainingValue', -0.5);

% --- 5. Train ---
disp('Starting Generalized RL Training...');
trainingStats = train(agent, env, trainOpts);

save('Universal_DDPG_Agent.mat', 'agent');

% --- Reset Function ---
function in = localResetFcn(in)

    profiles = { ...
        'ts_5_pct', ...
        'ts_10_pct', ...
        'ts_15_pct', ...
        'ts_20_pct', ...
        'ts_30_pct', ...
        'ts_large'};

    idx = randi(length(profiles));

    evalin('base', ...
        sprintf('current_dist = %s;', profiles{idx}));

end