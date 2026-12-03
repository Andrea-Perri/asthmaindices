#' Discrimination and accuracy of each index
#'
#' For each index: AUC of the score with DeLong 95% confidence interval, and
#' sensitivity, specificity, predictive values and likelihood ratios of the
#' positivity rule. For rule-based indices the score is the 0/1 result, so the
#' AUC equals (sensitivity + specificity) / 2. Children with a missing value
#' are dropped index by index. A point score can be missing while its
#' positivity is known (see [indices]), so accuracy uses `n` children and the
#' AUC `n_auc`.
#'
#' @param data Output of [asthma_indices()].
#' @param outcome Logical (or 0/1) outcome, one per row, e.g. physician-diagnosed asthma.
#' @param indices Indices to evaluate; default all those present in `data`.
#' @return A data frame, one row per index.
#' @examples
#' res <- asthma_indices(preschool_sim)
#' validate_indices(res, preschool_sim$asthma)
#' @export
validate_indices <- function(data, outcome, indices = present_indices(data)) {
  y <- as_outcome(outcome, data)
  rows <- lapply(indices, function(ix) {
    s <- data[[paste0(ix, "_score")]]
    p <- data[[paste0(ix, "_pos")]]
    ok <- !is.na(p) & !is.na(y)
    yy <- y[ok]
    pp <- p[ok]
    tp <- sum(pp & yy); fp <- sum(pp & !yy); fn <- sum(!pp & yy); tn <- sum(!pp & !yy)
    ok_s <- !is.na(s) & !is.na(y)
    auc <- auc_delong(y[ok_s], s[ok_s])
    sens <- tp / (tp + fn); spec <- tn / (tn + fp)
    data.frame(index = ix, n = sum(ok), cases = sum(yy), n_auc = sum(ok_s), auc = auc[1], auc_lower = auc[2],
               auc_upper = auc[3], positive_pct = 100 * mean(pp), sensitivity = sens,
               specificity = spec, ppv = tp / (tp + fp), npv = tn / (tn + fn),
               lr_pos = sens / (1 - spec), lr_neg = (1 - sens) / spec)
  })
  do.call(rbind, rows)
}

auc_delong <- function(y, score) {
  if (length(unique(y)) < 2) return(c(NA, NA, NA))
  r <- pROC::roc(y, score, levels = c(FALSE, TRUE), direction = "<", quiet = TRUE)
  as.numeric(pROC::ci.auc(r, method = "delong"))[c(2, 1, 3)]
}

#' Pairwise comparison of AUCs (paired DeLong test)
#'
#' Each pair is compared on the children with both scores and the outcome
#' observed. p-values are Holm-adjusted across pairs.
#'
#' @inheritParams validate_indices
#' @return A data frame, one row per pair.
#' @examples
#' res <- asthma_indices(preschool_sim)
#' compare_auc(res, preschool_sim$asthma, c("mAPI", "PIAMA", "PARS"))
#' @export
compare_auc <- function(data, outcome, indices = present_indices(data)) {
  y <- as_outcome(outcome, data)
  pairs <- utils::combn(indices, 2, simplify = FALSE)
  rows <- lapply(pairs, function(pr) {
    a <- data[[paste0(pr[1], "_score")]]
    b <- data[[paste0(pr[2], "_score")]]
    ok <- !is.na(a) & !is.na(b) & !is.na(y)
    ra <- pROC::roc(y[ok], a[ok], levels = c(FALSE, TRUE), direction = "<", quiet = TRUE)
    rb <- pROC::roc(y[ok], b[ok], levels = c(FALSE, TRUE), direction = "<", quiet = TRUE)
    t <- pROC::roc.test(ra, rb, method = "delong", paired = TRUE)
    data.frame(index_1 = pr[1], index_2 = pr[2], n = sum(ok), auc_1 = as.numeric(ra$auc),
               auc_2 = as.numeric(rb$auc), z = unname(t$statistic), p = t$p.value)
  })
  out <- do.call(rbind, rows)
  out$p_holm <- stats::p.adjust(out$p, "holm")
  out
}

#' Decision curve: net benefit of acting on a positive index
#'
#' Net benefit at threshold probability `pt` is TP/n - FP/n * pt / (1 - pt)
#' (Vickers & Elkin 2006), compared with acting on every child
#' (`"treat all"`) and on none (net benefit 0). Computed on the children with
#' all requested indices and the outcome observed, so every curve uses the
#' same children.
#'
#' @inheritParams validate_indices
#' @param thresholds Threshold probabilities.
#' @return A long data frame: `strategy`, `threshold`, `net_benefit`.
#' @examples
#' res <- asthma_indices(preschool_sim)
#' nb <- net_benefit(res, preschool_sim$asthma)
#' head(nb)
#' @export
net_benefit <- function(data, outcome, indices = present_indices(data),
                        thresholds = seq(0.05, 0.6, by = 0.05)) {
  y <- as_outcome(outcome, data)
  pos <- as.data.frame(lapply(indices, function(ix) data[[paste0(ix, "_pos")]]))
  names(pos) <- indices
  ok <- stats::complete.cases(pos) & !is.na(y)
  y <- y[ok]
  pos <- pos[ok, , drop = FALSE]
  n <- length(y)
  w <- thresholds / (1 - thresholds)
  curves <- c(
    lapply(indices, function(ix) {
      p <- pos[[ix]]
      data.frame(strategy = ix, threshold = thresholds,
                 net_benefit = sum(p & y) / n - sum(p & !y) / n * w)
    }),
    list(data.frame(strategy = "treat all", threshold = thresholds,
                    net_benefit = mean(y) - (1 - mean(y)) * w),
         data.frame(strategy = "treat none", threshold = thresholds, net_benefit = 0))
  )
  out <- do.call(rbind, curves)
  attr(out, "n") <- n
  out
}

#' Agreement between indices and children missed by all of them
#'
#' `index_agreement()` returns the matrix of pairwise Cohen's kappa between
#' the positivity of the indices (pairwise complete cases).
#' `missed_by_all()` flags the children with the outcome who are negative on
#' every index (children with any index missing are `NA`).
#'
#' @inheritParams validate_indices
#' @return `index_agreement()`: a square matrix. `missed_by_all()`: a logical
#'   vector with attribute `share`, the proportion of cases missed by all.
#' @examples
#' res <- asthma_indices(preschool_sim)
#' round(index_agreement(res), 2)
#' attr(missed_by_all(res, preschool_sim$asthma), "share")
#' @export
index_agreement <- function(data, indices = present_indices(data)) {
  k <- length(indices)
  m <- diag(k)
  dimnames(m) <- list(indices, indices)
  for (i in seq_len(k - 1)) for (j in (i + 1):k) {
    a <- data[[paste0(indices[i], "_pos")]]
    b <- data[[paste0(indices[j], "_pos")]]
    ok <- !is.na(a) & !is.na(b)
    m[i, j] <- m[j, i] <- cohen_kappa(a[ok], b[ok])
  }
  m
}

#' @rdname index_agreement
#' @export
missed_by_all <- function(data, outcome, indices = present_indices(data)) {
  y <- as_outcome(outcome, data)
  pos <- as.data.frame(lapply(indices, function(ix) data[[paste0(ix, "_pos")]]))
  any_pos <- Reduce(`|`, pos)
  missed <- y & !any_pos
  attr(missed, "share") <- sum(missed, na.rm = TRUE) / sum(y & !is.na(any_pos), na.rm = TRUE)
  missed
}

cohen_kappa <- function(a, b) {
  po <- mean(a == b)
  pe <- mean(a) * mean(b) + mean(!a) * mean(!b)
  if (pe == 1) return(NA_real_)
  (po - pe) / (1 - pe)
}

present_indices <- function(data) {
  ix <- sub("_score$", "", grep("_score$", names(data), value = TRUE))
  ix <- ix[paste0(ix, "_pos") %in% names(data)]
  if (!length(ix)) stop("no index columns found; run asthma_indices() first", call. = FALSE)
  ix
}

as_outcome <- function(outcome, data) {
  if (length(outcome) != nrow(data)) stop("`outcome` must have one value per row of `data`", call. = FALSE)
  if (is.numeric(outcome) && all(outcome[!is.na(outcome)] %in% c(0, 1))) outcome <- outcome == 1
  if (!is.logical(outcome)) stop("`outcome` must be logical or 0/1", call. = FALSE)
  outcome
}
