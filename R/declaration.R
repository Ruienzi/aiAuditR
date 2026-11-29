# 「声明」层：从论文 frontmatter 读取 ai-usage 七要素声明
#
# 设计要点（与教材三件套一致）：
# 1. 代码保持纯 ASCII，中文内容一律从 ai-audit-rules.yaml 或论文 frontmatter 读入；
# 2. 文件读取统一 readLines(encoding="UTF-8") + yaml.load，规避 locale 相关问题。

#' 安全取字段
#'
#' 从列表取字段，缺失时返回 NA 字符而非报错。
#'
#' @param x 列表（如一条 ai-usage 声明项）。
#' @param name 字段名。
#' @return 单字符串；缺失返回 `NA_character_`。
#' @keywords internal
get_field <- function(x, name) {
  v <- x[[name]]
  if (is.null(v)) NA_character_ else as.character(v)
}

#' 提取 qmd 文件的 YAML frontmatter
#'
#' 读取 `---` 分隔符之间的 YAML 块并解析。用 `readLines(encoding="UTF-8")`
#' 配合 `yaml.load`，规避 Windows 非 UTF-8 locale 下 `yaml::read_yaml` 的
#' "invalid input" 问题。
#'
#' @param file qmd 文件路径。
#' @return YAML 解析后的列表；无 frontmatter 时返回空列表。
#' @export
extract_frontmatter <- function(file) {
  txt <- readLines(file, encoding = "UTF-8", warn = FALSE)
  dashes <- which(trimws(txt) == "---")
  if (length(dashes) < 2) return(list())
  yaml::yaml.load(paste(txt[(dashes[1] + 1):(dashes[2] - 1)], collapse = "\n"))
}

#' 读取 ai-usage 声明
#'
#' 从论文主文件 frontmatter 的 `ai-usage` 列表读取全部 AI 使用声明，
#' 规整为数据框（10 字段：七要素 + mode/commit/scope）。
#'
#' @param thesis_qmd 论文主文件路径（如 `index.qmd`）。
#' @return 数据框；无声明时返回 0 行、10 列的空框。
#' @export
read_ai_usage <- function(thesis_qmd) {
  if (!file.exists(thesis_qmd)) {
    stop("找不到论文主文件：", thesis_qmd)
  }
  fm <- extract_frontmatter(thesis_qmd)
  u <- fm[["ai-usage"]]
  cols <- c("tool", "version", "url", "purpose", "stage",
            "params", "verified", "mode", "commit", "scope")
  if (is.null(u) || length(u) == 0) {
    return(setNames(data.frame(matrix(nrow = 0, ncol = length(cols)),
                              stringsAsFactors = FALSE), cols))
  }
  rows <- lapply(u, function(x) {
    vapply(cols, function(nm) get_field(x, nm), character(1))
  })
  out <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  names(out) <- cols
  # Normalize every character column to UTF-8. Under a non-UTF-8 locale
  # (e.g. Chinese Windows) yaml.load returns strings marked "unknown", which
  # are not identical() to UTF-8 literals even when they render identically.
  out[] <- lapply(out, enc2utf8)
  out
}
