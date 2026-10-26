list(contract = "visualizationintelligence.spec", version = "1.0", 
    family = "board", mapping = structure(list(), names = character(0)), 
    args = list(columns = 2L), children = list(list(contract = "visualizationintelligence.spec", 
        version = "1.0", family = "vi_heatmap", mapping = list(
            x = "other", y = "item", value = "probability"), 
        args = list(labels = FALSE, title = "Returned P(item > other). Hover reads the returned probability.", 
            colors = list("#e7eef8", "#1d4e89")), data = "pairs"), 
        list(contract = "visualizationintelligence.spec", version = "1.0", 
            family = "vi_bar", mapping = list(x = "item", y = "expected_rank"), 
            args = list(title = "Returned expected rank", x_label = "Item", 
                y_label = "Expected rank", tooltip_digits = 6L), 
            native = list(animation = FALSE), data = "comparison"), 
        list(contract = "visualizationintelligence.spec", version = "1.0", 
            family = "vi_bar", mapping = list(x = "item", y = list(
                "point", "p_best")), args = list(y_axis = list(
                0L, 1L), secondary_label = "P(best)", title = "Ranking probabilities and supplied uncertainty", 
                x_label = "Item", y_label = "Point", legend = "bottom", 
                tooltip_digits = 6L), native = list(animation = FALSE), 
            data = "comparison", style = list(), interactions = list()), 
        list(contract = "visualizationintelligence.spec", version = "1.0", 
            family = "vi_bar", mapping = list(x = "item", y = "probability", 
                group = "setting"), args = list(title = "Independence and the supplied copula", 
                x_label = "Item", y_label = "P(best)", legend = "bottom", 
                palette = c("#007F73", "#B45F06"), tooltip_digits = 6L), 
            native = list(animation = FALSE), data = "settings", 
            style = list(), interactions = list()), list(contract = "visualizationintelligence.spec", 
            version = "1.0", family = "vi_forest", mapping = list(
                label = "item", estimate = "probability", lower = "lower", 
                upper = "upper"), args = list(kind = "returned copula interval", 
                title = "Copula P(best) and the returned interval ends", 
                x_label = "P(best)"), data = "interval")), style = list(
        colors = c("#007F73", "#B45F06"), harmony = "preferred", 
        style = "scientific"), native = list(), interactions = list())
