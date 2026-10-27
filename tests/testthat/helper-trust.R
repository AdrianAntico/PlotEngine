# The installed package defaults to trust = FALSE. This suite opts the
# test process in so existing developer-authored handlers keep running.
# Tests that must prove refusal bind a session whose userData is unset.
vi_config(trust = TRUE)
