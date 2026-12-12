#include <string.h>
#include <R.h>
#include <Rversion.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <R_ext/Visibility.h>

/* R 4.6 exposes an attribute-count API. On earlier releases use base
   attributes() only for attributed objects, preserving extension attributes. */
static SEXP option_attributes(SEXP x) {
#if R_VERSION >= R_Version(4, 6, 0)
    return R_getAttributes(x);
#else
    SEXP value = PROTECT(Rf_lang2(Rf_install("quote"), x));
    SEXP call = PROTECT(Rf_lang2(Rf_install("attributes"), value));
    SEXP out = Rf_eval(call, R_BaseEnv);
    UNPROTECT(2);
    return out;
#endif
}

static R_xlen_t attribute_count(SEXP x) {
#if R_VERSION >= R_Version(4, 6, 0)
    return R_getAttribCount(x);
#else
#if R_VERSION >= R_Version(4, 5, 0)
    if (!ANY_ATTRIB(x)) return 0;
#endif
    SEXP attrs = PROTECT(option_attributes(x));
    R_xlen_t n = attrs == R_NilValue ? 0 : XLENGTH(attrs);
    UNPROTECT(1);
    return n;
#endif
}

/* Ordinary ECharts options contain only vectors and lists with optional names.
   Stop on the first extension, class, reference or unusual attribute so the R
   owner can apply its full validation and copy rules. */
static int plain_tree(SEXP x, int depth, int copying) {
    if (depth > 96) return 0;
    /* Generated JavaScript formatters are strings with ordinary provenance
       attributes. Duplicating them needs no data.table allocation repair.
       Keep cache admission independent of this copy-only permission. */
    if (copying && TYPEOF(x) == STRSXP && Rf_inherits(x, "JS_EVAL")) {
        SEXP attrs = PROTECT(option_attributes(x));
        for (R_xlen_t i = 0; i < XLENGTH(attrs); ++i) {
            SEXP v = VECTOR_ELT(attrs, i);
            if (attribute_count(v) ||
                (TYPEOF(v) != STRSXP && TYPEOF(v) != LGLSXP)) { UNPROTECT(1); return 0; }
        }
        UNPROTECT(1);
        return 1;
    }
    if (Rf_isObject(x)) return 0;
    R_xlen_t nattrs = attribute_count(x);
    if (nattrs && (nattrs != 1 || Rf_getAttrib(x, R_NamesSymbol) == R_NilValue)) return 0;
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
    R_xlen_t nattrs = attribute_count(x);
    if (nattrs) {
        if (nattrs != 1) return 0;
        SEXP names = Rf_getAttrib(x, R_NamesSymbol);
        if (TYPEOF(names) != STRSXP || attribute_count(names) ||
            Rf_any_duplicated(names, FALSE)) return 0;
        for (R_xlen_t i = 0; i < XLENGTH(names); ++i)
            if (STRING_ELT(names, i) == NA_STRING || !LENGTH(STRING_ELT(names, i))) return 0;
    }
    return 1;
}

/* Fast affirmative check of the portable design contract. The R owner
   diagnoses every other shape with its original path and error message. */
static int portable_tree(SEXP x, int depth) {
    if (depth > 96 || Rf_isObject(x) || Rf_isS4(x)) return 0;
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
    if (attribute_count(x)) return 0;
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

/* Merge ordinary nested option objects in one traversal. NULL signals that the
   full resolver owns at least one operation in this subtree. No input is edited. */
static int key_position(SEXP keys, SEXP key) {
    for (int i=0; i<LENGTH(keys); ++i)
        if (STRING_ELT(keys,i)==key || (STRING_ELT(keys,i)!=NA_STRING &&
            strcmp(CHAR(STRING_ELT(keys,i)),CHAR(key))==0)) return i;
    return -1;
}

static int merge_keys(SEXP object) {
    /* The linear key lookup is for short style records, never scientific arrays. */
    if (TYPEOF(object)!=VECSXP || Rf_isObject(object) || Rf_isS4(object) ||
        XLENGTH(object)>128 || !ordinary_list_names(object)) return 0;
    SEXP names=Rf_getAttrib(object,R_NamesSymbol);
    if (names==R_NilValue) return LENGTH(object)==0;
    for (int i=0;i<LENGTH(names);++i) {
        const unsigned char *p=(const unsigned char *) CHAR(STRING_ELT(names,i));
        for (;*p;++p) if (*p>127) return 0;
    }
    return 1;
}

static SEXP merge_options(SEXP base, SEXP patch, SEXP components, int depth) {
    if (depth>64 || !merge_keys(base) || !merge_keys(patch)) return R_NilValue;
    if (!LENGTH(patch)) return base;
    SEXP bn=Rf_getAttrib(base,R_NamesSymbol), pn=Rf_getAttrib(patch,R_NamesSymbol);
    int n=LENGTH(base);
    for (int i=0;i<LENGTH(pn);++i) {
        SEXP item=VECTOR_ELT(patch,i), key=STRING_ELT(pn,i);
        if (TYPEOF(item)==VECSXP) {
            if (!XLENGTH(item) || key_position(components,key)>=0) return R_NilValue;
        } else if (attribute_count(item) ||
                   !(TYPEOF(item)==STRSXP || TYPEOF(item)==LGLSXP ||
                     TYPEOF(item)==REALSXP || TYPEOF(item)==INTSXP)) return R_NilValue;
        if (key_position(bn,key)<0) ++n;
    }
    SEXP out=PROTECT(Rf_allocVector(VECSXP,n)), names=PROTECT(Rf_allocVector(STRSXP,n));
    for (int i=0;i<LENGTH(base);++i) {
        SET_STRING_ELT(names,i,STRING_ELT(bn,i));
        SEXP value = VECTOR_ELT(base,i);
        MARK_NOT_MUTABLE(value);
        SET_VECTOR_ELT(out,i,value);
    }
    n=LENGTH(base);
    for (int i=0;i<LENGTH(patch);++i) {
        SEXP key=STRING_ELT(pn,i), item=VECTOR_ELT(patch,i);
        int at=key_position(bn,key);
        if (TYPEOF(item)==VECSXP) {
            SEXP lower=at<0?R_NilValue:VECTOR_ELT(base,at);
            if (lower==R_NilValue) lower=PROTECT(Rf_allocVector(VECSXP,0)); else PROTECT(lower);
            item=merge_options(lower,item,components,depth+1);
            UNPROTECT(1);
            if (item==R_NilValue) {UNPROTECT(2);return R_NilValue;}
        }
        PROTECT(item);
        if (at<0) {at=n++;SET_STRING_ELT(names,at,key);}
        MARK_NOT_MUTABLE(item);
        SET_VECTOR_ELT(out,at,item);
        UNPROTECT(1);
    }
    Rf_setAttrib(out,R_NamesSymbol,names);
    UNPROTECT(2);return out;
}

static SEXP pe_merge_options(SEXP base, SEXP patch, SEXP components) {
    if (TYPEOF(components)!=STRSXP && components!=R_NilValue) return R_NilValue;
    return merge_options(base,patch,components,0);
}

static const R_CallMethodDef methods[] = {
    {"pe_merge_options", (DL_FUNC) &pe_merge_options, 3},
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
