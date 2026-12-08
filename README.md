# 数字员工 · 通用模板

把“员工”写成文件：任何新会话、任何 agent，读完手册和状态就能接着上一班干活。
适用于任何业务（小红书店铺、AI 视频、自媒体、外包接单……），从本模板复制一份再改。

## 目录

| 路径 | 内容 |
|---|---|
| `company/ORG.md` | 公司目标、岗位、协作流程、授权等级、交班规则 |
| `employees/<岗位>/HANDBOOK.md` | 岗位手册：怎么做 |
| `employees/<岗位>/LESSONS.md` | 经验库：学到了什么 |
| `knowledge/` | 共享知识：平台规则、品牌定位、对标对象 |
| `knowledge/products/` | 产品说明：卖点、怎么用、常见问题（答疑用） |
| `state/` | 业务状态：做到哪了（任务单、日报、业务数据） |
| `.agents/skills/<岗位>/SKILL.md` | agent 入口：你是谁、先读什么 |

**原则：手册写“怎么做”，状态写“做到哪了”，经验写“学到了什么”，三者不混写。**

## 开一个新业务

1. 在 GitHub 上用本仓库创建新仓库（Use this template）。
2. 在新会话里发：

```
请阅读本仓库的 README.md 和 company/ORG.md，帮我初始化一个新业务：<一句话描述业务>。
1. 问我业务目标、需要哪些岗位、每个岗位做什么、哪些动作必须我审批。
2. 按我的回答填好 company/ORG.md；每个岗位复制 employees/_role 和 .agents/skills/_role 并改名填写；
   在 knowledge/ 和 state/ 建好该业务需要的文件；已有产品按 knowledge/products/_product.md 各写一份产品说明。
3. 删掉 _role 模板目录，开 PR 给我审。
```

## 已有会话“入职”

已经在别的会话里跑通的工作，在那个会话里发：

```
请阅读 <本仓库链接> 的 README.md、company/ORG.md 和 employees/<岗位>/HANDBOOK.md。
从现在起你是「<岗位>」。把你在本会话里跑通的流程、判断标准、踩过的坑、当前进度，
按仓库分类写进去（流程 → HANDBOOK，经验 → LESSONS，规则 → knowledge，进度 → state），
拿不准的先问我，改完开 PR 给我审。
```

## 唤醒员工

```
你是<岗位>，按 .agents/skills/<岗位>/SKILL.md 上班。
```
