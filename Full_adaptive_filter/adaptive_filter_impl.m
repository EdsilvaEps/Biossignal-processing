

% Load problem2.mat to have access to variables abd_sig1 and mhb_ahead_PI
% hint: you need to check the content of the data file locally to load it correctly!
load("assignment4/problem4.mat");

% The sampling rates are 1000 Hz
FS = 1000;

% Calculate sample timing vector in seconds starting from 0
end_t = (length(abd_sig1)-1)/FS;
t = linspace(0, end_t, length(abd_sig1));

% reference input (the signal to be filtered) --> You need to assign the correct signal from the loaded data
r = mhb_ahead_PI;

% primary observed signal --> You need to assign the correct signal from the loaded data
x = abd_sig1;

% You need to implement the adaptive filter below. First, the filter parameters should be chosen by trial-and-error. 
% Set filter length below to achieve acceptable results. HINT: Try values in the range [15:51].
m = 50;

% LMS learning rule step size should also be chosen manually. HINT: Try values smaller than 0.05.
step = 0.003;

% Create an LMS filter object with the dsp.LMSFilter and use the parameters you set above.
lmsfilter = dsp.LMSFilter(Length=m, StepSize=step);

% Apply the LMS Filter to signals to get the output. 
% Store the filtered fetus ECG signal in a variable named fetalECG 
% Store the filtered maternal ECG signal in a variable named maternalECG
% Store filter weights in a variable named w
[maternalECG, fetalECG, w] = lmsfilter(r,x);
%fetalECG = abd_sig1 - maternalECG;

% calculate the mean-squared error (MSE) between the filtered fetalECG and the expected fhb.
% Notice that the lower the MSE value, is closer the filtered signal to the expected fhb. 
mse = mean(abs(fetalECG - fhb).^2);


% plotting the results
ind = 1:3000;
figure
subplot(311)
plot( t(ind), abd_sig1(ind), 'b' )
legend('abd\_sig1 (x = v + m)')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);
title('First three seconds of the result signals')
subplot(312)
plot( t(ind), mhb_ahead_PI(ind), 'b' )
hold on
plot( t(ind), maternalECG(ind), 'r' )
legend('maternal ECG reference', 'filtered maternal ECG')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);
subplot(313)
plot( t(ind), fhb(ind), 'b' )
hold on
plot( t(ind), fetalECG(ind), 'r--' )
legend('true fetal ECG','LMS filter estimated fetal ECG')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);

figure;
freqz(w,1,512,FS)
title('Frequency response of the filter after tuning');
