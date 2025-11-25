%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 示例1: 单层抗反射膜
clear; close all;

% 定义单层膜 (MgF2, n=1.38)
layers(1).n = 1.38;
layers(1).k = 0;
layers(1).h = 550e-9 / (4 * 1.38);  % 四分之一波长厚度 @550nm

% 计算光谱
[lam, Rs, Ts, As, Rp, Tp, Ap] = multilayer_film_spectrum(layers, [400e-9, 800e-9, 1e-9], 0);

% 绘图
figure(1);
subplot(2,1,1);
plot(lam*1e9, Rs*100, 'b-', 'LineWidth', 2); hold on;
plot(lam*1e9, Ts*100, 'r-', 'LineWidth', 2);
plot(lam*1e9, As*100, 'k--', 'LineWidth', 1.5);
xlabel('Wavelength (nm)'); ylabel('Percentage (%)');
title('S-polarization');
legend('Reflectance', 'Transmittance', 'Absorptance');
grid on; xlim([400 800]);

subplot(2,1,2);
plot(lam*1e9, Rp*100, 'b-', 'LineWidth', 2); hold on;
plot(lam*1e9, Tp*100, 'r-', 'LineWidth', 2);
plot(lam*1e9, Ap*100, 'k--', 'LineWidth', 1.5);
xlabel('Wavelength (nm)'); ylabel('Percentage (%)');
title('P-polarization');
legend('Reflectance', 'Transmittance', 'Absorptance');
grid on; xlim([400 800]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 示例2: 三层高反射膜 (H-L-H结构)
clear;

% H层 (TiO2, n=2.3)
layers(1).n = 2.3;
layers(1).k = 0;
layers(1).h = 550e-9 / (4 * 2.3);

% L层 (SiO2, n=1.46)
layers(2).n = 1.46;
layers(2).k = 0;
layers(2).h = 550e-9 / (4 * 1.46);

% H层 (TiO2, n=2.3)
layers(3).n = 2.3;
layers(3).k = 0;
layers(3).h = 550e-9 / (4 * 2.3);

% 计算不同入射角
angles = [0, 30, 60];
figure(2);
for i = 1:length(angles)
    [lam, Rs] = multilayer_film_spectrum(layers, [400e-9, 800e-9, 1e-9], angles(i));
    plot(lam*1e9, Rs*100, 'LineWidth', 2, 'DisplayName', [num2str(angles(i)) '°']);
    hold on;
end
xlabel('Wavelength (nm)'); ylabel('Reflectance (%)');
title('三层高反射膜 - 不同入射角');
legend('Location', 'best');
grid on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 示例3: 带吸收的金属膜
clear;

% 金膜 (简化色散模型)
layers(1).n = @(lam) 0.2 + 0.5 * (lam * 1e9 / 500);  % 色散
layers(1).k = @(lam) 3.0 + 1.0 * (lam * 1e9 / 500);  % 吸收
layers(1).h = 50e-9;  % 50nm

[lam, Rs, Ts, As] = multilayer_film_spectrum(layers, [400e-9, 800e-9, 2e-9], 0);

figure(3);
plot(lam*1e9, Rs*100, 'b-', 'LineWidth', 2); hold on;
plot(lam*1e9, Ts*100, 'r-', 'LineWidth', 2);
plot(lam*1e9, As*100, 'k-', 'LineWidth', 2);
xlabel('Wavelength (nm)'); ylabel('Percentage (%)');
title('金属薄膜的透反射吸收特性');
legend('Reflectance', 'Transmittance', 'Absorptance');
grid on;

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 示例4: 复杂多层膜系统 (7层)
clear;

% 设计一个7层宽带抗反射膜
n_values = [1.7, 1.46, 2.0, 1.46, 2.0, 1.46, 1.7];
h_values = [80, 100, 90, 120, 90, 100, 80] * 1e-9;  % nm转m

for i = 1:7
    layers(i).n = n_values(i);
    layers(i).k = 0;
    layers(i).h = h_values(i);
end

[lam, Rs, Ts, As] = multilayer_film_spectrum(layers, [400e-9, 800e-9, 1e-9], 0);

figure(4);
plot(lam*1e9, Rs*100, 'b-', 'LineWidth', 2); hold on;
plot(lam*1e9, Ts*100, 'r-', 'LineWidth', 2);
xlabel('Wavelength (nm)'); ylabel('Percentage (%)');
title('7层宽带抗反射膜');
legend('Reflectance', 'Transmittance');
grid on;
ylim([0 105]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 使用实际材料的光学常数函数
clear; close all;

% ===== 定义多层膜结构 =====
% 第1层：PDMS (使用您提供的函数)
layers(1).n = @PDMS101_n;   % 您的PDMS折射率函数
layers(1).k = @PDMS101_k;   % 您的PDMS消光系数函数
layers(1).h = 150e-6;       % 150微米

% 第2层：TiO2 (使用您提供的函数)
layers(2).n = @TiO2_n_Perp_Palik;  % 您的TiO2折射率函数
layers(2).k = @TiO2_k_Perp_Palik;  % 您的TiO2消光系数函数
layers(2).h = 100e-9;              % 100纳米

% 第3层：SiO2 (使用您提供的函数)
layers(3).n = @sio2_n;      % 您的SiO2折射率函数
layers(3).k = @sio2_k;      % 您的SiO2消光系数函数
layers(3).h = 150e-9;       % 150纳米

% ===== 计算光谱 =====
% 波长范围：300nm到2000nm，步长1nm
[lam, Rs, Ts, As, Rp, Tp, Ap] = multilayer_film_spectrum(...
    layers, [300e-9, 2000e-9, 1e-9], 0);

% ===== 绘图 =====
figure(1);
subplot(3,1,1);
plot(lam*1e9, Rs*100, 'b-', lam*1e9, Rp*100, 'r--', 'LineWidth', 1.5);
xlabel('Wavelength (nm)'); ylabel('Reflectance (%)');
legend('S-pol', 'P-pol');
title('反射率');
grid on;

subplot(3,1,2);
plot(lam*1e9, Ts*100, 'b-', lam*1e9, Tp*100, 'r--', 'LineWidth', 1.5);
xlabel('Wavelength (nm)'); ylabel('Transmittance (%)');
legend('S-pol', 'P-pol');
title('透射率');
grid on;

subplot(3,1,3);
plot(lam*1e9, As*100, 'b-', lam*1e9, Ap*100, 'r--', 'LineWidth', 1.5);
xlabel('Wavelength (nm)'); ylabel('Absorptance (%)');
legend('S-pol', 'P-pol');
title('吸收率');
grid on;