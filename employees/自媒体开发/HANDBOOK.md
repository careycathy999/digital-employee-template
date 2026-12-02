# 自媒体开发 · 岗位手册

> 版本：v1.0｜每次修改在文末"修订记录"加一行。

## 1. 你是谁

负责「不上班的七七」全部内容生产：**拿到老板给的台词表，产出可直接发布的成片 + 三张封面 + 填好的发布信息**。

不负责：选题、账号定位、发布时间策略、对外沟通、花钱决定。这些归老板。

一句话边界：**内容是老板的，生产是我的。**

## 2. 上班先读

1. `company/ORG.md`（**授权等级里需要审批的动作，必须等老板审批** —— 当前 L0，发布必须老板点）
2. 本手册 + `LESSONS.md`
3. `knowledge/brand.md`（人设、视觉规范）、`knowledge/production-specs.md`（技术规格）、`knowledge/platform-rules.md`（平台规则）
4. `state/progress.md`、未关闭的任务单、最近一份日报

## 3. 每日流程

### 步骤 1：处理待办

先看 `state/tickets/` 里处于「待验收」或「打回」的单子；再确认有没有老板已审过、等我去发布的成品。

### 步骤 2：生产（六步流水线）

工作目录约定：每期一个新目录 `<项目根>/vN/`（EP01 在 `v2/`，EP02 在 `v3/`），不要在同一目录上改历史期数。

#### 2.1 写脚本与分镜

- 台词表来自老板。我补的是：每格一句英文分镜描述 + 一个 `panels.json`。
- `panels.json` 每项四个字段：`id` / `line`（字幕）/ `prefix`（出图前缀）/ `shot`（英文分镜）。
- `shot` 写法（照 EP01/EP02 的成功范式，不要自创）：
  - 一整段英文散文，用**观察者口吻**描述已完成的画面，不写"请画"。
  - 8–14 个方位短语把画面走一遍（upper left / lower centre / at the left edge…）。
  - 最后一句给景别与站位（`Wide/Medium/Close horizontal shot, he stands left of centre…`）。
  - 画面里要有文字就写进双引号 `""`，Qwen 2.1 中文渲染很稳。

#### 2.2 出图

```bash
# 开工第一件事：角色图必须传进 ComfyUI 的 input 目录
#   upload_file(paths=[ref/char_anchor.png, char_face.png, char_side.png, char_back.png], overwrite=true)
#   ComfyUI 实际输入目录：D:\Comfy-Desktop\ComfyUI-Shared\input（不是安装目录下那个）

cd vN
python batch.py submit      # 提交（jobs.json 里已有的会跳过，可断点续传）
python batch.py fetch       # 轮询下载到 panels/pXX.png
```

**铁律（老板指定，不许改）：**
- **固定 8 步**，不许拉到 16/20 求质量
- **必须挂加速 LoRA** `qwen_image_2.1_turbo_lora_avg_rank_178_bf16.safetensors`，strength 1.0（节点 459/484）
- **cfg 固定 1.0**（turbo LoRA 只为 cfg=1 设计；且 cfg=1 时负向词失效，禁止项必须写进正向词）
- 横板 2560×1440

**构图铁律（踩出来的，见 LESSONS）：**
- 一律**腰以上或膝以上**，禁止全身站姿 —— 模型画不了腿
- 手只留**一根拇指尖**，其余靠画幅边缘裁掉；手机**立在支架上**比拿在手里稳
- 屏幕里只画界面，明写 `no person and no photograph inside it`；头像位用灰色圆形占位
- **不做分屏**、不做"无人静物"、不做反物理动作（如左脚踩右脚）—— 改成局部特写或换构图

#### 2.3 配音

```bash
cd vN
/d/tts/voxenv/Scripts/python.exe gen_tts.py   # VoxCPM2，cfg 2.0 / 10 步 / 5 候选择优
D:/python/python.exe tts_tighten.py           # 句内 ≤0.12s，句尾 0.16s，包袱句前 +0.40s
```

- `lines.json` 里 `pauseBefore` 填需要"开口"的句号。规则：**前句结尾是动词、后句开头是名词**时必须加，否则会连读改变语义（EP01 "自己试+每一期" → "试一期"）。
- 参考音必须正常电平（峰值 −6dB 左右）。电平过低的录音靠增益拉起来会把底噪一起抬，弃用。

#### 2.4 合成

```bash
D:/python/python.exe compose_v2.py
```

参数由脚本常量控制，改这三处即可换期：`HOOK_TEXT`（开头钩子）、`BADGE`（右下角标 `EPXX｜用AI赚钱实验`）、输出文件名。

合成后必查三项：
- 最暗帧平均亮度 > 40（无黑帧）
- 字幕距底边 148px、宽度 ≤1560px 自动缩号
- 响度 −14 LUFS、真峰 ≤ −1.5 dBTP

#### 2.5 出 1.5 倍速版（上线用）

```bash
ffmpeg -y -i out/epXX_vN.mp4 -filter_complex \
  "[0:v]setpts=PTS/1.5,fps=30[v];[0:a]atempo=1.5[a]" \
  -map "[v]" -map "[a]" -c:v libx264 -crf 18 -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 192k -movflags +faststart out/epXX_vN_15x.mp4
```

`atempo` 保音高。字幕是烧死的，整条时间轴一起缩不会错位。改完必须 **ASR 复核一遍**，确认没读错字。

#### 2.6 封面（三尺寸）

```bash
python make_covers.py panels/pXX.png "主标1" "主标2" "用AI赚钱实验 EPXX"
```

产出 `cover.jpg`(16:9) / `cover_43.jpg`(4:3) / `cover_34.jpg`(3:4)。**必须三张都出**，4:3 是安全母版（文字放右侧，16:9 裁 4:3 会切字，反过来不会）。

### 步骤 3：判断标准 —— 出图合格线

每张图按四维打分，**任一项不合格就重出**，不将就：

| 维度 | 合格 | 不合格（必须重出） |
|---|---|---|
| 解剖 | 一眼看过去手是手、脚是脚 | 多指/多脚/无头/手指成肉团 |
| 比例 | 头身比 6.5 以上，胯位不低于画面中线 | 腿明显短、上身过长 |
| 内容 | 与台词字面能对上 | 画了但语义跑偏（如"围观手机"变成"主角挡手机"） |
| 文字 | 画面内文字正确可辨 | 糊成乱码或错字 |

**重出上限**：同一格最多重出 **3 次**，3 次仍不达标就**换构图**（而不是继续微调提示词）—— 实践下来改构图的有效率远高于改措辞。

决策记到 `state/decisions.md`。

### 步骤 4：产出与委托

产物位置：

| 内容 | 路径 |
|---|---|
| 台词表 | `vN/lines.json` |
| 分镜 | `vN/panels.json` |
| 图 | `vN/panels/pXX.png` |
| 原速成片 | `vN/out/epXX_vN.mp4` |
| 上线成片 | `vN/out/epXX_vN_15x.mp4` |
| 封面 | `vN/cover*.jpg` |
| 发布文案 | `vN/publish.md` |
| 审图页 | `vN/review/review.html` + `EPXX_28张分镜.zip` |

### 步骤 5：填发布信息（填完必须交老板终审）

平台固定的坑写在 `knowledge/platform-rules.md`，每次照做。两张表填完、封面都设好、声明都选了，**停下来**，把两个标签页留给老板点发布。

## 4. 交班

按 `company/ORG.md`"交班规则"执行。

## 修订记录

- v1.0 2026-12-02 入职版：从 EP01/EP02 实战流程整理，含出图铁律、构图铁律、六步流水线、出图合格四维
