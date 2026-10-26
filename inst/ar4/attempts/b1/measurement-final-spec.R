list(contract = "visualizationintelligence.spec", version = "1.0", 
    family = "board", mapping = structure(list(), names = character(0)), 
    args = list(columns = 2L), children = list(list(contract = "visualizationintelligence.spec", 
        version = "1.0", family = "vi_bar", mapping = list(x = "component", 
            y = "variance_share"), args = list(title = "Returned variance shares", 
            x_label = "Component", y_label = "Variance share", 
            tooltip_digits = 6L, legend = "top"), native = list(
            animation = FALSE), data = "shares", style = list(), 
        interactions = list()), list(contract = "visualizationintelligence.spec", 
        version = "1.0", family = "vi_bar", mapping = list(x = "label", 
            y = "value"), args = list(title = "Measurement architecture and returned reliability", 
            x_label = "Measure", y_label = "Returned value", 
            tooltip_digits = 6L, legend = "top"), native = list(
            animation = FALSE), data = "reliability", style = list(), 
        interactions = list()), list(contract = "visualizationintelligence.spec", 
        version = "1.0", family = "vi_bar", mapping = list(x = "item", 
            y = "correlation"), args = list(title = "Returned corrected item-total correlations", 
            x_label = "Item", y_label = "Correlation", tooltip_digits = 6L, 
            legend = "top"), native = list(animation = FALSE), 
        data = "items", style = list(), interactions = list()), 
        list(contract = "visualizationintelligence.spec", version = "1.0", 
            family = "vi_scatter", mapping = list(x = "respondent", 
                y = "ability", group = "model"), args = list(
                title = "Returned finite Rasch MLEs and 2PL EAP abilities", 
                x_label = "Respondent", y_label = "Ability", 
                legend = "top", symbol_size = 9L), native = list(
                animation = FALSE), data = "abilities", style = list(), 
            interactions = list())))
