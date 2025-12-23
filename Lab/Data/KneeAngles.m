% MATLAB Script to Compare Range of Motion (ROM) and Stability for Dynamic, Static, and Balance Trials
% Generates three separate figures for each trial type
% Uses only knee joint data for analysis

clear; clc; close all;

% ========================= Define Available Files =========================
dynamic_files = {...
    'Lab101_Brace1_Dynamic_Squat_1.csv', '', 'Lab101_Brace1_Dynamic_Squat_3.csv';
    'Lab101_Brace2_Dynamic_Squat_1.csv', 'Lab101_Brace2_Dynamic_Squat_2.csv', 'Lab101_Brace2_Dynamic_Squat_3.csv';
    'Lab101_NoBrace_Dynamic_Squat_1.csv', 'Lab101_NoBrace_Dynamic_Squat_2.csv', ''};

static_files = {...
    'Lab101_Brace1_Static_Squat_1.csv', 'Lab101_Brace1_Static_Squat_2.csv', 'Lab101_Brace1_Static_Squat_3.csv';
    'Lab101_Brace2_Static_Squat_1.csv', 'Lab101_Brace2_Static_Squat_2.csv', 'Lab101_Brace2_Static_Squat_3.csv';
    'Lab101_NoBrace_Static_Squat_1.csv', 'Lab101_NoBrace_Static_Squat_2.csv', 'Lab101_NoBrace_Static_Squat_3.csv'};

% **Brace 1 uses "Balanced" instead of "Balance"**
balance_files = {...
    'Lab101_Brace1_Balanced_1.csv', 'Lab101_Brace1_Balanced_2.csv', 'Lab101_Brace1_Balanced_3.csv';  
    'Lab101_Brace2_Balance_1.csv', 'Lab101_Brace2_Balance_2.csv', 'Lab101_Brace2_Balance_3.csv';
    'Lab101_NoBrace_Balance_1.csv', 'Lab101_NoBrace_Balance_2.csv', 'Lab101_NoBrace_Balance_3.csv'};

% ========================= Column Index for Knee =========================
col_knee = 33;  % Column AG

% ========================= Compute Data for All Trials =========================
trial_types = {'Dynamic Squats - Knee ROM', 'Static Squats - Knee Stability', 'Balance Trials - Knee Stability'};
file_lists = {dynamic_files, static_files, balance_files};
avg_values_all = cell(1, length(trial_types));

for t = 1:length(trial_types)
    files = file_lists{t}; % Get the correct file list
    
    % Initialize matrix to store range values for knee
    range_knee = nan(3,3);

    for i = 1:3 % Brace1, Brace2, NoBrace
        for j = 1:3 % Trial1, Trial2, Trial3
            % Skip missing files
            if isempty(files{i, j}) || ~isfile(files{i, j})
                continue;
            end

            % Read file
            filename = files{i, j};
            data = readmatrix(filename);

            % Determine row bounds
            total_rows = size(data, 1);
            row_start = 6;
            row_end = min(2005, total_rows); % Ensure row_end is within bounds

            % Extract knee angle data
            knee_angles = data(row_start:row_end, col_knee);

            % Compute max, min, and range
            max_knee = max(knee_angles, [], 'omitnan');
            min_knee = min(knee_angles, [], 'omitnan');
            range_knee(i, j) = max_knee - min_knee;
        end
    end

    % Compute average knee range for each condition
    avg_range_knee = mean(range_knee, 2, 'omitnan'); % 3 values (Brace 1, Brace 2, No Brace)

    % Store data for bar plot
    avg_values_all{t} = avg_range_knee'; % Transpose for better plotting
end

% ========================= Visualization =========================
figure_titles = {'Dynamic Squats - Knee ROM', ...
                 'Static Squats - Knee Stability', ...
                 'Balance Trials - Knee Stability'};

for t = 1:length(trial_types)
    figure;
    b = bar(avg_values_all{t}, 'grouped');

    xlabel('Brace Condition', 'FontSize', 14, 'FontWeight', 'bold');
    
    % Use different labels for Stability vs ROM
    if t == 1
        ylabel('Knee Range of Motion (Flexion) [°]', 'FontSize', 14, 'FontWeight', 'bold');
    else
        ylabel('Knee Stability (Flexion Angle Variance [°])', 'FontSize', 14, 'FontWeight', 'bold');
    end

    title(figure_titles{t}, 'FontSize', 16, 'FontWeight', 'bold');
    xticklabels({'Brace 1', 'Brace 2', 'No Brace'});
    grid on;
end
