# 组装：汇总报告所需全部数据（声明 + 证据 + 判定）

#' 组装报告数据
#'
#' 读声明、取 git 证据、做三态判定，返回报告模板所需的全部数据。
#'
#' @param repo_path 仓库路径（含 `.git`）。
#' @param thesis_qmd 论文主文件路径（相对 repo_path，读 frontmatter 的 ai-usage）。
#' @param rules_file 规则表 YAML 路径；默认用包内置规则表。
#' @return 列表 `list(rules = , usage = )`；usage 含 verdict/date/added/deleted。
#' @export
build_report <- function(repo_path, thesis_qmd,
                         rules_file = system.file("rules", "ai-audit-rules.yaml",
                                                  package = "aiAuditR")) {
  rules <- read_rules(rules_file)
  usage <- read_ai_usage(file.path(repo_path, thesis_qmd))
  usage <- judge_ai_usage(usage, rules)

  if (nrow(usage) == 0) {
    usage$date <- character(0)
    usage$added <- integer(0)
    usage$deleted <- integer(0)
  } else {
    dates <- vapply(usage$commit, function(h) commit_date(repo_path, h),
                    character(1))
    diffs <- t(vapply(usage$commit, function(h) commit_diff(repo_path, h),
                      numeric(2)))
    usage$date <- dates
    usage$added <- diffs[, 1]
    usage$deleted <- diffs[, 2]
  }
  list(rules = rules, usage = usage)
}
