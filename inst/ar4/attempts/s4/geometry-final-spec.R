list(contract = "visualizationintelligence.spec", version = "1.0", 
    family = "board", data = NULL, mapping = list(), args = list(
        columns = 2), layers = list(), style = list(), native = list(), 
    children = list(list(contract = "visualizationintelligence.spec", 
        version = "1.0", family = "vi_scatter", data = "points", 
        mapping = list(x = "x", y = "y", group = "id"), args = list(
            title = "Revised Supplied simulated 2D position"), 
        layers = list(), style = list(), native = list(), children = list(), 
        interactions = list(), frames = list(data_ref = "points", 
            time = "time", keys = "id", scenario = "scenario", 
            playback_group = "synthetic-geometry"), design = "revised"), 
        list(contract = "visualizationintelligence.spec", version = "1.0", 
            family = "vi_points_3d", data = "points", mapping = list(
                x = "x", y = "y", z = "z", id = "id"), args = list(
                title = "Revised Supplied simulated 3D points"), 
            layers = list(), style = list(), native = list(), 
            children = list(), interactions = list(), frames = list(
                data_ref = "points", time = "time", keys = "id", 
                scenario = "scenario", playback_group = "synthetic-geometry"), 
            design = "revised")), interactions = list(), frames = NULL, 
    design = NULL)
