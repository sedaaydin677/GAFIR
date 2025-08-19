% Parameters

% The name and path of the miniSEED file
f = 'C:\Users\sdgzl\Desktop\Sismik_Yayin\Data_BNGL\yedisu_12\yedi_12.mseed'; % Write the file path and name here

% Read the miniSEED file and obtain simplified structure
X = rdmseed(f, 'simple');

% Display the names of all channels
disp('Channel List:');
disp(char(X.name));

% Specify the desired channel index
n = 1; % Selecting Channel 1 (indices start from 1)

% Plot the selected channel on a graph
subplot(3,1,1);
plot(X(n).t, X(n).d);
title('Selected Channel Data');
xlabel('Time');
ylabel('Value');

N = length(X(n).d); % Total number of samples
data = abs(X(n).d); % Absolute data

% Normalization
data_min = min(data);
data_max = max(data);
data_normalized = (data - data_min) / (data_max - data_min); % Normalize to 0-1 range

subplot(3,1,2);
plot(data_normalized);
title('Selected Channel Data');
xlabel('Time');
ylabel('Normalized Value');

LTA_window = 50; % Long-Term Average window
STA_window = 10; % Short-Term Average window
threshold = 2; % Threshold value (0-1 range)

% Output
output = zeros(N, 1);
output2 = zeros(N, 1); % New output

% Array to hold STA and LTA values
results = zeros(N, 5); % First column: Index, second column: STA, third column: LTA, fourth column: output, fifth column: output2

% Running the algorithm
for i = LTA_window + STA_window:N
    if output2(i-1) == 1 % If the previous index's output2 is 1, stop the loop
        break; % Exit the loop
    end

    % Calculate STA and LTA
    STA = mean(data_normalized(i-STA_window+1:i));
    LTA = mean(data_normalized(i-LTA_window+1:i));
    
    results(i, 1) = i; % Index
    results(i, 2) = STA; % Save the STA value
    results(i, 3) = LTA; % Save the LTA value

    % Check output condition
    STALTA_ratio = STA / LTA;
    if STALTA_ratio > threshold
        output(i) = 1; % Earthquake detected
    else
        output(i) = 0; % No earthquake detected
    end
    
    results(i, 4) = output(i); % Save output in array

    % Calculate output2
    if i > 100 && sum(output(i-100:i-1)) >= 3 % If at least 3 outputs are 1 in the last 100 samples
        output2(i) = 1; % Earthquake detected as output2
    else
        output2(i) = 0; % No output2
    end
    
    results(i, 5) = output2(i); % Save output2 in array
end

% Write results to a file
output_file = 'sta_lta_results_with_output2.csv'; % Output file name
csvwrite(output_file, results); % Write STA, LTA, output and output2 values to the file

% Visualize results


subplot(3,1, 3);
plot(data_normalized, 'k'); hold on;
plot(output * max(data_normalized), 'r', 'LineWidth', 1.5); % Output when detected
plot(output2 * max(data_normalized), 'g', 'LineWidth', 1.5); % Output2
title('STA/LTA Algorithm (Normalization)');
xlabel('Time');
ylabel('Normalized Value');
legend('Normalized Data', 'Earthquake Detection (Output 1)', 'Earthquake Detection (Output 2)');

hold off;