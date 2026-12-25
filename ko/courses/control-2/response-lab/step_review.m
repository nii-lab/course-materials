%% 1-1  |  수레의 정지 위치와 필요한 공간
% 긴 레일에서 수레 앞면이 0 m에서 출발해 1 m에 정착하도록 합니다.
% 같은 수레에 두 설정 A와 B가 있습니다. 목표 위치에서 앞면 위치까지의 Transfer Function(전달함수)입니다.
% Control System Toolbox에서 Run Section을 누르세요. 두 설정의 Steady-State Error(정상상태 오차)부터 읽습니다.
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

%% 1-4  |  별표 곡선 만들기
% Zero가 없는 표준형 Second-Order System입니다. B에서 wn만 2에서 3으로 바꿉니다.
% 준비 신호와 Settling Time(정착시간)이 언제인지, 목표를 얼마나 지나는지 확인하세요.
% zeta를 0.75로 바꾸면 어느 신호가 늦고 어느 시각이 빨라지나요?
% 0.5로 돌리고 별표와의 차이를 읽습니다. 그림은 원래 B와 이번 응답을 비교합니다.
t = (0:0.01:10)';
B = tf(4,[1 2 4]);
% wn = Natural Frequency(고유진동수), zeta = Damping Ratio(감쇠비)
wn = 3; zeta = 0.5;
trial = tf(wn^2,[1 2*zeta*wn wn^2])
star = tf(9,[1 3 9]); % 2-3에서도 그대로 쓸 기준
b = step(B,t); y = step(trial,t);
% 1-3과 같은 0.01초 간격에서 비교합니다.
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
% 별표 곡선과 일치할 때 분모 가운데 항을 확인하세요.
disp('largest difference from star'); disp(max(abs(y-step(star,t))))

%% 2-1  |  목표를 지나쳤을 때 Control Force가 향하는 쪽
% 수레 질량 1 kg, 점성 마찰 2 N*s/m, 목표 1 m. 양의 방향은 오른쪽입니다.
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

%% 2-3  |  별표와 수레의 응답 비교
% 1-4의 별표를 다시 불러옵니다. 1 m 목표에 대한 위치로 읽습니다.
% 0.9 m 준비 신호와 최대 위치를 1-4와 같은 순서로 읽습니다.
% K = 4로 B를 확인합니다. 9로 바꾸기 전에 별표와 겹칠지 예상하세요.
% K를 바꿀 때마다 feedback을 포함해 구간 전체를 다시 실행하세요.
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
% 분모의 상수항을 9로 맞췄을 때 s의 계수도 일치하나요?
disp('star then cart / wn, zeta'); disp([3 .5;sqrt(K) 1/sqrt(K)])

%% 2-4  |  허용 Overshoot를 Damping Ratio 조건으로 바꾸기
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
