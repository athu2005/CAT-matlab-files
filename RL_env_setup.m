% 1. Define the Simulink Environment
mdl = 'ProblemState_v2_RL';
open_system(mdl);

% 2. Define Observation and Action Spaces
% Observation: [Error, Disturbance A]
obsInfo = rlNumericSpec([2 1], 'LowerLimit', -inf, 'UpperLimit', inf);
obsInfo.Name = 'System States';

% Action: [P_Correction, I_Correction]
% We bound the corrections between 0.1 (reduce gain) and 5.0 (increase gain)
actInfo = rlNumericSpec([2 1], 'LowerLimit', 0.1, 'UpperLimit', 5.0);
actInfo.Name = 'Gain Correction Factors';

% 3. Create the Environment Object
% You must specify the exact block path to the RL Agent block in your model
blk = [mdl, '/RL Agent'];
env = rlSimulinkEnv(mdl, blk, obsInfo, actInfo);

% 4. Create the DDPG Agent
% DDPG uses deep neural networks for both the Actor (chooses action) and Critic (evaluates action)
agentOpts = rlDDPGAgentOptions(...
    'SampleTime', 0.05, ... % Match your Simulink fixed-step size
    'TargetSmoothFactor', 1e-3, ...
    'ExperienceBufferLength', 1e6);

agent = rlDDPGAgent(obsInfo, actInfo, agentOpts);

% 5. Define Training Options
trainOpts = rlTrainingOptions(...
    'MaxEpisodes', 500, ...      % How many times it will run the simulation
    'MaxStepsPerEpisode', 400, ... % 20 seconds at 0.05 step size
    'ScoreAveragingWindowLength', 10, ...
    'Verbose', false, ...
    'Plots', 'training-progress',...
    'StopTrainingCriteria', 'AverageReward',...
    'StopTrainingValue', -50); % Stop early if it achieves a great score

% 6. Train the Agent (This will take time!)
disp('Starting RL Training... Grab a coffee.');
trainingStats = train(agent, env, trainOpts);

% 7. Save the trained agent
save('Trained_DDPG_Agent.mat', 'agent');