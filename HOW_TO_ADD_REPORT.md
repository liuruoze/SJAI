# 如何新增一条研讨班报告

报告库由 `src/content/reports/` 目录下的 Markdown 文件驱动。新增一条报告 = 新建一个 `.md` 文件。

## 步骤

1. 在 `src/content/reports/` 下新建文件，例如 `2026-11-06-01.md`。
2. 复制下面的模板，替换字段内容。
3. 保存后提交；构建时 Astro 会自动读取，Pagefind 自动重建索引。

## 模板

```markdown
---
title: "论文标题"
date: "2026-11-06"
category: "强化学习"
speaker: "SJAI 本科生 / DRSL 成员"
publicName: false
paperUrl: ""
slidesUrl: ""
summary: "一句话说明：这篇论文解决什么问题、怎么解决、结论与局限。"
tags: ["强化学习", "策略优化"]
sample: false
# 以下为英文界面可选字段（缺省时英文模式回落到中文）
titleEn: "English title"
categoryEn: "Reinforcement Learning"
summaryEn: "One-sentence summary in English."
tagsEn: ["Reinforcement Learning", "Policy Optimization"]
---
```

## 字段说明

| 字段 | 必填 | 说明 |
|---|---|---|
| `title` | 是 | 论文标题或报告主题 |
| `date` | 是 | 报告日期 `YYYY-MM-DD` |
| `category` | 是 | 方向：强化学习 / 多智能体 / 视觉 / 大模型与代码智能 |
| `speaker` | 是 | 默认 `SJAI 本科生 / DRSL 成员`，**不要写真实姓名** |
| `publicName` | 是 | 恒为 `false`。仅在本人书面同意后由管理员改为 `true` 并填真实姓名 |
| `paperUrl` / `slidesUrl` | 否 | 论文原文或讲解材料链接；无则留空或删除该行 |
| `summary` | 是 | 一句话摘要 |
| `tags` | 是 | 标签数组，用于筛选 |
| `sample` | 是 | 真实报告填 `false`；示例填 `true`。一旦存在至少一条真实报告，示例卡片会自动隐藏 |
| `titleEn` / `summaryEn` / `categoryEn` / `speakerEn` | 否 | 英文界面文案；缺失时英文模式回落到中文 |
| `tagsEn` | 否 | 与 `tags` 按位置一一对应的英文标签数组；缺失项回落中文 |

## 隐私红线

- 未经本人书面同意，不得公开在读本科生的真实姓名、学号、联系方式。
- `publicName` 默认为 `false`，这是保护成员的默认安全值。
- 不要上传试卷、评分表、签到表、组会工时表等内部资料到本仓库。
