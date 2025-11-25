function [lam, Rs, Ts, As, Rp, Tp, Ap] = multilayer_film_spectrum(layers, lam_range, theta0_deg)
%MULTILAYER_FILM_SPECTRUM 使用传输矩阵方法计算多层膜的光谱透反射率
%
% 输入参数:
%   layers - 结构体数组，每个元素包含一层膜的信息:
%            .n: 复折射率函数句柄 @(lambda) 或常数值
%            .k: 消光系数函数句柄 @(lambda) 或常数值
%            .h: 厚度(m)
%            注意：不包括入射介质和出射介质
%   lam_range - 波长范围 [起始波长, 终止波长, 步长] (m)
%               例如: [0.3e-6, 2e-6, 0.01e-6]
%   theta0_deg - 入射角(度)
%
% 输出参数:
%   lam - 波长向量(m)
%   Rs, Ts, As - S波的反射率、透射率、吸收率
%   Rp, Tp, Ap - P波的反射率、透射率、吸收率
%
% 使用示例:
%   % 定义三层膜系统
%   layers(1).n = 1.5;      % 第一层: n=1.5 (常数)
%   layers(1).k = 0;
%   layers(1).h = 100e-9;   % 100nm
%   
%   layers(2).n = 2.3;      % 第二层: n=2.3
%   layers(2).k = 0;
%   layers(2).h = 150e-9;   % 150nm
%   
%   layers(3).n = @(lam) 1.46 + 0.01./(lam*1e6);  % 第三层: 色散材料
%   layers(3).k = 0;
%   layers(3).h = 200e-9;   % 200nm
%   
%   [lam, Rs, Ts, As] = multilayer_film_spectrum(layers, [0.4e-6, 0.8e-6, 1e-9], 0);
%
% 作者: AI Assistant
% 日期: 2024

%% 输入参数处理
if nargin < 3
    theta0_deg = 0;  % 默认垂直入射
end

% 生成波长向量
lam = (lam_range(1):lam_range(3):lam_range(2))';
n_wavelengths = length(lam);

% 入射介质和出射介质 (默认都是空气)
n0 = 1;  % 入射介质折射率
n_sub = 1;  % 出射介质(基底)折射率

% 入射角(弧度)
theta0 = theta0_deg * pi / 180;

% 获取层数
n_layers = length(layers);

%% 预分配输出数组
Rs = zeros(n_wavelengths, 1);
Ts = zeros(n_wavelengths, 1);
As = zeros(n_wavelengths, 1);
Rp = zeros(n_wavelengths, 1);
Tp = zeros(n_wavelengths, 1);
Ap = zeros(n_wavelengths, 1);

%% 对每个波长进行计算
for idx = 1:n_wavelengths
    lambda = lam(idx);
    
    % 获取每层在当前波长下的复折射率
    N_layers = zeros(n_layers, 1);
    for j = 1:n_layers
        if isa(layers(j).n, 'function_handle')
            n_real = layers(j).n(lambda);
        else
            n_real = layers(j).n;
        end
        
        if isa(layers(j).k, 'function_handle')
            k_imag = layers(j).k(lambda);
        else
            k_imag = layers(j).k;
        end
        
        N_layers(j) = n_real - 1i * k_imag;  % 复折射率
    end
    
    % 计算每层的折射角
    theta = zeros(n_layers + 2, 1);
    theta(1) = theta0;  % 入射角
    
    % Snell定律：n0*sin(theta0) = n1*sin(theta1) = ...
    for j = 1:n_layers
        sin_theta_j = n0 * sin(theta0) / real(N_layers(j));
        theta(j+1) = asin(sin_theta_j);
    end
    sin_theta_sub = n0 * sin(theta0) / n_sub;
    theta(end) = asin(sin_theta_sub);
    
    %% S波计算
    % 计算光学导纳
    yita_s = zeros(n_layers + 2, 1);
    yita_s(1) = n0 * cos(theta(1));  % 入射介质
    for j = 1:n_layers
        yita_s(j+1) = N_layers(j) * cos(theta(j+1));
    end
    yita_s(end) = n_sub * cos(theta(end));  % 出射介质
    
    % 初始化总传输矩阵为单位矩阵
    M_total_s = eye(2);
    
    % 逐层计算传输矩阵并相乘
    for j = 1:n_layers
        % 相位厚度
        delta_j = 2 * pi / lambda * N_layers(j) * layers(j).h * cos(theta(j+1));
        
        % 第j层的传输矩阵
        M_j = [cos(delta_j), 1i / yita_s(j+1) * sin(delta_j);
               1i * yita_s(j+1) * sin(delta_j), cos(delta_j)];
        
        % 矩阵连乘
        M_total_s = M_total_s * M_j;
    end
    
    % 从总传输矩阵提取元素
    M11_s = M_total_s(1, 1);
    M12_s = M_total_s(1, 2);
    M21_s = M_total_s(2, 1);
    M22_s = M_total_s(2, 2);
    
    % 计算反射系数和透射系数
    yita0_s = yita_s(1);
    yita_sub_s = yita_s(end);
    
    rs = (yita0_s * M11_s + yita0_s * yita_sub_s * M12_s - M21_s - yita_sub_s * M22_s) / ...
         (yita0_s * M11_s + yita0_s * yita_sub_s * M12_s + M21_s + yita_sub_s * M22_s);
    
    ts = 2 * yita0_s / ...
         (yita0_s * M11_s + yita0_s * yita_sub_s * M12_s + M21_s + yita_sub_s * M22_s);
    
    % 反射率、透射率、吸收率
    Rs(idx) = real(rs * conj(rs));
    Ts(idx) = real(ts * conj(ts) * real(yita_sub_s) / real(yita0_s));
    As(idx) = 1 - Rs(idx) - Ts(idx);
    
    %% P波计算
    % 计算光学导纳 (P波)
    yita_p = zeros(n_layers + 2, 1);
    yita_p(1) = cos(theta(1)) / n0;
    for j = 1:n_layers
        yita_p(j+1) = cos(theta(j+1)) / N_layers(j);
    end
    yita_p(end) = cos(theta(end)) / n_sub;
    
    % 初始化总传输矩阵
    M_total_p = eye(2);
    
    % 逐层计算传输矩阵并相乘
    for j = 1:n_layers
        % 相位厚度
        delta_j = 2 * pi / lambda * N_layers(j) * layers(j).h * cos(theta(j+1));
        
        % 第j层的传输矩阵
        M_j = [cos(delta_j), 1i / yita_p(j+1) * sin(delta_j);
               1i * yita_p(j+1) * sin(delta_j), cos(delta_j)];
        
        % 矩阵连乘
        M_total_p = M_total_p * M_j;
    end
    
    % 从总传输矩阵提取元素
    M11_p = M_total_p(1, 1);
    M12_p = M_total_p(1, 2);
    M21_p = M_total_p(2, 1);
    M22_p = M_total_p(2, 2);
    
    % 计算反射系数和透射系数
    yita0_p = yita_p(1);
    yita_sub_p = yita_p(end);
    
    rp = (yita0_p * M11_p + yita0_p * yita_sub_p * M12_p - M21_p - yita_sub_p * M22_p) / ...
         (yita0_p * M11_p + yita0_p * yita_sub_p * M12_p + M21_p + yita_sub_p * M22_p);
    
    tp = 2 * yita0_p / ...
         (yita0_p * M11_p + yita0_p * yita_sub_p * M12_p + M21_p + yita_sub_p * M22_p);
    
    % 反射率、透射率、吸收率
    Rp(idx) = real(rp * conj(rp));
    Tp(idx) = real(tp * conj(tp) * real(yita_sub_p) / real(yita0_p));
    Ap(idx) = 1 - Rp(idx) - Tp(idx);
end

end