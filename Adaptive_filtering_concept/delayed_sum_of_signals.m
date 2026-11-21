% Load problem2.mat to have access to variables abd_sig1 and mhb_ahead
load("assignment3/problem2.mat");


% The sampling rates are 1000 Hz
FS = 1000;

% Calculate sample timing vector in seconds starting from 0
ending_time = length(abd_sig1)/FS;
t = linspace(0, ending_time, length(abd_sig1));

% Estimate the time lag using cross correlation
% (Calculate cross correlation using the xcorr function and then
% use the max function to find the lag giving maximal correlation)
[cross_corr , lags] = xcorr(abd_sig1, mhb_ahead, 'coeff');

% plot the cross-correlation
figure;
plot(lags, cross_corr);
title('Cross-Correlation between abd sig1 and shifted mother signal');
xlabel('Lag');
ylabel('Cross-Correlation Coefficient');
grid on;

d = finddelay(mhb_ahead, abd_sig1);

% Shift the chest ECG mhb_ahead back in time d samples padding with nearest value

% pad the beggining of the vector with d number of copies of the first value and trim the end by the same amount
mhb = [repmat(mhb_ahead(1), d, 1); mhb_ahead(1:end-d)];

% Estimate c2 from abd_sig1 and mhb
c2 =  mhb \ abd_sig1;

% Calculate the fetal ECG by cancelling out the scaled mother's ECG using projection based estimation coefficient
fetus = abd_sig1 - c2*mhb; 

figure

subplot(311)
plot( t, abd_sig1, 'b' )
hold on
plot( t, mhb, 'r--' )
legend('abd\_sig1 (x = x_1 + c_2 x_2)','mhb (y = x_2)')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);

subplot(312)
plot( t, c2 * mhb )
legend('scaled mhb (c_2 x_2)')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);

subplot(313)
plot( t, fetus, 'b' )
hold on
plot( t, fhb, 'r--' )
legend('fetus (x - y = x - c_2 x_2)', 'true fetus')
xlabel('t [s]')
ylabel('amplitude [a.u.]')
ylim([-2 4]);


