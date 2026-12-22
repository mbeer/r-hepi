library(hepi)

if (requireNamespace("MASS", quietly = TRUE)) {
    d <- transform(mtcars, group = factor(am))
    upper <- mpg ~ wt + hp + disp
    lower <- mpg ~ 1

    learndata.build.hf.lm <- "unchanged"
    datam <- "unchanged"

    reference <- MASS::stepAIC(
        lm(upper, data = d),
        scope = list(upper = upper, lower = lower),
        trace = 0
    )

    hf <- build.hf.lm(
        d, upper, lower,
        rm.infl = FALSE,
        allow.variable.selection = TRUE
    )

    stopifnot(isTRUE(all.equal(
        as.numeric(hf(d)),
        as.numeric(predict(reference, newdata = d))
    )))

    hf.split <- build.hf.lm.split(
        d, "group", upper, lower,
        rm.infl = FALSE,
        allow.variable.selection = TRUE,
        use.overall.hf = FALSE,
        split.threshold = 5
    )

    expected <- numeric(nrow(d))

    for (g in levels(d$group)) {
        idx <- d$group == g
        group.data <- d[idx, ]

        reference <- MASS::stepAIC(
            lm(upper, data = group.data),
            scope = list(upper = upper, lower = lower),
            trace = 0
        )

        expected[idx] <- predict(reference, newdata = group.data)
    }

    stopifnot(isTRUE(all.equal(
        as.numeric(hf.split(d)), expected
    )))

    stopifnot(
        identical(learndata.build.hf.lm, "unchanged"),
        identical(datam, "unchanged")
    )
}
