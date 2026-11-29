test_that("\u4e09\u6001\u5224\u5b9a\uff1aassist / forbid / ambiguous \u4e09\u6001\u9f50\u5168", {
  rules <- read_rules()
  usage <- data.frame(
    tool     = c("ChatGPT", "DeepSeek", "\u6587\u5fc3\u4e00\u8a00"),
    version  = c("4o", "V3", "4.0"),
    url      = rep("https://example.com", 3),
    purpose  = c("\u68b3\u7406 35 \u7bc7\u6587\u732e\u8109\u7edc", "\u76f4\u63a5\u751f\u6210\u7efc\u8ff0\u6b63\u6587", "\u6da6\u8272 3.2 \u8282\u8868\u8ff0"),
    stage    = c("\u6587\u732e\u7efc\u8ff0", "\u6587\u732e\u7efc\u8ff0", "\u8bba\u6587\u64b0\u5199"),
    params   = rep(NA_character_, 3),
    verified = rep(NA_character_, 3),
    mode     = rep(NA_character_, 3),
    commit   = rep(NA_character_, 3),
    scope    = rep(NA_character_, 3),
    stringsAsFactors = FALSE
  )
  out <- judge_ai_usage(usage, rules)
  expect_equal(out$verdict, c("assist", "forbid", "ambiguous"))
})

test_that("\u89c4\u5219\u8868\u672a\u8986\u76d6\u7684\u73af\u8282\u5224\u5f85\u786e\u8ba4", {
  rules <- read_rules()
  usage <- data.frame(
    tool = "X", version = "1", url = "u",
    purpose = "\u67d0\u4e2a\u672a\u8986\u76d6\u7528\u9014", stage = "\u4e0d\u5b58\u5728\u7684\u73af\u8282",
    params = NA, verified = NA, mode = NA, commit = NA, scope = NA,
    stringsAsFactors = FALSE
  )
  out <- judge_ai_usage(usage, rules)
  expect_equal(out$verdict, "ambiguous")
})

test_that("\u7a7a\u58f0\u660e\u8fd4\u56de\u7a7a\u6846\u4e14\u4e0d\u62a5\u9519", {
  rules <- read_rules()
  usage <- data.frame(
    tool = character(0), version = character(0), url = character(0),
    purpose = character(0), stage = character(0), params = character(0),
    verified = character(0), mode = character(0), commit = character(0),
    scope = character(0), stringsAsFactors = FALSE
  )
  out <- judge_ai_usage(usage, rules)
  expect_equal(nrow(out), 0)
  expect_true("verdict" %in% names(out))
})

test_that("read_ai_usage \u8bfb\u53d6 frontmatter \u7684 ai-usage", {
  f <- tempfile(fileext = ".qmd")
  # In a non-UTF-8 locale writeLines() turns CJK into "<U+XXXX>" text.
  # Write UTF-8 bytes explicitly so the YAML parser sees real Chinese.
  lines <- c(
    "---",
    "title: \u6d4b\u8bd5\u8bba\u6587",
    "ai-usage:",
    "  - tool: ChatGPT",
    "    purpose: \u68b3\u7406\u6587\u732e",
    "    stage: \u6587\u732e\u7efc\u8ff0",
    "---",
    "",
    "# \u6b63\u6587"
  )
  writeBin(charToRaw(paste0(paste(lines, collapse = "\n"), "\n")), f)
  u <- read_ai_usage(f)
  expect_equal(nrow(u), 1)
  expect_equal(u$tool, "ChatGPT")
  expect_equal(u$purpose, "\u68b3\u7406\u6587\u732e")
  expect_equal(u$stage, "\u6587\u732e\u7efc\u8ff0")
})

test_that("verdict_badge \u72b6\u6001\u7801\u8f6c\u4e2d\u6587\u5fbd\u6807", {
  rules <- read_rules()
  lab <- rules$labels
  expect_equal(verdict_badge(c("assist", "forbid", "ambiguous"), lab),
               c("\u8f85\u52a9", "\u7981\u6b62", "\u5f85\u786e\u8ba4"))
})
