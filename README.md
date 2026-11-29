# aiAuditR

AI 辅助学位论文写作的留痕审计 R 包，实现「声明—证据—判定」框架。

> 把散落在 `git` 命令行里的过程证据，编译成一份导师与评审「能读、能打印、能放进答辩附录」的合规审计报告。

## 框架对应（包结构 = 论文框架）

| 环节 | 落点 | 函数 |
|---|---|---|
| 声明 Declaration | frontmatter `ai-usage` 七要素 | `read_ai_usage()` / `extract_frontmatter()` |
| 证据 Evidence | git 提交史（`commit` 锚点回链） | `commit_date()` / `commit_diff()` |
| 判定 Adjudication | 白盒三态规则 | `read_rules()` / `judge_ai_usage()` / `verdict_badge()` |

## 安装

```r
install.packages("path/to/aiAuditR", repos = NULL, type = "source")
```

依赖仅 `yaml`，其余 base R。

## 用法

**命令行渲染报告**（一行出报告）：

```bash
quarto render \
  "$(Rscript -e 'cat(system.file("templates","ai-audit-report.qmd",package="aiAuditR"))')" \
  -P repo_path:/path/to/thesis -P thesis_qmd:index.qmd
```

**R 内直接调用**：

```r
library(aiAuditR)
rep <- build_report("/path/to/thesis", "index.qmd")
rep$usage   # 数据框，含 verdict / date / added / deleted 列
```

## 三态判定（白盒）

| 判定 | 条件 |
|---|---|
| 辅助 assist | 用途命中该环节「可用」清单（《指南》第 5 条） |
| 禁止 forbid | 用途命中该环节「禁止」清单（《指南》第 6 条） |
| 待确认 ambiguous | 横切模糊项（润色/翻译/改写/降重）或规则表未覆盖 |

只判「环节落区」，不判「声明真假」。

## 一个诚实的边界

本报告是「留痕的整理」，不是「检测的替代」——`git log` 只能证明「提交了」，不能证明「这次提交真是 AI 生成的」。检测在事后猜真假（标准不一），本报告在源头做留痕（规则白盒）。

## Windows 编码注意事项

中文 Windows 默认 locale 非 UTF-8，渲染报告时有两个已知坑，按下面处理即可：

1. **`<U+XXXX>` 转义**：R 代码块输出的中文变成 `<U+68B3>` 之类的字面文本。在报告模板的 setup chunk 里加 `Sys.setlocale("LC_CTYPE", "Chinese")` 即可正常显示。
2. **代码块泄漏到报告**：加 `knitr::opts_chunk$set(echo = FALSE, warning = FALSE, message = FALSE)` 隐藏源码。

另外，模板文件用 `.qmd` 扩展名经 `rmarkdown::render()` 渲染时不会触发 knitr 执行（会原样输出代码块）；请用 `.Rmd` 扩展名，或直接用 Quarto 渲染（Quarto 需 R 在 PATH 中）。

包源码与测试均保持纯 ASCII：中文标签从 `ai-audit-rules.yaml` 读入，测试中的中文用 `\uXXXX` 转义并以 `writeBin()` 写 UTF-8 字节，因此在任何 locale 下测试皆可通过。
