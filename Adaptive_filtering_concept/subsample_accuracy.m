% Load problem3.mat to have access to variables abd_sig1 and mhb_ahead
load("assignment3/problem3.mat");

% The sampling rates are 1000 Hz
FS = 1000;

% Calculate sample timing vector in seconds starting from 0
ending_time = (length(abd_sig1)-1)/FS;
t = linspace(0, ending_time, length(abd_sig1));

% Estimate the time lag using cross correlation with the 'xcorr' function
% Fit a spline to the cross correlation using 'spline' function, and then find the delay with maximum correlation using 'fnmin'
% NOTE: to use minimization function for maximization, please invert the objective function!

[cross_corr, lags] = xcorr(abd_sig1, mhb_ahead);

pp = spline(lags, -cross_corr);

% estimate of peak correlation
[~, idx] = max(cross_corr);

% finding the min of the spline cross correlation curve
%d = fnmin(pp, [lags(idx)-1 lags(idx)+1]);
d = fminbnd(@(x) ppval(pp, x), lags(idx)-1, lags(idx)+1);

%fnmin

% Shift the chest ECG mhb_ahead back in time d samples
% Use linear interpolation with extrapolation with the function 'interp1'
M = 1:length(mhb_ahead);
mhb = interp1(M, mhb_ahead, M-d, "linear", "extrap");
mhb = mhb';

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