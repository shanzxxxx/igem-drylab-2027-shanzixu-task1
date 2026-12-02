# 4EY7 结构预处理

## 1. 下载晶体结构和配体实例

- 从 4EY7 页面下载 PDB 格式的整个结构，保存为 `4EY7.pdb`，供下方 PyMOL 命令读取。[RCSB PDB 4EY7](https://www.rcsb.org/structure/4EY7)
- 对接使用 A 链上的 E20 604。在 RCSB 的配体实例中，它也显示为 `E [auth A]`。这里提供的 `4ey7_E_E20.sdf` 是该实例的 SDF，并包含配体的键连接与键级信息。[配体实例 SDF](4ey7_E_E20.sdf)

## 2. 在 PyMOL 里拆分受体和晶体配体

在提交目录的副本中，把 `4EY7.pdb` 放在根目录，并用 PyMOL 的 `cd` 把当前目录设为该根目录。以下命令在 `PyMOL>` 输入。

```pml
load 4EY7.pdb, source_4ey7
create receptor_clean, source_4ey7 and chain A and polymer.protein and (alt '' or (alt A and resi 381) or (alt B and resi 54+313+525))
alter receptor_clean, alt=''
save prep/4EY7_A_receptor_single.pdb, receptor_clean
select crystal_e20, source_4ey7 and chain A and resn E20 and resi 604
save prep/4EY7_A_E20_reference.pdb, crystal_e20
```

`chain A and polymer.protein` 只保留 A 链蛋白，因而排除了水、晶体配体、NAG、EDO 和 NO3。`alt` 是晶体中原子的替代构象标记。保留没有替代标记的原子，并在有多套坐标的位置选占有率较高的一组（381 用 A，54、313 和 525 用 B）。`alter` 清空保留的替代位置标记，得到单一构象的受体。E20 的 PDB 文件保留晶体坐标，用于绘图和 RMSD 比较。

## 3. 用 Open Babel 生成 PDBQT

在 PowerShell 里从副本的根目录进入 `docking/`，运行以下命令。`-O` 指定输出文件名，`-p 7.4` 按 pH 7.4 处理质子化，`-xr` 输出刚性受体，`-xc` 合并受体的原子片段。配体保留默认可转动键设置。

```powershell
Set-Location .\docking
conda run -n igem-vina obabel ..\prep\4EY7_A_receptor_single.pdb -O .\receptor.pdbqt -p 7.4 -xr -xc
conda run -n igem-vina obabel ..\prep\4ey7_E_E20.sdf -O .\ligand.pdbqt -p 7.4
```

转换工具会为对接文件分配原子类型和电荷。两个命令成功时各报告 `1 molecule converted`。[Open Babel PDBQT 格式说明](https://openbabel.org/docs/FileFormats/AutoDock_PDBQT_format.html)

复核时，从原始 4EY7 重新拆分结构并转换格式，得到的受体 PDBQT 有 38 个极性氢坐标与提交文件中的记录不同。用这套重建输入重跑 Vina，首位评分仍为 −12.17 kcal/mol，重原子 RMSD 仍为 0.348 Å。要直接复现附带日志，可以使用 `docking/` 中保留的原始 PDBQT 输入。
