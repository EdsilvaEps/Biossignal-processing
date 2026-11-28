addpath("assignment5");
load("ECG.txt");


% The sampling rate is 200 Hz 
FS = 200;

% Calculate the sample interval from FS
% end_t = (length(ECG)-1)/FS;
% T = linspace(0, end_t, length(ECG));
T = 1/FS; % this was an ambiguous request

% Load the ECG from the file 'ECG.txt'
% ECG = 

% Substract the first sample value to prevent P-T to amplify inital step
ECG = ECG - ECG(1); 

% Lowpass filter The ECG according to the supplied transfer function
b_lowpass = (1/32)*[1 0 0 0 0 0 -2 0 0 0 0 0 1];
a_lowpass = [1 -2 1];
ECG_filtered1 = filter(b_lowpass, a_lowpass, ECG);

% Highpass filter the lowpass filtered ECG
b_highpass = [-1/32 ...
              zeros(1,15) ...
              1 ...
             -1 ...
              zeros(1,14) ...
              1/32];

a_highpass = [1 -1];

ECG_filtered2 = filter(b_highpass, a_highpass, ECG_filtered1);

% Differential filter the high- and lowpass filtered ECG
b_diff = (1/8)*[1 2 0 -2 -1];
a_diff = 1;
ECG_filtered3 = filter(b_diff, a_diff, ECG_filtered2);

% Square the derivative filtered signal
ECG_filtered4 = ECG_filtered3.^2;

% Moving window integrator filter the squared signal
% Window size
N = 30;
b_integ = (1/N)*ones(1,N);
a_integ = 1;
ECG_filtered5 = filter(b_integ, a_integ, ECG_filtered4);

% number of samples not processed after a QRS complex found, i.e. new start of QRS is not allowed within this distance from previous hit
% Set the blanking interval to 250 ms, but convert it to samples for the findQRS function
blankingInterval = round(0.25*FS);

% The amplitude threshold for QRS detection are set to these
treshold1 = 500; 
treshold2 = 2650; 

% Call the findQRS function 
[QRSStart_ECG, QRSEnd_ECG] = findQRS(ECG_filtered5, ...
                                     blankingInterval, ...
                                     treshold1, ...
                                     treshold2);

% Calculate the cumulative filter delays (in samples)
% Note: you should get the filter delays from the course book!

lowpass_delay = 5;
highpass_delay = 0.08*FS;
delays = round(lowpass_delay + highpass_delay);

% Plotting and testing

subplot(6,1,1);
plot((1:length(ECG))*T,ECG);
xlabel('Time (s)');
ylabel('A.U.');
title('Original');

subplot(6,1,2);
plot((1:length(ECG_filtered1))*T,ECG_filtered1);
xlabel('Time (s)');
ylabel('A.U.');
title('Lowpass filtered');

subplot(6,1,3);
plot((1:length(ECG_filtered2))*T,ECG_filtered2);
xlabel('Time (s)');
ylabel('A.U.');
title('Highpass filtered');

subplot(6,1,4);
plot((1:length(ECG_filtered3))*T,ECG_filtered3);
xlabel('Time (s)');
ylabel('A.U.');
title('Derivative filtered');

subplot(6,1,5);
plot((1:length(ECG_filtered5))*T,ECG_filtered5);
xlabel('Time (s)');
ylabel('A.U.');
title('Moving-window integrator output');


time_axis = (1:length(ECG))*T;
hold on; % Output of P-T
plot(time_axis(QRSStart_ECG),ECG_filtered5(QRSStart_ECG),'r*');
plot(time_axis(QRSEnd_ECG),ECG_filtered5(QRSEnd_ECG),'ro');

delays = round(delays); % to make plotting more robust in case rounding errors added up
subplot(6,1,6);hold on; % ECG-channel
plot((1:length(ECG))*T,ECG);
plot(time_axis((QRSStart_ECG-delays)),ECG((QRSStart_ECG-delays)),'r*');
plot(time_axis((QRSEnd_ECG-delays)),ECG((QRSEnd_ECG-delays)),'ro');
xlabel('Time (s)');
ylabel('A.U.');
title('Original marked');


% **Computation of parameters************************************
beats = length(QRSStart_ECG);
disp(['# beats: ', num2str(beats)]);
averageRRinterval = mean(QRSStart_ECG(2:length(QRSStart_ECG))-QRSStart_ECG(1:(length(QRSStart_ECG)-1)))*T*1000;
disp(['avg R-R: ', num2str(averageRRinterval)]);
stdRRinterval = std(QRSStart_ECG(2:length(QRSStart_ECG))-QRSStart_ECG(1:(length(QRSStart_ECG)-1)))*T*1000;
disp(['std R-R: ', num2str(stdRRinterval)]);
heartRate = 60*1000./averageRRinterval;
disp(['HR bpm : ', num2str(heartRate)]);