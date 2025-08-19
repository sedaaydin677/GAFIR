% Parameters

% The name and path of the miniSEED file
f = 'C:\Users\sdgzl\Desktop\Sismik_Yayin\Data_BNGL\adak_10\adak_10.mseed'; % Write the file path and name here

% Read the miniSEED file and obtain simplified structure
X = rdmseed(f, 'simple');

% Display the names of all channels
disp('Channel List:');
disp(char(X.name));

% Specify the desired channel index
n = 1; % Selecting Channel 1 (indices start from 1)

N=numel(X(n).d)               % N tane veri noktası
fs=100                        % 100 Hz ile örneklenmiş veri
% Grafiği çizin
figure
subplot(6,1,1);plot([0:1:N-1], X(n).d);
xlabel('Number of samples'); % X ekseni için indeks etiketini ekle
ylabel('Data'); % Y ekseni için etiket
title('Raw signal'); % Kanal adını başlık olarak koy
grid on; % Izgara ekle

%DFT uygulayıp genlik spektrumunu, poıwer spektrumunu ve faz spektrumunu
%çizelim. 
xf=abs(fft(X(n).d))/N;
P=xf.*xf;
f=[0:1:N-1]*fs/N;

%one sided olarak çizelim
xf(2:N)=2*xf(2:N);
P=xf.*xf;
f=[0:1:N/2]*fs/N;
subplot(6,1,2); plot(f,xf(1:N/2+1));grid
xlabel('Frequency (Hz)'); % X ekseni için indeks etiketini ekle
ylabel('Amplitude spectrum (DFT)'); % Y ekseni için etiket
title('One sided amplitude spectrum of raw signal')

subplot(6,1,3); plot(f,P(1:N/2+1));grid
xlabel('Frequency (Hz)'); % X ekseni için indeks etiketini ekle
ylabel('Power spectrum (DFT)'); % Y ekseni için etiket
title('One sided power spectrum of raw signal')



N = length(X(n).d); % Total number of samples
data = abs(X(n).d); % Absolute data

% Normalization
data_min = min(data);
data_max = max(data);
data_normalized = (data - data_min) / (data_max - data_min); % Normalize to 0-1 range

subplot(6,1,4);
plot(data_normalized);
title('Normalized plot');
xlabel('Time');
ylabel('Normalized Value');




%burası filtrelenmiş sinyal
%işlemleri------------------------------------------------------------------------------------------------
%------------------------------------------------
%-----------------------------------------------


N=41; Ftype=1; WnL=pi/10; WnH=0; Wtype=1;fs=100;
%design using the rectangular window;

%design using the Hamming window;
Bham=firwd(N,Ftype,WnL,WnH,Wtype);

[hham,f]=freqz(Bham,1,512,fs);

x_b=(X(n).d);
outlo = filter(Bham,1,x_b);
subplot(6,1,5)
plot(outlo)
title('Lowpass Filtered Signal')
xlabel('Time (s)')
axis auto;

N = length(X(n).d);

xf=abs(fft(outlo))/N;
P=xf.*xf;
%f=[0:1:N-1]*fs/N;

f=[0:N/2]*fs/N;
xf(2:N)=2*xf(2:N);
subplot (6,1,6)
 plot(f,P(1:N/2+1));grid
xlabel('Frequency (Hz)'); % X ekseni için indeks etiketini ekle
ylabel('Power spectrum (DFT)'); % Y ekseni için etiket
title('One sided power spectrum of filtered signal')




%------------------------------------------------------
%---------------STA/LTA----------------------------
%---------------------------------------------------


N = length(X(n).d); % Total number of samples
data = abs(outlo); % Absolute data of filtered signal

% Normalization
data_min = min(data);
data_max = max(data);
data_normalized = (data - data_min) / (data_max - data_min); % Normalize to 0-1 range
figure
subplot(3,1,1);
plot(X(n).t, outlo);
title('GA-based filtered data');
xlabel('Time');
ylabel('Value');


subplot(3,1,2);
plot(data_normalized);
title('Selected Channel Data');
xlabel('Time');
ylabel('Normalized Value of filtered signal');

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