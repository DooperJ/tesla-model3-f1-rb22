# Tesla Model 3（Intel Atom 车机）AP 可视化自车模型：F1 RB22（v1.1）

> [!IMPORTANT]
> **仅适用于 Intel Atom（MCU2）车机的 Tesla Model 3**（不适用于 AMD Ryzen / MCU3 车机及其他车型）。

将 Tesla Model 3（Intel Atom 车机）Autopilot 可视化界面中的自车模型替换为 1:1 比例的 2026 规则 F1 赛车（Red Bull RB22）。

本仓库仅提供需要**替换与新增的增量资源文件**，不包含任何 Tesla 原厂资产或二进制文件；使用时需将其合并进你本车原版的 `ap_visualization.zip`。

---

## 仓库结构

```text
.
├── README.md
└── resources/                       # 内部路径与 ap_visualization.zip 根目录一一对应（共 54 个文件）
    ├── .import/                     # [新增 5 个] 预编译 S3TC 贴图（隐藏目录，合并时切勿遗漏）
    └── Ego/
        ├── 3/
        │   └── Model_3.tscn         # [替换 1 个] 自车场景装配与动画定义
        ├── Wheels/
        │   └── Wheel_Pinwheel.tscn  # [替换 1 个] 车轮场景定义
        └── F1/                      # [新增 47 个] F1 网格、材质、刹车、脚本与贴图 .import 描述
```

- 总计 **54 个文件**：替换原包 2 个文件，新增 52 个文件，其余原包文件全部保持不变。

---

## 模型特性（v1.1）

- **1:1 真实尺寸**：车长 5.40 m、车宽 1.90 m，自车约 7.9 万三角面（灯光网格另计）。
- **阴影与开门联动**：行车与驻车状态下地面阴影与轮胎对齐；开门动画（车轮外移）时，轮下阴影跟随车轮移动。
- **灯光与动作映射**：
  - 刹车灯、转向灯、倒车灯、日行灯、前后雾灯接入原车灯光节点。
  - 前/后备箱开合联动前翼/尾翼动作。
  - 保留原车脚本所需的节点契约（车门、后备箱、充电口、除霜等）。

---

## 适用前提

- **车机硬件**：**仅限 Intel Atom（MCU2）车机**，不适用于 AMD Ryzen（MCU3）车机。
- **车型**：Tesla Model 3（`load_ego:MODEL_3`，加载 `res://Ego/3/Model_3.tscn`）。
- **轮毂配置**：`PINWHEEL_18`（加载 `res://Ego/Wheels/Wheel_Pinwheel.tscn`；其它轮毂配置未覆盖，需自行参考替换对应 `.tscn`）。
- **车机引擎**：Godot **3.2.2** 运行时的 `ap_visualization.zip`。
  - 已验证基准原包 SHA-256：`de19bdb307f9d75a5684745602d7da0356d2a789592e6d827d0462460f74bcce`
  - 若你的车机固件版本不同（原包 SHA-256 不一致），只要场景路径与 Godot 3.2.2 格式兼容通常也可工作，但请务必先做好备份再测试。
- **权限**：需自行具备车机文件读写及重启 `apviz` 的能力。

---

## 安装说明

> [!CAUTION]
> 请务必在**驻车（P 挡）**状态下操作，并在修改前完成原包备份与校验。

### 1. 备份原车资产包

从车机获取并备份原版 `/usr/tesla/UI/assets/ap_visualization.zip`：

- 在车机上可写且空间充足的位置保留一份备份，同时在电脑本地也保存一份。
- 记录原包的 `sha256sum` 校验值，以及原文件的所有者与权限（如 `ls -la /usr/tesla/UI/assets/ap_visualization.zip`）。

### 2. 将 `resources/` 合并进原版 `ap_visualization.zip`

在电脑上基于原版 `ap_visualization.zip` 副本生成新包，将本仓库 `resources/` 下的所有文件写入 zip 根目录：

- **覆盖** zip 内已有的 2 个文件：
  - `Ego/3/Model_3.tscn`
  - `Ego/Wheels/Wheel_Pinwheel.tscn`
- **新增** zip 内缺失的 52 个文件：
  - `.import/F1_*.stex`（5 个）
  - `Ego/F1/**`（47 个）
- **保持原样**：原包中其余所有文件与目录不要改动。

合并时请注意以下 3 个关键细节：
1. **不要遗漏隐藏目录 `resources/.import/`**（在 Shell 中使用通配符 `*` 容易漏掉点号开头的目录，建议用 Python `zipfile` 或 `zip -r` 从 `resources/` 目录内部打包合并）。
2. **不要在 zip 根目录多套一层 `resources/`**——新 zip 的根目录应直接包含 `.import/`、`Ego/` 等路径。
3. 合并完成后，校验新 zip 完整性（如 `unzip -t` 或 Python `ZipFile.testzip()` 无错误），并确认总条目数比原包正好增加 **52** 个。

### 3. 部署到车机

1. 将合并好的新 `ap_visualization.zip` 传到车机的临时路径。
2. 对比电脑端与车机临时文件的 `sha256sum`，确认传输无损。
3. 替换 `/usr/tesla/UI/assets/ap_visualization.zip`，并保持与原文件一致的所有者与读写权限。
4. 重启 `apviz` 服务。
5. 查看 `/var/log/apviz/current`：
   - 应能看到 `Loading ego model`；
   - 不应出现 `failed to find ego/model` 或本包新增的资源加载报错。

---

## 上车验证建议

- 驻车、行车及两者切换时，阴影是否始终对齐轮胎下方。
- 开关车门时，车轮是否正常复位、轮下阴影是否跟随。
- 刹车、转向、倒车、大灯、雾灯是否与真车状态同步。
- 前/后备箱开关时的前翼、尾翼动作是否正常。
- 充电时充电线与充电桩位置是否正常。
- 实际帧率与流畅度。

---

## 还原原厂

若出现异常或需要恢复原厂模型：

1. 将之前备份的原版 `ap_visualization.zip` 覆盖回 `/usr/tesla/UI/assets/ap_visualization.zip`（保持原所有者与权限）。
2. 用 `sha256sum` 确认与原包校验值一致。
3. 重启 `apviz` 即可。

---

## 免责声明

- 本项目为个人非商业车迷自制 Mod，仅供学习与技术研究。
- 本项目与 Tesla, Inc.、Red Bull Racing 及涂装中出现的任何品牌均无任何官方关联。
- 修改车机系统文件存在风险，操作前请充分理解步骤并自行承担相关后果。
