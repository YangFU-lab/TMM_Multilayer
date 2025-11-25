[README.md](https://github.com/user-attachments/files/23738492/README.md)
# 多层膜系统传输矩阵方法（TMM）光谱计算

本程序包使用传输矩阵方法（Transfer Matrix Method, TMM）计算多层膜系统的光谱透反射特性。

## 作者信息

- **姓名**: Yang FU
- **研究网站**: [https://yfu-research.com/](https://yfu-research.com/)

## 引用

如果您在研究中使用了本代码，请引用以下文献，十分感谢：

**1. XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX. *EcoMat*, 4(2), e12169.**  
https://doi.org/XXXXXXXXXXXXXXXXXXXXX


## 文件说明

### 核心函数
- **`multilayer_film_spectrum.m`** - 主计算函数，使用TMM方法计算多层膜的光谱特性

### 示例程序
- **`Multilayer_TMM_main.m`** - 包含多个使用示例的主程序

## 功能特点

- ✅ **支持任意层数**的多层膜系统
- ✅ **支持色散材料**：折射率和消光系数可以是波长函数
- ✅ **支持吸收材料**：可处理有损耗的介质
- ✅ **双偏振计算**：分别计算S波和P波的透反射率
- ✅ **任意入射角**：支持0-90度的入射角计算
- ✅ **光谱计算**：可计算任意波长范围的光谱特性

## 使用方法

### 基本用法

```matlab
% 定义单层膜
layers(1).n = 1.5;      % 折射率（常数）
layers(1).k = 0;         % 消光系数
layers(1).h = 100e-9;    % 厚度（米）

% 计算光谱
[lam, Rs, Ts, As, Rp, Tp, Ap] = multilayer_film_spectrum(...
    layers, [400e-9, 800e-9, 1e-9], 0);

% lam: 波长向量（米）
% Rs, Ts, As: S波反射率、透射率、吸收率
% Rp, Tp, Ap: P波反射率、透射率、吸收率
```

### 多层膜定义

```matlab
% 定义三层膜系统
layers(1).n = 2.3;       % 第一层：TiO2
layers(1).k = 0;
layers(1).h = 550e-9 / (4 * 2.3);

layers(2).n = 1.46;      % 第二层：SiO2
layers(2).k = 0;
layers(2).h = 550e-9 / (4 * 1.46);

layers(3).n = 2.3;       % 第三层：TiO2
layers(3).k = 0;
layers(3).h = 550e-9 / (4 * 2.3);
```

### 使用色散材料

```matlab
% 使用函数句柄定义色散材料
layers(1).n = @(lam) 1.46 + 0.01./(lam*1e6);  % 色散折射率
layers(1).k = @(lam) 0.001 * (lam*1e9 / 500); % 色散消光系数
layers(1).h = 100e-9;
```

### 使用实际材料的光学常数函数

```matlab
% 使用已有的光学常数函数
layers(1).n = @PDMS101_n;   % PDMS折射率函数
layers(1).k = @PDMS101_k;   % PDMS消光系数函数
layers(1).h = 150e-6;

layers(2).n = @TiO2_n_Perp_Palik;  % TiO2折射率函数
layers(2).k = @TiO2_k_pure_AM;    % TiO2消光系数函数（注意函数名）
layers(2).h = 100e-9;
```

## 输入参数

### `multilayer_film_spectrum(layers, lam_range, theta0_deg)`

**layers** - 结构体数组
- `layers(i).n`: 第i层的折射率
  - 可以是常数（如 `1.5`）
  - 可以是函数句柄（如 `@(lam) 1.46 + 0.01./(lam*1e6)`）
  - 可以是已有的函数（如 `@PDMS101_n`）
- `layers(i).k`: 第i层的消光系数（格式同n）
- `layers(i).h`: 第i层的厚度（单位：米）

**lam_range** - 波长范围向量 `[起始波长, 终止波长, 步长]`（单位：米）
- 例如：`[400e-9, 800e-9, 1e-9]` 表示400-800nm，步长1nm

**theta0_deg** - 入射角（度）
- `0` 表示垂直入射
- 支持任意角度（0-90度）

## 输出参数

- **lam**: 波长向量（米）
- **Rs, Ts, As**: S偏振波的反射率、透射率、吸收率
- **Rp, Tp, Ap**: P偏振波的反射率、透射率、吸收率

注意：所有透反射率都是归一化的（0-1之间），吸收率 = 1 - 反射率 - 透射率

## 示例程序

`Multilayer_TMM_main.m` 包含以下示例：

1. **示例1**: 单层抗反射膜（MgF₂）
2. **示例2**: 三层高反射膜（H-L-H结构）
3. **示例3**: 带吸收的金属膜（色散材料）
4. **示例4**: 复杂多层膜系统（7层宽带抗反射膜）
5. **示例5**: 使用实际材料的光学常数函数

## 理论背景

本程序基于传输矩阵方法（Transfer Matrix Method），该方法通过构建每层的传输矩阵，并将所有层的矩阵相乘得到整个系统的传输矩阵，从而计算透反射率。

### 主要公式

对于每层，传输矩阵为：
```
M_j = [cos(δ_j),  i*sin(δ_j)/η_j]
      [i*η_j*sin(δ_j), cos(δ_j)]
```

其中：
- `δ_j = 2π/λ * N_j * h_j * cos(θ_j)` 为相位厚度
- `η_j` 为光学导纳（S波和P波不同）
- `N_j = n_j - i*k_j` 为复折射率

## 注意事项

1. **单位统一**：所有长度单位使用米（m），波长范围也以米为单位
2. **函数依赖**：使用实际材料函数时，确保相应的光学常数函数在MATLAB路径中
3. **计算精度**：波长步长越小，计算精度越高，但计算时间也越长
4. **入射介质**：默认入射介质和出射介质都是空气（n=1），如需修改需修改函数内部代码

## 代码质量评估

### 优点
- ✅ 函数结构清晰，注释完整
- ✅ 支持多种输入格式（常数、函数句柄）
- ✅ 代码可读性好
- ✅ 包含多个实用示例

## 依赖

- MATLAB R2016b 或更高版本
- 如需使用实际材料函数，需要相应的光学常数函数文件（如 `PDMS101_n.m`, `PDMS101_k.m` 等）


## 参考文献

传输矩阵方法是计算多层膜光学特性的经典方法，相关理论可参考：

1. Born, M., & Wolf, E. (2013). *Principles of optics: electromagnetic theory of propagation, interference and diffraction of light*. Cambridge university press.

2. Macleod, H. A. (2017). *Thin-film optical filters*. CRC press.

