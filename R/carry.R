#' Concealed-carry rules from the RAND law records
#'
#' Keeps the RAND records on carrying a concealed weapon and turns their
#' effective and supersession dates into dates.
#'
#' @param laws The `gunleg` data frame from this package.
#' @return A data frame with one row per law record and columns `state`,
#'   `abbr`, `rule`, `start` and `end`. `end` is `NA` while the law is
#'   still in force.
#' @examples
#' data("gunleg", package = "finalproject")
#' head(carry_rules(gunleg))
#' @export
carry_rules <- function(laws) {
  ccw <- laws[laws$Law.Class == "carrying a concealed weapon (ccw)", ]
  data.frame(
    state = ccw$State,
    abbr = ccw$State.Postal.Abbreviation,
    rule = ccw$Law.Class.Subtype,
    start = lubridate::make_date(ccw$Effective.Date.Year,
                                 ccw$Effective.Date.Month,
                                 ccw$Effective.Date.Day),
    end = lubridate::make_date(ccw$Supersession.Date.Year,
                               ccw$Supersession.Date.Month,
                               ccw$Supersession.Date.Day)
  )
}

#' Concealed-carry rule in force in a state on a date
#'
#' @param rules Output of [carry_rules()].
#' @param state Full state name, such as `"Texas"`.
#' @param date A date, or a string such as `"2021-09-01"`.
#' @return The rule as a string. If two records overlap, both rules are
#'   returned, joined by `" / "`. `NA` if no record covers the date.
#' @examples
#' data("gunleg", package = "finalproject")
#' rules <- carry_rules(gunleg)
#' rule_in_force(rules, "Texas", "2021-08-31")
#' rule_in_force(rules, "Texas", "2021-09-01")
#' @export
rule_in_force <- function(rules, state, date) {
  date <- as.Date(date)
  hit <- rules$state == state & rules$start <= date &
    (is.na(rules$end) | rules$end > date)
  found <- sort(unique(rules$rule[hit]))
  if (length(found) == 0) return(NA_character_)
  paste(found, collapse = " / ")
}

#' Permitless-carry adoption date and group for each state
#'
#' A state's adoption date is the effective date of its first law that
#' RAND classifies as "shall issue (permit not required)".
#'
#' @param laws The `gunleg` data frame from this package.
#' @param first_year,last_year First and last study years. States that
#'   adopted before `first_year` are `"early adopter"`. States that adopted
#'   from `first_year` through `last_year` are `"adopting"`. All other
#'   states are `"permit"`.
#' @return A data frame with one row for each of the 50 states and D.C.,
#'   and columns `state`, `abbr`, `adopt_date`, `adopt_year`, `group` and
#'   `rule_before` (the rule in force the day before adoption).
#' @examples
#' data("gunleg", package = "finalproject")
#' adopt <- adoption_table(gunleg)
#' table(adopt$group)
#' @export
adoption_table <- function(laws, first_year = 2014, last_year = 2024) {
  rules <- carry_rules(laws)
  out <- unique(rules[, c("state", "abbr")])
  permitless <- rules[rules$rule == "shall issue (permit not required)", ]
  
  # first permitless law in each state; NA if the state never adopted
  out$adopt_date <- as.Date(sapply(out$state, function(s) {
    d <- permitless$start[permitless$state == s]
    if (length(d) == 0) NA else min(d)
  }, USE.NAMES = FALSE))
  out$adopt_year <- as.integer(format(out$adopt_date, "%Y"))
  
  out$group <- ifelse(
    is.na(out$adopt_year) | out$adopt_year > last_year, "permit",
    ifelse(out$adopt_year < first_year, "early adopter", "adopting")
  )
  
  # rule the day before adoption, to show what each state moved away from
  out$rule_before <- sapply(seq_len(nrow(out)), function(i) {
    if (is.na(out$adopt_date[i])) return(NA_character_)
    rule_in_force(rules, out$state[i], out$adopt_date[i] - 1)
  })
  
  out <- out[order(out$adopt_date, out$state), ]
  rownames(out) <- NULL
  out
}

