% MATLAB Script to Compare Maximum Axial Knee Force for Dynamic, Static, and Balance Trials
% Generates three separate bar plots, one per trial type
% Uses only maximum R Knee Axial force in N/kg for comparison
% Ensures all values are positive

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

% ========================= Column Index for Axial Knee Force =========================
col_knee_force = 59;  % Column BG (Axial Knee Force in N/kg)

% ========================= Compute Data for All Trials =========================
trial_types = {'Dynamic Squats - Maximum Axial Knee Force (N/kg)', ...
               'Static Squats - Maximum Axial Knee Force (N/kg)', ...
               'Balance Trials - Maximum Axial Knee Force (N/kg)'};
file_lists = {dynamic_files, static_files, balance_files};
max_values_all = cell(1, length(trial_types));

for t = 1:length(trial_types)
    files = file_lists{t}; % Get the correct file list
    
    % Initialize matrix to store maximum axial knee force values
    max_knee_force = nan(3,3);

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
            row_start = 14;
            row_end = min(1997, total_rows); % Ensure row_end is within bounds

            % Extract axial knee force data (N/kg)
            knee_force_values = data(row_start:row_end, col_knee_force);

            % Convert to numeric values (if necessary)
            if ~isnumeric(knee_force_values)
                knee_force_values = str2double(knee_force_values);
            end

            % Take absolute values to ensure all forces are positive
            knee_force_values = abs(knee_force_values);

            % Compute maximum axial knee force (N/kg)
            max_knee_force(i, j) = max(knee_force_values, [], 'omitnan');
        end
    end

    % Compute average maximum axial knee force per condition
    avg_max_knee_force = mean(max_knee_force, 2, 'omitnan'); % 3 values (Brace 1, Brace 2, No Brace)

    % Store data for bar plot
    max_values_all{t} = avg_max_knee_force'; % Transpose for better plotting
end

% ========================= Visualization =========================
figure_titles = {'Dynamic Squats - Maximum Axial Knee Force (N/kg)', ...
                 'Static Squats - Maximum Axial Knee Force (N/kg)', ...
                 'Balance Trials - Maximum Axial Knee Force (N/kg)'};

for t = 1:length(trial_types)
    figure;
    b = bar(max_values_all{t}, 'grouped');

    xlabel('Brace Condition', 'FontSize', 14, 'FontWeight', 'bold');
    ylabel('Maximum Axial Knee Force (N/kg)', 'FontSize', 14, 'FontWeight', 'bold');
    title(figure_titles{t}, 'FontSize', 16, 'FontWeight', 'bold');
    xticklabels({'Brace 1', 'Brace 2', 'No Brace'});
    grid on;
end
