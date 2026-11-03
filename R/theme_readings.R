# Compact cell readings are approximate presentation, never rounded source data.
# Unit-aware readings and explicit native formatters retain their own contracts.
.vi_heat_cell_formatter <- function() .vi_columns_safe(.vi_js(paste0(
 "function(p){var v=p.value;if(Array.isArray(v))v=v[2];",
 "if(typeof v!=='number'||!isFinite(v))return '';",
 "if(v===0)return Object.is(v,-0)?'-0':'0';",
 "var n=Number(v.toPrecision(4)),t=String(n);",
 "if(!isFinite(n))return '\\u2248'+v.toExponential(3).replace('e+','e');",
 "if(Math.abs(n)>=1e6||Math.abs(n)<1e-3)t=n.toExponential().replace('e+','e');",
 "return (n===v?'':'\\u2248')+t;}/*viHeatCell*/"
)))
