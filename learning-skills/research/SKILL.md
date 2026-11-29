---
name: research
description: "依据高可信度的一手资料调研问题，并把结论整理成仓库中的 Markdown 文件。适用于用户想调研某个主题、收集文档或 API 事实，或把阅读工作交给后台代理时。"
metadata:
  types: [dev, system, learn, create]
---

Spin up a **background agent** to do the research, so you keep working while it reads.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source.
3. Save it where the repo already keeps such notes; match the existing convention, and if there is none, put it somewhere sensible and say where.
