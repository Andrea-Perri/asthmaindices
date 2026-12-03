# Reading and checking the input columns, and three-valued logic for criteria.

get_flag <- function(d, name, missing) {
  if (!name %in% names(d)) stop("column `", name, "` is required; see index_items()", call. = FALSE)
  x <- d[[name]]
  if (is.logical(x)) {
    out <- x
  } else if (is.numeric(x) && all(x[!is.na(x)] %in% c(0, 1))) {
    out <- x == 1
  } else {
    stop("column `", name, "` must be logical or 0/1", call. = FALSE)
  }
  if (missing == "absent") out[is.na(out)] <- FALSE
  out
}

get_number <- function(d, name, missing, min = 0) {
  if (!name %in% names(d)) stop("column `", name, "` is required; see index_items()", call. = FALSE)
  x <- d[[name]]
  if (!is.numeric(x)) stop("column `", name, "` must be numeric", call. = FALSE)
  if (any(x < min, na.rm = TRUE)) stop("column `", name, "` has values below ", min, call. = FALSE)
  if (missing == "absent") x[is.na(x)] <- 0
  x
}

# TRUE if at least k of the criteria are TRUE, FALSE if that is impossible even
# with every missing criterion TRUE, NA otherwise.
at_least <- function(k, ...) {
  m <- cbind(...)
  yes <- rowSums(m & !is.na(m), na.rm = TRUE)
  unknown <- rowSums(is.na(m))
  ifelse(yes >= k, TRUE, ifelse(yes + unknown < k, FALSE, NA))
}

# Additive point score: total (NA if any item is missing) and positivity, which
# is still decided when the known points already reach the cut-off or the
# missing items could not make it reach it.
point_score <- function(points, max_points, cutoff) {
  m <- do.call(cbind, points)
  lo <- rowSums(m, na.rm = TRUE)
  hi <- lo + rowSums(is.na(m) * matrix(max_points, nrow(m), length(max_points), byrow = TRUE))
  total <- rowSums(m)
  positive <- ifelse(lo >= cutoff - 1e-9, TRUE, ifelse(hi < cutoff - 1e-9, FALSE, NA))
  data.frame(score = total, positive = positive)
}
