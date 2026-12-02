# 4EY7 多奈哌齐重对接

JLU-CP iGEM 2027 Dry Lab 技术考核 Task 1。我用 AutoDock Vina 将多奈哌齐（E20）重新对接到人乙酰胆碱酯酶（AChE）的 A 链，并将排名第一的姿势与晶体姿势比较。晶体结构的分辨率为 2.35 Å。[RCSB PDB 4EY7](https://www.rcsb.org/structure/4EY7)

| 结果 | 数值 |
| --- | --- |
| Vina 输出姿势数 | 9 |
| 第 1 名 Vina 评分 | −12.17 kcal/mol |
| 第 1 名相对晶体姿势的重原子 RMSD | **0.348 Å**（28 个重原子） |

## 复现步骤

使用 Windows PowerShell、AutoDock Vina **1.2.7**、Open Babel **3.2.1** 和 PyMOL 开源版 **3.1.0**。下文假定 Open Babel 和 PyMOL 分别安装在 Conda 的 `igem-vina` 与 `igem-pymol-oss` 环境中，并已下载 Vina 的 Windows 可执行文件。[Vina 发布页](https://github.com/ccsb-scripps/AutoDock-Vina/releases/tag/v1.2.7) · [Open Babel 文档](https://openbabel.org/docs/) · [PyMOL 命令参考](https://pymol.org/pymol-command-reference/)

### 1. 准备结构和输入文件

从原始晶体结构中保留 A 链蛋白，去掉水、NAG、EDO、NO3 和晶体配体作为刚性受体。另存 A 链的晶体配体 E20 604，供 RMSD 比较。对接配体使用该实例的 SDF 转换为 PDBQT，以保留用于识别配体键级的输入信息。原始结构的下载入口、PyMOL 选择语句和 Open Babel 转换命令都在结构预处理说明里。[结构预处理](prep/README.md)

仓库已提供 [受体 PDBQT](docking/receptor.pdbqt) 和 [配体 PDBQT](docking/ligand.pdbqt)。可从第 2 步直接复现对接，或先按预处理说明生成输入文件。

### 2. 运行 Vina

搜索框的中心是晶体配体 28 个重原子的几何中心，对 X、Y、Z 坐标分别取算术平均值，约为 `(-14.108, -43.833, 27.670)` Å。箱体边长均为 24 Å。搜索强度 `exhaustiveness` 为 8，随机种子 `seed` 为 2027。[对接配置](docking/vina_4ey7.txt)

在**仓库的副本**中运行下面的命令，保留本仓库附带的结果。先在 PowerShell 进入副本的根目录，把第一行路径换成 Vina 的实际位置。`--config` 读取配置文件，`Tee-Object` 同时在终端显示输出并保存本次运行的日志。

```powershell
$vinaExe = 'C:\path\to\vina_1.2.7_win.exe'
Set-Location .\docking
& $vinaExe --config .\vina_4ey7.txt | Tee-Object -FilePath .\vina_4ey7_reproduced.log
```

Vina 将姿势写入 `4EY7_E20_docked.pdbqt`。配置里的输入和输出文件名都是相对路径，所以运行时须位于 `docking/`。[提交的对接姿势](docking/4EY7_E20_docked.pdbqt) · [原始运行日志](docking/vina_4ey7.log)

### 3. 计算晶体姿势与预测姿势的 RMSD

在 PowerShell 的 `docking/` 目录运行以下命令。`obabel` 用 `-f 1 -l 1` 提取第一个模型，即 Vina 第 1 名，将它保存为 PyMOL 绘图和 RMSD 比较所用的 PDB。`obrms` 的第一个文件是实验晶体姿势，第二个文件是刚提取的预测姿势。

```powershell
conda run -n igem-vina obabel .\4EY7_E20_docked.pdbqt -O .\4EY7_E20_mode1.pdb -f 1 -l 1
conda run -n igem-vina obrms ..\prep\4EY7_A_E20_reference.pdb .\4EY7_E20_mode1.pdb
```

`obrms` 输出 `0.347831` Å。计算时保留两个姿势在同一受体坐标系中的位置，没有使用 `-m` 做重新拟合。Vina 日志里的 `rmsd l.b.` 和 `rmsd u.b.` 以同一次运行的第 1 名预测姿势为基准，所以第 1 名那一行是 0。

### 4. 用 PyMOL 渲染三张图

回到仓库根目录。在 PowerShell 运行下方命令。`-c` 使用命令行模式，`-q` 简化启动输出。脚本用光线追踪输出白底渲染图到 `pymol_renders/`。

```powershell
conda run -n igem-pymol-oss pymol -cq pymol/make_figures.pml
```

也可以新开一个 PyMOL 窗口，在 PyMOL 的 `PyMOL>` 命令行用 `cd` 进入仓库根目录，再输入 `@pymol/make_figures.pml`。脚本会初始化当前 PyMOL 会话。下方三张定稿图包含后期加入的标题、图例和图注，图 1 和图 2 的定稿还使用了在界面中微调的视角。[PyMOL 脚本](pymol/make_figures.pml)

## 结果图

![人乙酰胆碱酯酶 A 链及其晶体配体](figures/figure_1_overview.png)

**图 1.** 紫色丝带是 4EY7 的 A 链，橙色棒状模型显示多奈哌齐在蛋白质中的实验结合位置。

![实验晶体姿势与 Vina 第一名的叠合](figures/figure_2_overlay.png)

**图 2.** 同一受体坐标系下，橙色晶体姿势与蓝色 Vina 第 1 名姿势的 28 个重原子对应比较，RMSD 为 0.348 Å。

![多奈哌齐结合口袋中的四个附近残基与候选氢键](figures/figure_3_pocket.png)

**图 3.** 橙色多奈哌齐周围标出 Trp86、Trp286、Phe295 和 Tyr337，紫色虚线标出 Phe295 主链 N 与配体 O24 之间约 2.94 Å 的候选氢键。

## 考核问题

### 1. 重对接实际验证什么？

重对接检验的是，给定这套受体结构、配体预处理方法和搜索设置，Vina 能否找回已有晶体结构中的配体姿势。先把配体从受体结构中取出，再让 Vina 在实验结合位点周围搜索并给候选姿势排序。我用最高排名姿势与实验姿势的重原子 RMSD 衡量二者在同一个受体坐标系里的偏差。这个结果只支持对 4EY7–多奈哌齐体系的姿势复现判断，结合强度和对其他分子的预测能力需要各自验证。

### 2. RMSD 是多少？复现成功了吗？

Vina 第 1 名姿势相对晶体姿势的重原子 RMSD 为 **0.348 Å**。按题目采用的 **RMSD 小于 2 Å** 的判据，本次复现成功。

### 3. 哪一步最耗时，最后怎么解决？

花较多时间的是配置绘图环境和导出图片。最初用的 PyMOL 评估版导出的图带有水印，然后我就在单独的环境中装好开源版 PyMOL，再重新加载结构并用光线追踪导出白底图。
