res <- asthma_indices(preschool_sim)
y <- preschool_sim$asthma

test_that("validation table: accuracy from the 2x2 table, AUC from pROC", {
  v <- validate_indices(res, y)
  expect_equal(nrow(v), 8)
  ok <- !is.na(res$PIAMA_pos) & !is.na(y)
  p <- res$PIAMA_pos[ok]; yy <- y[ok]
  expect_equal(v$sensitivity[v$index == "PIAMA"], sum(p & yy) / sum(yy))
  expect_equal(v$npv[v$index == "PIAMA"], sum(!p & !yy) / sum(!p))
  oks <- !is.na(res$PIAMA_score) & !is.na(y)
  auc <- as.numeric(pROC::auc(pROC::roc(y[oks], res$PIAMA_score[oks], quiet = TRUE, direction = "<")))
  expect_equal(v$auc[v$index == "PIAMA"], auc)
  # rule-based index: AUC = (sens + spec) / 2
  m <- v[v$index == "mAPI", ]
  expect_equal(m$auc, (m$sensitivity + m$specificity) / 2)
  expect_true(all(v$auc_lower < v$auc & v$auc < v$auc_upper))
  expect_true(all(v$auc[v$index %in% c("PIAMA", "PARS")] > 0.6)) # signal built into the simulation
})

test_that("pairwise DeLong tests with Holm adjustment", {
  cmp <- compare_auc(res, y, c("PIAMA", "PARS", "Leicester"))
  expect_equal(nrow(cmp), 3)
  expect_equal(cmp$p_holm, stats::p.adjust(cmp$p, "holm"))
  expect_true(all(cmp$p >= 0 & cmp$p <= 1))
})

test_that("net benefit formula and reference strategies", {
  nb <- net_benefit(res, y, c("PIAMA", "PARS"), thresholds = c(0.1, 0.3))
  n <- attr(nb, "n")
  ok <- !is.na(res$PIAMA_pos) & !is.na(res$PARS_pos) & !is.na(y)
  p <- res$PIAMA_pos[ok]; yy <- y[ok]
  expect_equal(n, sum(ok))
  expected <- sum(p & yy) / n - sum(p & !yy) / n * 0.3 / 0.7
  expect_equal(nb$net_benefit[nb$strategy == "PIAMA" & nb$threshold == 0.3], expected)
  expect_equal(nb$net_benefit[nb$strategy == "treat none"], c(0, 0))
  expect_equal(nb$net_benefit[nb$strategy == "treat all" & nb$threshold == 0.1],
               mean(yy) - (1 - mean(yy)) / 9)
})

test_that("agreement matrix and missed cases", {
  k <- index_agreement(res)
  expect_equal(dim(k), c(8, 8))
  expect_equal(unname(diag(k)), rep(1, 8))
  expect_equal(k, t(k))
  miss <- missed_by_all(res, y)
  share <- attr(miss, "share")
  expect_true(share > 0 && share < 1)
  expect_true(all(y[which(miss)]))
  expect_error(validate_indices(res, y[-1]), "one value per row")
  expect_error(validate_indices(preschool_sim, y), "asthma_indices")
})

test_that("kappa helper agrees with the 2x2 formula", {
  a <- c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE)
  b <- c(TRUE, FALSE, FALSE, FALSE, TRUE, TRUE)
  po <- 4 / 6
  pe <- 0.5 * 0.5 + 0.5 * 0.5
  expect_equal(asthmaindices:::cohen_kappa(a, b), (po - pe) / (1 - pe))
})
