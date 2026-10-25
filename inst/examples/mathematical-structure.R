# ODE trajectories, eigenpairs, and step sensitivity from MathematicalIntelligence 0.3.0.
# The derivative and the matrix are inputs. The plotted states and eigenvalues are returned.
library(VisualizationIntelligence)
library(MathematicalIntelligence)
library(data.table)

math_field <- function(t, y) c(-0.6 * y[[1]] + 0.2 * y[[2]], 0.1 * y[[1]] - 0.4 * y[[2]])
math_times <- seq(0, 6, by = 0.25)
math_y0 <- c(1, 0.4)
math_rk4 <- mathi_ode(math_field, math_y0, math_times, method = "rk4")
math_euler <- mathi_ode(math_field, math_y0, math_times, method = "euler")
if (is_mathi_failure(math_rk4) || is_mathi_failure(math_euler)) {
  stop("MathematicalIntelligence refused the ODE.")
}
math_matrix <- matrix(c(-0.6, 0.1, 0.2, -0.4), 2, 2)
math_eigen <- mathi_eigensystem(math_matrix)
if (is_mathi_failure(math_eigen)) stop("MathematicalIntelligence refused the eigensystem.")
math_sensitivity <- mathi_step_sensitivity(
  function(x) cos(40 * x), 0.2, scales = c(1, 10, 100, 1000, 10000)
)
if (is_mathi_failure(math_sensitivity)) {
  math_sensitivity <- mathi_step_sensitivity(function(x) cos(40 * x), 0.2)
}
if (is_mathi_failure(math_sensitivity)) stop("MathematicalIntelligence refused the step sensitivity.")

math_states <- rbindlist(list(
  data.table(method = "rk4", t = math_rk4$payload$times,
    y1 = math_rk4$payload$y[, 1], y2 = math_rk4$payload$y[, 2]),
  data.table(method = "euler", t = math_euler$payload$times,
    y1 = math_euler$payload$y[, 1], y2 = math_euler$payload$y[, 2])
))
math_phase <- vi_line(
  math_states, "y1", "y2", group = "method",
  title = paste0(
    "Returned states. Euler minus RK4 max abs ",
    format(math_rk4$residual$euler_vs_rk4_linf, digits = 4)
  ),
  x_label = "State 1", y_label = "State 2",
  legend = "bottom", theme = "midnight", native = list(animation = FALSE)
)
math_long <- rbindlist(list(
  math_states[, .(method, t, value = y1, state = "y1")],
  math_states[, .(method, t, value = y2, state = "y2")]
))
math_long[, series := paste(method, state)]
math_time <- vi_line(
  math_long, "t", "value", group = "series",
  title = "Returned state against time",
  x_label = "Time", y_label = "State",
  x_min = 0, x_max = 6, legend = "bottom",
  native = list(animation = FALSE)
)

eigen_values <- math_eigen$payload$values
eigen_vectors <- math_eigen$payload$vectors
math_values <- data.table(
  pair = paste0("lambda ", seq_along(eigen_values)),
  real = Re(eigen_values),
  imag = Im(eigen_values)
)
math_spectrum <- vi_scatter(
  math_values, "real", "imag", group = "pair", symbol_size = 16,
  title = paste0(
    "Returned eigenvalues. Max residual ",
    format(math_eigen$residual$max, digits = 3)
  ),
  x_label = "Real", y_label = "Imaginary",
  legend = "bottom", native = list(animation = FALSE)
)
math_segments <- rbindlist(lapply(seq_len(ncol(eigen_vectors)), function(j) {
  data.table(
    pair = paste0("vector ", j),
    end = c("origin", "tip"),
    real = c(0, Re(eigen_vectors[1, j])),
    imag = c(0, Re(eigen_vectors[2, j]))
  )
}))
math_vectors <- vi_line(
  math_segments, "real", "imag", group = "pair",
  title = "Returned eigenvectors, drawn from the origin",
  x_label = "Component 1", y_label = "Component 2",
  legend = "bottom", native = list(animation = FALSE)
)
math_steps <- data.table(
  scale = math_sensitivity$payload$scales,
  derivative = math_sensitivity$payload$derivatives
)
math_step_chart <- vi_line(
  math_steps, "scale", "derivative",
  title = paste0(
    "Returned derivative against step scale. Relative spread ",
    format(math_sensitivity$payload$relative_spread, digits = 3)
  ),
  x_label = "Step scale", y_label = "Derivative",
  legend = "bottom", native = list(animation = FALSE)
)

math_board <- vi_board(list(
  vi_panel(math_phase, row = 1L, col = 1L, height = "460px"),
  vi_panel(math_time, row = 1L, col = 2L, height = "460px"),
  vi_panel(math_spectrum, row = 2L, col = 1L, height = "400px"),
  vi_panel(math_vectors, row = 2L, col = 2L, height = "400px"),
  vi_panel(math_step_chart, row = 3L, col = 1L, colspan = 2L, height = "380px")
), columns = 2L)

if (sys.nframe() == 0L) {
  print(vi_board_html(math_board))
}
