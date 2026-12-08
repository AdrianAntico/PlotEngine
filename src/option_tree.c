#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <R_ext/Visibility.h>

/* Ordinary ECharts options contain only vectors and lists with optional names.
   Stop on the first extension, class, reference or unusual attribute so the R
   owner can apply its full validation and copy rules. */
static int plain_tree(SEXP x, int depth) {
    if (depth > 96 || OBJECT(x)) return 0;
    SEXP attrs = ATTRIB(x);
    if (attrs != R_NilValue &&
        (TAG(attrs) != R_NamesSymbol || CDR(attrs) != R_NilValue)) return 0;
    switch (TYPEOF(x)) {
    case NILSXP: case STRSXP: case REALSXP: case INTSXP: case LGLSXP:
        return 1;
    case VECSXP:
        for (R_xlen_t i = 0; i < XLENGTH(x); ++i)
            if (!plain_tree(VECTOR_ELT(x, i), depth + 1)) return 0;
        return 1;
    default:
        return 0;
    }
}

static SEXP pe_plain_option(SEXP x) {
    return Rf_ScalarLogical(plain_tree(x, 0));
}

static SEXP pe_copy_plain_option(SEXP x) {
    return plain_tree(x, 0) ? Rf_duplicate(x) : R_NilValue;
}

static const R_CallMethodDef methods[] = {
    {"pe_plain_option", (DL_FUNC) &pe_plain_option, 1},
    {"pe_copy_plain_option", (DL_FUNC) &pe_copy_plain_option, 1},
    {NULL, NULL, 0}
};

void attribute_visible R_init_PlotEngine(DllInfo *dll) {
    R_registerRoutines(dll, NULL, methods, NULL, NULL);
    R_useDynamicSymbols(dll, FALSE);
    R_forceSymbols(dll, TRUE);
}
