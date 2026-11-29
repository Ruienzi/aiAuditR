# 「判定」层：读白盒规则表 + 三态判定 + 状态码转徽标

#' 读取白盒规则表
#'
#' 读取 `ai-audit-rules.yaml`。默认用包内置规则表（`system.file`），
#' 也可传入各校增补后的自定义规则表。
#'
#' @param rules_file 规则表 YAML 路径；默认取包内置 `rules/ai-audit-rules.yaml`。
#' @return 规则列表（stages / ambiguous_keywords / labels）。
#' @export
read_rules <- function(rules_file = system.file("rules", "ai-audit-rules.yaml",
                                                package = "aiAuditR")) {
  txt <- paste(readLines(rules_file, encoding = "UTF-8", warn = FALSE),
               collapse = "\n")
  yaml::yaml.load(txt)
}

#' 三态判定（白盒）
#'
#' 对每个 ai-usage 声明项的 stage + purpose 做三态判定，返回 ASCII 状态码：
#' `assist`（辅助）/ `forbid`（禁止）/ `ambiguous`（待确认）。
#' 优先级：横切模糊项 > 禁止 > 辅助，命中即停；规则表未覆盖判待确认。
#' 只判「环节落区」，不判「声明真假」。
#'
#' @param usage [read_ai_usage()] 返回的数据框。
#' @param rules [read_rules()] 返回的规则列表。
#' @return 在 `usage` 上追加 `verdict` 列的数据框。
#' @export
judge_ai_usage <- function(usage, rules) {
  if (nrow(usage) == 0) {
    usage$verdict <- character(0)
    return(usage)
  }
  amb <- rules$ambiguous_keywords
  stages <- rules$stages
  verdict <- character(nrow(usage))
  for (i in seq_len(nrow(usage))) {
    st <- usage$stage[i]
    pu <- ifelse(is.na(usage$purpose[i]), "", usage$purpose[i])
    # ① 横切模糊项 → ambiguous
    if (any(vapply(amb, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "ambiguous"; next
    }
    # ② 找 stage 对应规则
    hit <- Filter(function(s) identical(s$stage, st), stages)
    if (length(hit) == 0) { verdict[i] <- "ambiguous"; next }
    h <- hit[[1]]
    # ③ 禁止
    if (any(vapply(h$forbid, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "forbid"; next
    }
    # ④ 辅助
    if (any(vapply(h$assist, function(k) grepl(k, pu, fixed = TRUE), logical(1)))) {
      verdict[i] <- "assist"; next
    }
    verdict[i] <- "ambiguous"
  }
  usage$verdict <- verdict
  usage
}

#' 状态码转徽标
#'
#' 把 ASCII 状态码（assist/forbid/ambiguous）转成中文徽标（从规则表 labels 读取）。
#'
#' @param v 状态码字符向量。
#' @param labels 规则表的 `labels` 列表。
#' @return 中文徽标字符向量。
#' @export
verdict_badge <- function(v, labels) {
  m <- labels$verdict_badge
  unname(vapply(v, function(x) ifelse(x %in% names(m), m[[x]], x), character(1)))
}
