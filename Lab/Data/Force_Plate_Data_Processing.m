% Process all raw data into a struct, then find the resultant 3D vectors of all force plate data
    % Then average the resultant vectors of each of the three trials conducted per activity, per brace
clear
close all
clc

warning('off','MATLAB:table:ModifiedAndSavedVarnames');  % Turn off warning so it does not fill up the command window for each data file

folderPath = "Force_Plate_Data";            % Set path to data folder
files = dir(fullfile(folderPath, "*.csv")); % Get struct with all file names in data folder
data = struct();                            % Use nested struct to store data

% Use loop to set import options for each of the files in the data folder
for i = 1:length(files)
    filePath = fullfile(folderPath, files(i).name);     % Get the full name for the file in the iteration
    opts = detectImportOptions(filePath);               % Set the import options for that file
    opts.DataLines = [6 20006];                         % Adjust search for rows that contain data so that all info is captured
    opts.VariableNamesLine = 4;                         % Adjust row that contains variable names so that proper headers are captured 
    
    % Determine the trial number associated with each file (i.e. Balance_1)
    trialNum = mod(i-1,3) + 1;

    % Loop to determine the cateogry of the struct that the data is placed in
    if i < 10                                % If i is in the first 9 files, it is for Brace 1 trials
        dirTitle = "Brace1";
    elseif (10 <= i) && (i < 19)             % If i is between 10 and 18, it is for Brace 2 trials
        dirTitle = "Brace2";
    elseif (19 <= i) && (i < 28)            % If i is between 19 and 28, it is for No Brace trials
        dirTitle = "NoBrace";
    else                                    % If i == 29, it is for the Static trial
        dirTitle = "Static";
    end

    % Determine struct subdirectory (i.e. Balance, Dynamic Squat, Static Squat)
    if ismember(i, [1:3, 10:12, 19:21])
        subDirTitle = sprintf("Balance_%d", trialNum);
    elseif ismember(i, [4:6, 13:15, 22:24])
        subDirTitle = sprintf("Dyn_Squat_%d", trialNum);
    elseif ismember(i, [7:9, 16:18, 25:27])
        subDirTitle = sprintf("Stat_Squat_%d", trialNum);
    elseif ismember(i, 28)
        subDirTitle = "Static";
    end

    % Organize the data into the struct
    data.(dirTitle).(subDirTitle) = readtable(filePath, opts);
end

% Yield resultant vector for Balance Trials (Brace1, brace2, NoBrace)
resultantVectors = struct();

% Define brace types, activities, number of trials for each activity, and vector columns
braces = ["Brace1", "Brace2", "NoBrace"];
activities = ["Balance", "Dyn_Squat", "Stat_Squat"];
numTrials = 3;
vectorTypes = {"Force", [3, 4, 5]; "Moment", [6, 7, 8]; "CoP", [9, 10, 11]};

% Loop through each brace, for each brace loop through activities, for each activity loop through three trials, for each find the resultant vector of the force, moment, and CoP
for b = 1:length(braces)
    % For each brace type
    braceName = braces(b);

    % For each brace's activities
    for a = 1:length(activities)
        activity = activities(a);

        % For each of the activity's three trials
        for n = 1:numTrials
            trialName = sprintf("%s%d", activity, n);
        
            % For each vector type (for, moment, CoP) of the activity trial
            for v = 1:size(vectorTypes, 1)
                vectorName = vectorTypes{v, 1};
                columns = vectorTypes{v, 2};
    
                % For each of the vector types, find the resultant vector, and nest it in the resultantVectors struct
                resultantVectors.(braceName).(activity).(trialName).(vectorName) = resultantVector(data.(braceName).(sprintf("%s_%d", activity, trialNum)), columns);
            end
        end
    end
end


% For each of the brace trials types, take the average of each vector for all three trials
% Get an array of each of the brace names
braceNames = fieldnames(resultantVectors);

% For each of the braces
for b = 1:length(braceNames)
    % Get brace name
    braceName = braceNames{b};
    % Get array of all activity names for the brace
    activityNames = fieldnames(resultantVectors.(braceName));

    % Get individual activity
    for a = 1:length(activityNames)
        activityName = activityNames{a};

        % For each activity, assign name and number (i.e. "Balance1", "Dyn_Squat3)
        for t = 1:numTrials
            trialName = sprintf("%s%d", activityName, t);

            % For each trial, take force, moment, and CoP data, and average it
            for v = 1:size(vectorTypes, 1)
                vectorName = vectorTypes{v, 1};
                % Initialize an empty array to store all trials
                trialData = [];

                % Collect all trials for averaging
                for n = 1:numTrials
                    trialName = sprintf("%s%d", activityName, n); % e.g., Balance1, Balance2
    
                    % Dynamically access the Force, Moment, or CoP data
                    trialData = [trialData, resultantVectors.(braceName).(activityName).(trialName).(vectorName)];
                end

                % Compute mean across trials (element-wise along columns)
                resultantVectors.(braceName).(activityName).Resultant.(vectorName) = mean(trialData, 2);

            end
        end
    end
end


%% Plot processed data
close all
clc

set(0,'DefaultAxesFontSize',12);                         % Set default font size 
set(0,'DefaultAxesFontName','Times New Roman');          % Set default font type

% Plot comparisons of force for each brace during balancing
plotFigure("Resultant Force Across Brace Conditions During One-Legged Balance", resultantVectors.Brace1.Balance.Resultant.Force, ...
    resultantVectors.Brace2.Balance.Resultant.Force, resultantVectors.NoBrace.Balance.Resultant.Force,"Force (N)", "ne", "Balance_Force")

% Plot comparisons of center of pressure for each brace during dynamic squat
plotFigure("Resultant Center of Pressure Across Brace Conditions During One-Legged Balance", resultantVectors.Brace1.Balance.Resultant.CoP, ...
    resultantVectors.Brace2.Balance.Resultant.CoP, resultantVectors.NoBrace.Balance.Resultant.CoP,"Center of Pressure (mm)", "ne", "Balance_CoP")

% Plot comparisons of force for each brace during dynamic squat
plotFigure("Resultant Force Across Brace Conditions During Dynamic Squat", resultantVectors.Brace1.Dyn_Squat.Resultant.Force, ...
    resultantVectors.Brace2.Dyn_Squat.Resultant.Force, resultantVectors.NoBrace.Dyn_Squat.Resultant.Force,"Force (N)", "ne", "Dyn_Squat_Force")

% Plot comparisons of center of pressure for each brace during dynamic squat
plotFigure("Resultant Center of Pressure Across Brace Conditions During Dynamic Squat", resultantVectors.Brace1.Dyn_Squat.Resultant.CoP, ...
    resultantVectors.Brace2.Dyn_Squat.Resultant.CoP, resultantVectors.NoBrace.Dyn_Squat.Resultant.CoP,"Center of Pressure (mm)", "north", "Dyn_Squat_CoP")

% Plot comparisons of force for each brace during static squat
plotFigure("Resultant Force Across Brace Conditions During Dynamic Squat", resultantVectors.Brace1.Dyn_Squat.Resultant.Force, ...
    resultantVectors.Brace2.Dyn_Squat.Resultant.Force, resultantVectors.NoBrace.Dyn_Squat.Resultant.Force,"Force (N)", "ne", "Stat_Squat_Force")

% Plot comparisons of center of pressure for each brace during static squat
plotFigure("Resultant Center of Pressure Across Brace Conditions During Static Squat", resultantVectors.Brace1.Stat_Squat.Resultant.CoP, ...
    resultantVectors.Brace2.Stat_Squat.Resultant.CoP, resultantVectors.NoBrace.Stat_Squat.Resultant.CoP,"Center of Pressure (mm)", "ne", "Stat_Squat_CoP")



%% ********************************************************************************************** %%
% Use X, Y, and Z direction data to yeild the resultant 3D vector
function resultant = resultantVector(data, columns)
    xVec = table2array(data(:,columns(1)));          % Collect X vector based on set input column
    yVec = table2array(data(:,columns(2)));          % Collect Y vector based on set input column
    zVec = table2array(data(:,columns(3)));          % Collect Z vector based on set input column
    xVec = xVec - xVec(1);                           % Shift starting X value to 0 to show change relative to starting value
    yVec = yVec - yVec(1);                           % Shift starting Y value to 0 to show change relative to starting value
    zVec = zVec - zVec(1);                           % Shift starting Z value to 0 to show change relative to starting value
    resultant = sqrt(xVec.^2 + yVec.^2 + zVec.^2);   % Find resultant vector by taking square root of summed squares
end


% Create plots for resultant vectors of inputted brace activity vectors, keeping format consistent
function plotFigure(figName, brace1, brace2, noBrace, ylab, legLoc, fileName)
    % Set sampling frequency
    freq = 2000;
    % Declare time vector that will be used in all graphs
    time = 0 : 1/freq : (10 - (1/freq));
    figure('Name', (figName));
    grid on;                        % Ensure major gridlines are on
    grid minor;                     % Ensure minor gridlines are on
    hold on                         % Ensure the plot can hold multiple lines
    title(figName)                  % Set plot title
    xlabel("Time (s)")              % X axis is always time
    ylabel(ylab)                    % Y label varies depending on data
    plot(time, brace1, "b")         % Plot Brace 1 data
    plot(time, brace2, "r")         % Plot Brace 2 data
    plot(time, noBrace, "k")        % Plot noBrace data
    legend(["Brace 1 (Spring-Loaded)", "Brace 2 (Sleeve)", "No Brace"], Location=legLoc)
    graph = gcf;                                    % Declare the name of the plot
    graph.Position = [400,150,800,600];             % Set the position of the plot
    saveas(graph, "Figures/" + fileName + ".emf");  % Save the plot
end



















