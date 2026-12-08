#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <R_ext/Visibility.h>

/* Ordinary ECharts options contain only vectors and lists with optional names.
   Stop on the first extension, class, reference or unusual attribute so the R
   owner can apply its full validation and copy rules. */
static int plain_tree(SEXP x, int depth, int copying) {
    if (depth > 96) return 0;
    /* Generated JavaScript formatters are strings with ordinary provenance
       attributes. Duplicating them needs no data.table allocation repair.
       Keep cache admission independent of this copy-only permission. */
    if (copying && TYPEOF(x) == STRSXP && Rf_inherits(x, "JS_EVAL")) {
        for (SEXP a = ATTRIB(x); a != R_NilValue; a = CDR(a)) {
            SEXP v = CAR(a);
            if (ATTRIB(v) != R_NilValue ||
                (TYPEOF(v) != STRSXP && TYPEOF(v) != LGLSXP)) return 0;
        }
        return 1;
    }
    if (OBJECT(x)) return 0;
    SEXP attrs = ATTRIB(x);
    if (attrs != R_NilValue &&
        (TAG(attrs) != R_NamesSymbol || CDR(attrs) != R_NilValue)) return 0;
    switch (TYPEOF(x)) {
    case NILSXP: case STRSXP: case REALSXP: case INTSXP: case LGLSXP:
        return 1;
    case VECSXP:
        for (R_xlen_t i = 0; i < XLENGTH(x); ++i)
            if (!plain_tree(VECTOR_ELT(x, i), depth + 1, copying)) return 0;
        return 1;
    default:
        return 0;
    }
}

static SEXP pe_plain_option(SEXP x) {
    return Rf_ScalarLogical(plain_tree(x, 0, 0));
}

static SEXP pe_copy_plain_option(SEXP x) {
    return plain_tree(x, 0, 1) ? Rf_duplicate(x) : R_NilValue;
}

static int ordinary_list_names(SEXP x) {
    SEXP attrs = ATTRIB(x);
    if (attrs != R_NilValue) {
        if (TAG(attrs) != R_NamesSymbol || CDR(attrs) != R_NilValue) return 0;
        SEXP names = CAR(attrs);
        if (TYPEOF(names) != STRSXP || ATTRIB(names) != R_NilValue ||
            Rf_any_duplicated(names, FALSE)) return 0;
        for (R_xlen_t i = 0; i < XLENGTH(names); ++i)
            if (STRING_ELT(names, i) == NA_STRING || !LENGTH(STRING_ELT(names, i))) return 0;
    }
    return 1;
}

/* Fast affirmative check of the portable design contract. The R owner
   diagnoses every other shape with its original path and error message. */
static int portable_tree(SEXP x, int depth) {
    if (depth > 96 || OBJECT(x) || IS_S4_OBJECT(x)) return 0;
    if (x == R_NilValue) return 1;
    switch (TYPEOF(x)) {
    case VECSXP: case INTSXP: case LGLSXP: case REALSXP: case STRSXP: break;
    default: return 0;
    }
    R_xlen_t n = XLENGTH(x);
    if (TYPEOF(x) == VECSXP) {
        if (!ordinary_list_names(x)) return 0;
        for (R_xlen_t i = 0; i < n; ++i)
            if (!portable_tree(VECTOR_ELT(x, i), depth + 1)) return 0;
        return 1;
    }
    if (ATTRIB(x) != R_NilValue) return 0;
    switch (TYPEOF(x)) {
    case INTSXP:
        for (R_xlen_t i = 0; i < n; ++i) if (INTEGER_ELT(x, i) == NA_INTEGER) return 0;
        return 1;
    case LGLSXP:
        for (R_xlen_t i = 0; i < n; ++i) if (LOGICAL_ELT(x, i) == NA_LOGICAL) return 0;
        return 1;
    case REALSXP:
        for (R_xlen_t i = 0; i < n; ++i) if (!R_FINITE(REAL_ELT(x, i))) return 0;
        return 1;
    case STRSXP:
        for (R_xlen_t i = 0; i < n; ++i) if (STRING_ELT(x, i) == NA_STRING) return 0;
        return 1;
    default:
        return 0;
    }
}

static SEXP pe_portable_design(SEXP x) {
    return Rf_ScalarLogical(portable_tree(x, 0));
}

static const R_CallMethodDef methods[] = {
    {"pe_portable_design", (DL_FUNC) &pe_portable_design, 1},
    {"pe_plain_option", (DL_FUNC) &pe_plain_option, 1},
    {"pe_copy_plain_option", (DL_FUNC) &pe_copy_plain_option, 1},
    {NULL, NULL, 0}
};

void attribute_visible R_init_PlotEngine(DllInfo *dll) {
    R_registerRoutines(dll, NULL, methods, NULL, NULL);
    R_useDynamicSymbols(dll, FALSE);
    R_forceSymbols(dll, TRUE);
}
