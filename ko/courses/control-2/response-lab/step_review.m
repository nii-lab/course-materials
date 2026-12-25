%% 1-1  |  수레의 정지 위치와 필요한 공간
% 정지한 수레의 앞면을 0 m에서 출발시킵니다. t = 0부터 목표 위치를 1 m로 유지합니다. 마지막 표본과 수렴값은 다를 수 있습니다.
% 같은 수레에 두 설정 A와 B가 있습니다. 목표 위치에서 앞면 위치까지의 Transfer Function(전달함수)입니다.
% MATLAB의 Control System Toolbox가 필요합니다. 영상 번호에 맞는 구간을 선택하고 Run Section으로 실행하세요. 두 설정의 Steady-State Error부터 읽습니다.
t = (0:0.01:10)';
A = tf(1,[1 2 1]); B = tf(4,[1 2 4]);
disp('Final error in metres: A and B')
disp([1-dcgain(A) 1-dcgain(B)])
% 설치 공간 검토: 기계 안쪽 벽은 출발점에서 1.10 m 떨어져 있습니다.
% 벽이 없는 긴 레일에서의 운동을 계산합니다. B를 본 다음 T = A로 바꾸고 다시 실행하세요.
T = B;
y = step(T,t);
figure; plot(t,y,'LineWidth',2); grid on
yline(1,'--','Target'); yline(1.10,':','Wall location');
ylim([0 1.4]); xlabel('Time (s)'); ylabel('Front position (m)');
disp('Largest sample on the long rail (m)'); disp(max(y))
% 표본에서 가장 멀리 간 위치를 읽습니다. A는 1-(1+t)*exp(-t)로 1에 아래에서 접근합니다.

%% 1-2  |  봉우리가 사라지는 조건
% A와 B의 차이를 찾는 모의실험입니다. D와 H는 식에서 한 가지씩 바꾼 비교용 모델입니다.
% 먼저 분자만 절반으로 줄입니다. 다시 B에서 시작해 분모의 2s만 4s로 바꿉니다.
% 세 모델 중 같은 시각에 첫 봉우리가 생기는 두 모델을 예상하세요.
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
% H의 두 Pole(극점)은 -2에 겹칩니다. 분자에 상수를 곱하는 경우와 Zero를 추가하는 경우를 구별하세요.

%% 1-3  |  세 개의 눈금
% 0~10초를 0.01초 간격으로 읽습니다. 첫 도달은 기준값 이상인 첫 표본입니다. Rise Time은 최종값의 10%에서 90%까지 걸린 시간입니다. Settling Time은 허용대를 마지막으로 벗어난 다음 표본의 시각입니다.
% 영상과 같은 0.01초 표본 기준입니다. 90% 도달 시각과 Rise Time(상승시간)을 비교하세요.
t = (0:0.01:10)';
B = tf(4,[1 2 4]);
y = step(B,t);
f = dcgain(B);
i10 = find(y >= 0.1*f,1);
i90 = find(y >= 0.9*f,1);
[pk,ip] = max(y);
% 집게는 0.9 m에서 준비합니다. 내리는 동안에는 위치가 허용대를 지켜야 합니다.
band = 0.02; % 0.05로 바꾸면 어느 시간이 바뀔까요?
isettled = find(abs(y-f) > band*f,1,'last')+1;
disp('10%, 90%, Rise Time (s), Overshoot (%), Settling Time (s)')
disp([t(i10) t(i90) t(i90)-t(i10) 100*(pk-f)/f t(isettled)])
figure; plot(t,y,'LineWidth',2); hold on
plot(t([i10 i90 ip isettled]),y([i10 i90 ip isettled]),'o')
yline(f*(1-band),'--'); yline(f*(1+band),'--'); grid on
xlabel('Time (s)'); ylabel('Output');
% stepinfo는 경계 통과 시각을 보간할 수 있습니다. 같은 허용대로 대조하세요.
disp(stepinfo(y,t,f,'SettlingTimeThreshold',band))

% 상한을 지키는 후보 중 0.9에 먼저 도달한 쪽을 고릅니다. 1.10으로 바꾸세요.
limit = 1.20;
a = step(tf(1,[1 2 1]),t);
disp('A then B / first 0.9 (s), max sample, passes')
for curve = [a y]
    disp([t(find(curve>=.9,1)) max(curve) max(curve)<limit])
end

%% 1-4  |  같은 봉우리, 더 짧은 시간
% 먼저 B의 시간축만 ⅔로 줄입니다. 이어서 ωₙ = 3 rad/s에서 ζ = 0.50과 0.75를 비교합니다. 집게가 0.80초 안에 준비를 시작하려면 0.90 m 첫 도달 시각을, 2초 안에 수레가 안정돼야 한다면 Settling Time을 보세요. Rise Time은 10%에서 90%까지 걸린 시간입니다.
t = (0:0.01:10)';
B = tf(4,[1 2 4]);
wn = 3;
zeta = [0.50 0.75];
curves = step(B,t);
for z = zeta
    trial = tf(wn^2,[1 2*z*wn wn^2]);
    curves(:,end+1) = step(trial,t);
end
disp('B, zeta 0.50, zeta 0.75 / first 90% (s), Rise Time (s), Settling Time (s), peak (m), peak time (s)')
for v = curves
    t10 = t(find(v>=0.1,1)); t90 = t(find(v>=0.9,1));
    lastOut = find(abs(v-1)>0.02,1,'last');
    [top,idx] = max(v);
    settled = NaN;
    if lastOut < numel(t)
        settled = t(lastOut+1);
    end
    disp([t90 t90-t10 settled top t(idx)])
end
figure; tiledlayout(2,1)
nexttile; plot(t,curves(:,1:2),'LineWidth',2); grid on
legend('B','zeta 0.50'); axis([0 6 0 1.4]); ylabel('Position (m)')
nexttile; plot(t,curves(:,2:3),'LineWidth',2); grid on
legend('zeta 0.50','zeta 0.75'); axis([0 6 0 1.4]); xlabel('Time (s)'); ylabel('Position (m)')

%% 2-1  |  목표를 지나쳤을 때 Control Force가 향하는 쪽
% 질량 1 kg, 점성 마찰계수 2 N·s/m입니다. 오른쪽이 양의 방향이고, 측정한 위치를 그대로 되돌리는 Unity Negative Feedback을 사용합니다.
% 이 수레는 이미 만들어져 있습니다. 여기서 우리가 설계할 것은 모터에 보낼 지령입니다. 구동력에 따른 수레의 움직임을 나타내는 Plant G(s)는 주어져 있고, 제어기에서 조절할 수 있는 값은 K입니다. Controller(제어기)는 오차 e = r − y를 보고 구동력 지령 u = Ke를 정합니다. 모터가 지령대로 힘을 낸다고 가정합니다. G(s) = Y(s)/U(s) = 1/[s(s+2)], T(s) = Y(s)/R(s) = KG(s)/(1+KG(s)).
% 위치를 0.8, 1, 1.1 m로 바꿔 보세요. Control Force와 속도를 구분하세요.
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

% 같은 위치 1 m를 다시 지날 때의 속도입니다. 부호가 같을까요?
crossing = (pi-atan(sqrt(3)) + [0 pi])/sqrt(3);
velocity = 4/sqrt(3)*exp(-crossing).*sin(sqrt(3)*crossing);
disp('time (s) / speed with sign (m/s)'); disp([crossing' velocity'])

%% 2-2  |  진동이 줄어드는 근거
% pole(G)와 pole(T) 중 목표에서 위치까지의 응답을 설명하는 것은 어느 쪽인가요?
% K = 1도 시험합니다. 중근은 그림에서 한 점에 겹칩니다.
s = tf('s'); G = 1/(s*(s+2)); K = 4;
T = feedback(K*G,1);
disp('Plant'); disp(pole(G)); disp('Closed loop'); disp(pole(T))
disp('Roots of the denominator'); disp(roots([1 2 K]))
t = (0:0.01:10)'; y = step(T,t);
figure; plot(t,y-1,'LineWidth',2); yline(0,'--'); grid on
xlabel('Time (s)'); ylabel('Position minus target (m)');
% Control Error는 1-y입니다. 목표를 넘은 쪽이 위로 보이도록 y-1을 그렸습니다.
% K = 4에서 처음과 다음 봉우리의 높이를 목표 기준으로 읽어 보세요.

%% 2-3  |  제어기 K와 수레의 움직임
% 설치된 수레의 G(s) = 1 / [s(s+2)]와 제어기 C(s) = K를 씁니다. 조절할 값은 K입니다. 목표는 1-4에서 B의 최대 위치를 유지하며 시간을 ⅔로 줄인 응답입니다. 목표 위치는 1 m, 벽은 1.20 m입니다. 먼저 K = 4로 실행하고, K = 9로 바꿔 다시 실행하세요. 0.90 m까지 걸린 시간과 최대 위치를 비교하세요. 가운데 항도 일치하나요?
s = tf('s'); G = 1/(s*(s+2)); t = (0:0.01:10)';
desired = tf(9,[1 3 9]);
K = 4;
T = feedback(K*G,1)
disp('desired vs cart poles'); disp([pole(desired) pole(T)])
ref = step(desired,t); y = step(T,t);
disp('desired then cart / first 0.9 (s), peak, overshoot (%)')
for v = [ref y]
    disp([t(find(v>=0.9,1)) max(v) 100*(max(v)-1)])
end
figure; plot(t,ref,'--','Color',[.9 .43 .05],'LineWidth',2); hold on
plot(t,y,'Color',[.13 .55 .22],'LineWidth',2); grid on; ylim([0 1.4])
legend('Desired','Cart'); xlim([0 6]); xlabel('Time (s)'); ylabel('Position (m)')
% 분모의 상수항을 9로 맞췄을 때 s의 계수도 일치하나요?
disp('desired then cart / wn, zeta'); disp([3 .5;sqrt(K) 1/sqrt(K)])

%% 2-4  |  허용 Overshoot를 Damping Ratio 조건으로 바꾸기
% 이 수레에서 K = 1이면 위치가 1 m에 단조롭게 접근합니다. K > 1일 때 최대 위치는 1 + exp(−π/√(K−1)) m입니다. 표본에서 읽은 최대 위치와 미세한 차이가 날 수 있습니다. 벽에 닿는 경우도 제외하므로 반올림하기 전에 경계와 비교하세요.
% 표준형 Second-Order System K/(s^2+2s+K)에서 wn=sqrt(K), zeta=1/sqrt(K)입니다.
% 최종값은 1 m입니다. 벽과의 접촉 기준을 10%에서 5%로 줄일 때 K=2.5가 통과할지 예상하세요.
% 먼저 Damping Ratio를 대조합니다. 필요한 식은 아래에 있습니다.
allow = 10; % percent, 10 or 5
candidate = 2.5; % 1 to 4
assert(allow>0 && allow<100 && candidate>=1 && candidate<=4)
r = -log(allow/100);
zmin = r/sqrt(pi^2+r^2);
ks = [1 4 9 2 3 candidate];
zeta = 1./sqrt(ks);
disp('K / damping ratio / boundary / predicted pass')
disp([ks' zeta' zmin*ones(size(ks')) (zeta'>zmin)])
% 예측한 다음 Step Response로 확인합니다. 후보가 경계에 가까울 때는 반올림 전 값으로 판정합니다.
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
% K=2와 3 사이의 2.5를 비교합니다. 10%에서 5%로 줄이면 2.5와 2 중 어느 값이 남나요?
