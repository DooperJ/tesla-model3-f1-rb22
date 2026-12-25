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
- **前后轮区分**：前轮开放式碗状轮毂，后轮百叶罩盖，四轮随车速正常旋转。

---

## 灯光与动作映射

### 车灯信号

| 原车信号 | F1 模型表现 |
| --- | --- |
| **日行灯（DRL）** | 前翼端板前缘白色 LED 灯条 |
| **大灯 / 示宽灯** | 前翼端板白色灯条 + 地面前照光锥；车尾中央椭圆灯与尾翼双端板暗红常亮 + 尾部地面红光投影 |
| **刹车灯** | 车尾中央椭圆红灯 + 尾翼双端板竖条红灯 + **四轮内部发红发热刹车盘** |
| **转向灯 / 双闪** | 前/侧：左右后视镜外侧琥珀色灯；后：尾翼对应侧端板灯带上段（40%）琥珀色 |
| **前雾灯** | 前翼左右端板下方白光灯 |
| **后雾灯** | 车尾中央灯 + 尾翼双端板红光 **1 Hz 周期脉冲闪烁**（F1 雨灯效果） |
| **倒车灯** | 尾翼双端板灯带下段（21%）冰白色 + 车尾地面冰白色光斑 |

> 尾翼端板灯带同时亮起时，从上到下分层显示：**转向灯（40%）：刹车灯（40%）：倒车灯（20%）**。

### 车身操作

| 原车操作 | F1 模型表现 |
| --- | --- |
| **前备箱开 / 关** | 前翼左右襟翼主动空力偏转（21°） |
| **后备箱开 / 关** | 尾翼上层襟翼主动空力翻转（DRS / X-Mode） |
| **四扇车门开 / 关** | 对应车轮向外水平拔出（进站换胎效果），轮下阴影同步跟随；关门复位 |
| **充电** | 充电桩与充电线挂载于车尾左侧机身侧上方（兼容 V4 / V3 / 家充 / 便携充） |
| **车窗 / 后视镜折叠 / 除霜** | 无可见变化（保留原节点防止车机脚本报错） |

---

## 适用前提

- **车机硬件**：**仅限 Intel Atom（MCU2）车机**，不适用于 AMD Ryzen（MCU3）车机。
- **车型**：Tesla Model 3（`load_ego:MODEL_3`，加载 `res://Ego/3/Model_3.tscn`）。
- **轮毂配置**：`PINWHEEL_18`（加载 `res://Ego/Wheels/Wheel_Pinwheel.tscn`；其它轮毂配置未覆盖，需自行参考替换对应 `.tscn`）。
- **车机引擎**：Godot **3.2.2** 运行时的 `ap_visualization.zip`。
  - 已验证基准原包 SHA-256：`de19bdb307f9d75a5684745602d7da0356d2a789592e6d827d0462460f74bcce`
  - 若你的车机固件版本不同（原包 SHA-256 不一致），只要场景路径与 Godot 3.2.2 格式兼容通常也可工作，但请务必先做好备份再测试。
- **权限**：需自行具备车机 root SSH 权限（能读写 `/home`、执行 `mount --bind` 及 `sv restart apviz`）。

---

## 安装说明

> [!CAUTION]
> 请务必在**驻车（P 挡）**状态下操作。车机 `/usr` 分区默认只读，**请勿直接覆写原厂文件**，本方案采用 `mount --bind` 无损挂载覆盖，随时可卸载还原。

### 1. 获取原车资产包

从车机复制原版 `/usr/tesla/UI/assets/ap_visualization.zip` 到电脑本地，并记录其 `sha256sum` 校验值（建议顺手保留一份原包备份）。

### 2. 将 `resources/` 合并进原版 `ap_visualization.zip`

在电脑上基于原版 `ap_visualization.zip` 副本生成新包（例如 `ap_visualization_rb22.zip`），将本仓库 `resources/` 下的所有文件写入 zip 根目录：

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

### 3. 上传并 `mount --bind` 生效

1. **上传新包到车机可写目录**（如 `/home/apviz_backup/ap_visualization_rb22.zip`）：
   - 先确认 `/home` 有足够剩余空间（> 200 MB）。
   - 推荐先在车机上 `cp /usr/tesla/UI/assets/ap_visualization.zip /home/apviz_backup/ap_visualization_rb22.zip`，再用 `rsync` 从电脑增量同步，可把实际传输量从 ~125 MB 降到 ~5 MB。
   - 核对车机上新包的 `sha256sum` 与电脑端完全一致，并确保权限为 `root:root 0644`：
     ```bash
     chown root:root /home/apviz_backup/ap_visualization_rb22.zip
     chmod 644 /home/apviz_backup/ap_visualization_rb22.zip
     ```
2. **使用 `mount --bind` 覆盖原厂路径**（不要修改原文件）：
   - 如果之前已经挂载过旧版本，先卸载：
     ```bash
     umount -l /usr/tesla/UI/assets/ap_visualization.zip
     ```
   - 挂载新包：
     ```bash
     mount --bind /home/apviz_backup/ap_visualization_rb22.zip /usr/tesla/UI/assets/ap_visualization.zip
     ```
3. **重启 `apviz` 服务**（只需重启可视化进程，**不要重启整台车机**）：
   ```bash
   sv restart apviz
   ```
   > [!NOTE]
   > 车机重启后 `mount --bind` 会自动失效并恢复原厂模型；如需持久化，需自行在车机启动流程中重新挂载。
4. **检查日志验证加载结果**：
   等待几秒待新进程拉起后，查看最新日志：
   ```bash
   tail -n 100 /var/log/apviz/current
   ```
   - 应能看到新时间戳下的 `Loading ego model:res://Ego/3/Model_3.tscn` 与正常出帧日志（`drawn frames` / `avg frame rate`）；
   - 不应出现 `failed to find ego/model` 或 `Ego/F1` / `.import/F1_` 相关的资源加载报错。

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

由于全程采用 `mount --bind`、原厂文件未被改动，还原非常安全快捷：

- **立即还原**（无需重启车机）：
  ```bash
  umount -l /usr/tesla/UI/assets/ap_visualization.zip && sv restart apviz
  ```
- **或直接重启车机**：`bind mount` 会自动失效，恢复原厂模型。

---

## 免责声明

- 本项目为个人非商业车迷自制 Mod，仅供学习与技术研究。
- 本项目与 Tesla, Inc.、Red Bull Racing 及涂装中出现的任何品牌均无任何官方关联。
- 修改车机系统文件存在风险，操作前请充分理解步骤并自行承担相关后果。
