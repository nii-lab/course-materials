%% 1-1  |  Cart position and required clearance
% The front of the cart starts at 0 m and settles at 1 m on a long rail.
% A and B are two settings of the same cart. Each transfer function maps target position to front position.
% With Control System Toolbox installed, select Run Section. Read the steady-state error for each setting.
t = (0:0.01:10)';
A = tf(1,[1 2 1]); B = tf(4,[1 2 4]);
disp('Final error in metres: A and B')
disp([1-dcgain(A) 1-dcgain(B)])
% The machine has a wall 1.10 m from the starting point.
% Simulate motion on a rail without the wall. Run B, set T = A and run the section again.
T = B;
y = step(T,t);
figure; plot(t,y,'LineWidth',2); grid on
yline(1,'--','Target'); yline(1.10,':','Wall location');
ylim([0 1.4]); xlabel('Time (s)'); ylabel('Front position (m)');
disp('Largest sample on the long rail (m)'); disp(max(y))
% Read the largest sampled position. For A, 1-(1+t)*exp(-t) approaches 1 from below.

%% 1-2  |  When does the peak disappear?
% To explain the difference between A and B, make one change at a time to B, giving D and H.
% First halve the numerator. Start again from B and change only 2s to 4s in the denominator.
% Which two of the three models will reach their first peak at the same time?
t = (0:0.01:10)';
B = tf(4,[1 2 4]); D = tf(2,[1 2 4]); H = tf(4,[1 4 4]);
disp('B, D, H poles'); disp([pole(B) pole(D) pole(H)])
b = step(B,t); d = step(D,t); h = step(H,t);
[~,i] = max(b); [~,j] = max(d);
disp('B and D first peak (s)'); disp([t(i) t(j)])
figure; tiledlayout(2,1); nexttile
plot(t,b,t,d,'--','LineWidth',1.8); legend('B','D'); grid on
xlabel('Time (s)'); ylabel('Output')
nexttile; plot(t,b,t,h,'--','LineWidth',1.8); legend('B','H'); grid on
xlabel('Time (s)'); ylabel('Output')
% H has a double pole at -2. How does scaling the numerator differ from adding a zero?

%% 1-3  |  Three timing measurements
% Use the same 0.01 s sampling interval as in the video. Compare the first time at 90% with rise time.
t = (0:0.01:10)';
B = tf(4,[1 2 4]);
y = step(B,t);
f = dcgain(B);
i10 = find(y >= 0.1*f,1);
i90 = find(y >= 0.9*f,1);
[pk,ip] = max(y);
% The gripper gets ready at 0.9 m. The cart must stay within tolerance while the gripper lowers the part.
band = 0.02; % Which time changes when you set the tolerance to 0.05?
isettled = find(abs(y-f) > band*f,1,'last')+1;
disp('10%, 90%, Rise Time (s), Overshoot (%), Settling Time (s)')
disp([t(i10) t(i90) t(i90)-t(i10) 100*(pk-f)/f t(isettled)])
figure; plot(t,y,'LineWidth',2); hold on
plot(t([i10 i90 ip isettled]),y([i10 i90 ip isettled]),'o')
yline(f*(1-band),'--'); yline(f*(1+band),'--'); grid on
xlabel('Time (s)'); ylabel('Output');
% stepinfo may interpolate crossing times. Use the same tolerance for both readings.
disp(stepinfo(y,t,f,'SettlingTimeThreshold',band))

% Of the settings that stay below the limit, choose the first to reach 0.9 m. Change the limit to 1.10 m.
limit = 1.20;
a = step(tf(1,[1 2 1]),t);
disp('A then B / first 0.9 (s), max sample, passes')
for curve = [a y]
    disp([t(find(curve>=.9,1)) max(curve) max(curve)<limit])
end

%% 1-4  |  Make the starred curve
% This standard second-order system has no zeros. Starting from B, change only wn from 2 to 3.
% Read the trigger time, settling time and overshoot.
% Set zeta to 0.75. Which event occurs later and which occurs earlier?
% Restore 0.5 and read the difference from the star. The graph compares the trial with the original B.
t = (0:0.01:10)';
B = tf(4,[1 2 4]);
% wn = natural frequency, zeta = damping ratio
wn = 3; zeta = 0.5;
trial = tf(wn^2,[1 2*zeta*wn wn^2])
star = tf(9,[1 3 9]); % Use the same reference in 2-3.
b = step(B,t); y = step(trial,t);
% Compare at 0.01 s intervals as in 1-3.
disp('B then trial / first 0.9 (s), Settling Time 2% (s), peak (m), peak time (s)')
for v = [b y]
    first90 = find(v>=0.9,1);
    lastOut = find(abs(v-1)>0.02,1,'last');
    [top,idx] = max(v);
    if lastOut < numel(t)
        settled = t(lastOut+1);
    else
        settled = NaN;
    end
    disp([t(first90) settled top t(idx)])
end
figure; plot(t,b,'--','Color',[.1 .45 .78],'LineWidth',2); hold on
plot(t,y,'Color',[.9 .43 .05],'LineWidth',2); grid on; ylim([0 1.4])
legend('B','Trial'); xlim([0 6]); xlabel('Time (s)'); ylabel('Output')
% When the curves match, check the middle term in the denominator.
disp('largest difference from star'); disp(max(abs(y-step(star,t))))

%% 2-1  |  Which way does the control force act past the target?
% Cart mass 1 kg, viscous friction coefficient 2 N*s/m, target 1 m. Right is positive.
% Try positions of 0.8, 1 and 1.1 m. Compare the directions of the control force and velocity.
s = tf('s'); G = 1/(s*(s+2));
K = 4; position = 0.8;
e = 1-position; u = K*e;
disp('error (m) / control force (N)'); disp([e u])
T = feedback(K*G,1)
B = tf(4,[1 2 4]);
t = (0:0.01:10)';
y = step(T,t);
disp('largest difference from B'); disp(max(abs(y-step(B,t))))
figure; plot(t,y,'LineWidth',2); yline(1,'--'); grid on
xlabel('Time (s)'); ylabel('Position (m)');

% The cart crosses 1 m again. Does the velocity have the same sign at both crossings?
crossing = (pi-atan(sqrt(3)) + [0 pi])/sqrt(3);
velocity = 4/sqrt(3)*exp(-crossing).*sin(sqrt(3)*crossing);
disp('time (s) / speed with sign (m/s)'); disp([crossing' velocity'])

%% 2-2  |  Why the oscillations decay
% Which poles describe the response from target to position, pole(G) or pole(T)?
% Also try K = 1. The two repeated poles appear at one point.
s = tf('s'); G = 1/(s*(s+2)); K = 4;
T = feedback(K*G,1);
disp('Plant'); disp(pole(G)); disp('Closed loop'); disp(pole(T))
disp('Roots of the denominator'); disp(roots([1 2 K]))
t = (0:0.01:10)'; y = step(T,t);
figure; plot(t,y-1,'LineWidth',2); yline(0,'--'); grid on
xlabel('Time (s)'); ylabel('Position minus target (m)');
% Control error is 1-y. Plot y-1 to show excursions beyond the target above zero.
% For K = 4, read the first two positive peaks relative to the target.

%% 2-3  |  Compare the star with the cart response
% Use the star from 1-4 as a position response to a 1 m target.
% Read the 0.9 m trigger time and maximum position in the same order as in 1-4.
% Check B with K = 4. Before changing K to 9, predict whether the curves will coincide.
% After changing K, rerun the entire section, including feedback.
s = tf('s'); G = 1/(s*(s+2)); t = (0:0.01:10)';
star = tf(9,[1 3 9]);
K = 4;
T = feedback(K*G,1)
disp('star vs cart poles'); disp([pole(star) pole(T)])
ref = step(star,t); y = step(T,t);
disp('star then cart / first 0.9 (s), peak, overshoot (%)')
for v = [ref y]
    disp([t(find(v>=0.9,1)) max(v) 100*(max(v)-1)])
end
figure; plot(t,ref,'--','Color',[.9 .43 .05],'LineWidth',2); hold on
plot(t,y,'Color',[.13 .55 .22],'LineWidth',2); grid on; ylim([0 1.4])
legend('Star','Cart'); xlim([0 6]); xlabel('Time (s)'); ylabel('Position (m)')
% When both constant terms equal 9, do the coefficients of s match?
disp('star then cart / wn, zeta'); disp([3 .5;sqrt(K) 1/sqrt(K)])

%% 2-4  |  From allowable overshoot to a damping ratio requirement
% For the standard second-order system K/(s^2+2s+K), wn=sqrt(K) and zeta=1/sqrt(K).
% The final position is 1 m. Predict whether K=2.5 will still pass when the wall clearance drops from 10% to 5%.
% Compare the damping ratios first. The formulas are given below.
allow = 10; % percent, 10 or 5
candidate = 2.5; % 1 to 4
assert(allow>0 && allow<100 && candidate>=1 && candidate<=4)
r = -log(allow/100);
zmin = r/sqrt(pi^2+r^2);
ks = [1 4 9 2 3 candidate];
zeta = 1./sqrt(ks);
disp('K / damping ratio / boundary / predicted pass')
disp([ks' zeta' zmin*ones(size(ks')) (zeta'>zmin)])
% Check your prediction against the step response. Use unrounded values near the boundary.
s = tf('s'); G = 1/(s*(s+2)); t = (0:0.01:10)';
figure; hold on; grid on
disp('K / predicted OS (%) / sampled OS (%) / first 0.9 m (s)')
for K = unique(ks,'stable')
    T = feedback(K*G,1); y = step(T,t);
    z = 1/sqrt(K);
    predicted = 0; % K=1: critical damping
    if z<1
        predicted = 100*exp(-pi*z/sqrt(1-z^2));
    end
    observed = 100*max(0,max(y)-1);
    disp([K predicted observed t(find(y>=0.9,1))])
    if ismember(K,[2,3,candidate])
        plot(t,y,'DisplayName',sprintf('K = %.2f',K),'LineWidth',1.6)
    end
end
yline(1+allow/100,'--','DisplayName','Limit'); legend show
xlabel('Time (s)'); ylabel('Position (m)');
% Compare K=2, 2.5 and 3. When you change 10% to 5%, which of 2.5 and 2 still works?
