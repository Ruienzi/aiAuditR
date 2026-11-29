# 「证据」层：从 git 提交史提取证据（提交日期 + 增删行数）
#
# 设计要点：git 输出只取「日期 / hash / 增删数字」三类 ASCII 内容，
# 中文一律不经过 git 命令，规避编码问题。

#' 取提交日期
#'
#' 用 `git show` 取某 commit 的提交日期（ASCII，无编码问题）。
#'
#' @param repo_path 仓库路径（含 `.git`）。
#' @param hash 提交 hash；空或 NA 时返回 `NA_character_`。
#' @return 提交日期字符串；取不到时返回 `NA_character_`。
#' @export
commit_date <- function(repo_path, hash) {
  if (is.na(hash) || !nzchar(hash)) return(NA_character_)
  out <- tryCatch(
    system2("git", c("-C", repo_path, "show", "-s", "--format=%ci", hash),
            stdout = TRUE),
    error = function(e) character(0)
  )
  if (length(out) == 0) return(NA_character_)
  out[1]
}

#' 取提交增删行数
#'
#' 用 `git show --numstat` 汇总某 commit 的新增/删除行数（数字，无编码问题）。
#'
#' @param repo_path 仓库路径（含 `.git`）。
#' @param hash 提交 hash；空或 NA 时返回 `c(added = NA, deleted = NA)`。
#' @return 命名向量 `c(added = , deleted = )`。
#' @export
commit_diff <- function(repo_path, hash) {
  if (is.na(hash) || !nzchar(hash)) return(c(added = NA, deleted = NA))
  out <- tryCatch(
    system2("git", c("-C", repo_path, "show", "--numstat", "--format=", hash),
            stdout = TRUE),
    error = function(e) character(0)
  )
  if (length(out) == 0) return(c(added = 0, deleted = 0))
  added <- 0; deleted <- 0
  for (line in out) {
    p <- strsplit(line, "\t", fixed = TRUE)[[1]]
    if (length(p) < 2) next
    a <- suppressWarnings(as.numeric(p[1]))
    d <- suppressWarnings(as.numeric(p[2]))
    if (is.na(a)) a <- 0
    if (is.na(d)) d <- 0
    added <- added + a
    deleted <- deleted + d
  }
  c(added = added, deleted = deleted)
}
