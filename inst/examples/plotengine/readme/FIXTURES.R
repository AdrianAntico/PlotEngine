sales <- data.table(
  month = c(
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ),
  amount = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70),
  plan = c(44, 44, 50, 54, 60, 66, 70, 70, 64, 58, 54, 66)
)

pie <- data.table(
  name = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  n = c(86, 54, 41, 63, 22, 14)
)

sales_region <- data.table(
  month = c(
    "Jan",
    "Jan",
    "Jan",
    "Feb",
    "Feb",
    "Feb",
    "Mar",
    "Mar",
    "Mar",
    "Apr",
    "Apr",
    "Apr",
    "May",
    "May",
    "May",
    "Jun",
    "Jun",
    "Jun",
    "Jul",
    "Jul",
    "Jul",
    "Aug",
    "Aug",
    "Aug",
    "Sep",
    "Sep",
    "Sep",
    "Oct",
    "Oct",
    "Oct",
    "Nov",
    "Nov",
    "Nov",
    "Dec",
    "Dec",
    "Dec"
  ),
  region = c(
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden"
  ),
  amount = c(
    18,
    24,
    12,
    16,
    22,
    14,
    22,
    26,
    18,
    28,
    30,
    21,
    34,
    33,
    24,
    40,
    36,
    27,
    46,
    39,
    30,
    44,
    38,
    28,
    36,
    34,
    22,
    30,
    31,
    18,
    24,
    28,
    15,
    38,
    35,
    26
  )
)

orders <- data.table(
  region = c(
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Harbor",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Market",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden",
    "Garden"
  ),
  amount = c(
    22,
    28,
    31,
    35,
    18,
    40,
    26,
    33,
    29,
    37,
    30,
    34,
    27,
    41,
    25,
    36,
    32,
    38,
    23,
    45,
    14,
    19,
    16,
    22,
    12,
    25,
    18,
    21,
    15,
    27
  ),
  plan = c(
    24,
    26,
    30,
    33,
    22,
    36,
    28,
    31,
    27,
    34,
    32,
    33,
    29,
    37,
    28,
    35,
    30,
    36,
    26,
    40,
    18,
    20,
    17,
    21,
    15,
    23,
    19,
    22,
    16,
    24
  )
)

pie_desk <- data.table(
  name = c(
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Retail",
    "Other",
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Retail",
    "Other"
  ),
  n = c(40, 28, 18, 32, 10, 6, 46, 26, 23, 31, 12, 8),
  desk = c(
    "Front",
    "Front",
    "Front",
    "Front",
    "Front",
    "Front",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio"
  )
)

funnel_a <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(120, 74, 41, 28, 16)
)

funnel_b <- data.table(
  stage = c("Visit", "Inquire", "Propose", "Revise", "Commit"),
  n = c(90, 60, 33, 20, 11)
)

gauge <- data.table(
  name = "Roaster",
  reading = 72
)

gauges <- data.table(
  name = c("Roaster", "Bar"),
  reading = c(72, 64)
)

hist <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80),
  count = c(6, 14, 28, 36, 31, 18, 9, 4)
)

hist_site <- data.table(
  lower = c(0, 10, 20, 30, 40, 50, 60, 70, 0, 10, 20, 30, 40, 50, 60, 70),
  upper = c(10, 20, 30, 40, 50, 60, 70, 80, 10, 20, 30, 40, 50, 60, 70, 80),
  count = c(4, 11, 22, 30, 24, 14, 7, 3, 8, 16, 26, 28, 22, 12, 6, 2),
  site = c(
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "North",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South",
    "South"
  )
)

boxes <- data.table(
  label = c("Espresso", "Tea", "Pastry", "Lunch", "Retail", "Other"),
  lower = c(2, 2, 3, 8, 4, 1),
  q1 = c(3.5, 3, 4, 11, 9, 2),
  median = c(4.5, 3.5, 5.5, 13, 14, 3),
  q3 = c(6, 4.5, 7, 16, 21, 5),
  upper = c(9, 7, 11, 22, 36, 8)
)

boxes_lab <- data.table(
  label = c(
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch",
    "Espresso",
    "Tea",
    "Pastry",
    "Lunch"
  ),
  lower = c(2, 2, 3, 8, 2.2, 1.8, 3.4, 7.5),
  q1 = c(3.5, 3, 4, 11, 3.8, 2.8, 4.4, 10.5),
  median = c(4.5, 3.5, 5.5, 13, 4.8, 3.6, 5.8, 12.4),
  q3 = c(6, 4.5, 7, 16, 6.4, 4.6, 7.4, 15.2),
  upper = c(9, 7, 11, 22, 9.2, 6.8, 11.5, 21),
  lab = c(
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Evening",
    "Evening",
    "Evening",
    "Evening"
  )
)

dens <- data.table(
  x = c(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12),
  y = c(
    0.04,
    0.08,
    0.16,
    0.28,
    0.42,
    0.55,
    0.62,
    0.58,
    0.44,
    0.28,
    0.16,
    0.08,
    0.04
  )
)

dens_series <- data.table(
  x = c(
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12
  ),
  y = c(
    0.04,
    0.08,
    0.16,
    0.28,
    0.42,
    0.55,
    0.62,
    0.58,
    0.44,
    0.28,
    0.16,
    0.08,
    0.04,
    0.08,
    0.18,
    0.32,
    0.48,
    0.58,
    0.52,
    0.36,
    0.22,
    0.12,
    0.08,
    0.06,
    0.04,
    0.03
  ),
  series = c(
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Morning",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening",
    "Evening"
  )
)

outliers <- data.table(
  label = c("Espresso", "Retail"),
  value = c(12, 40)
)

radar <- data.table(
  profile = c("Harbor", "Market"),
  clarity = c(8, 6),
  coverage = c(7, 9),
  stability = c(6, 7),
  speed = c(9, 5)
)

calendar_days <- data.table(
  day = c(
    "2026-01-02",
    "2026-01-05",
    "2026-01-09",
    "2026-01-14",
    "2026-01-20",
    "2026-01-27"
  ),
  n = c(12, 18, 9, 22, 15, 11)
)

bars3d <- data.table(
  x = c(0, 1, 2, 0, 1, 2),
  y = c(0, 0, 0, 1, 1, 1),
  z = c(2, 5, 3, 4, 1, 6),
  name = c("a", "b", "c", "d", "e", "f")
)

path_course <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2),
  y = c(0, 1, 1, 0, 2, 2, 3),
  z = c(0, 2, 1, 0.5, 1, 2.5, 1.5),
  path = c("east", "east", "east", "east", "west", "west", "west"),
  step = c(3, 1, 2, 4, 2, 1, 3)
)

scene_nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail"),
  x = c(0, 1, 2, 2, 3, 4, 4),
  y = c(0, 0, 1, -1, 1, -1, 0)
)

heat <- data.table(
  x = c(
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
    "Sun"
  ),
  y = c(
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Afternoon",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close",
    "Close"
  ),
  value = c(
    22,
    24,
    26,
    25,
    28,
    18,
    12,
    41,
    44,
    48,
    46,
    52,
    49,
    33,
    36,
    38,
    40,
    42,
    55,
    58,
    36,
    18,
    19,
    21,
    23,
    34,
    40,
    22
  )
)

heat_block <- data.table(
  x = c(
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri"
  ),
  y = c(
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Open",
    "Open",
    "Open",
    "Open",
    "Open",
    "Midday",
    "Midday",
    "Midday",
    "Midday",
    "Midday"
  ),
  value = c(
    22,
    24,
    26,
    25,
    28,
    41,
    44,
    48,
    46,
    52,
    14,
    16,
    18,
    17,
    30,
    28,
    31,
    33,
    36,
    44
  ),
  block = c(
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Floor",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio",
    "Patio"
  )
)

candles <- data.table(
  day = c(
    "d01",
    "d02",
    "d03",
    "d04",
    "d05",
    "d06",
    "d07",
    "d08",
    "d09",
    "d10",
    "d11",
    "d12"
  ),
  open = c(10, 11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15),
  close = c(11, 10.5, 12, 11.2, 12.8, 12.2, 13.5, 13, 14.2, 13.6, 15, 14.4),
  low = c(9, 10, 10.2, 10.8, 11, 11.6, 12, 12.4, 12.8, 13.1, 13.4, 14),
  high = c(12, 12, 12.4, 12.6, 13.2, 13.4, 14, 14.2, 14.6, 14.8, 15.4, 15.6)
)

candles_book <- data.table(
  day = c(
    "d01",
    "d02",
    "d03",
    "d04",
    "d05",
    "d06",
    "d07",
    "d08",
    "d09",
    "d10",
    "d11",
    "d12",
    "d13",
    "d14",
    "d15",
    "d16"
  ),
  open = c(
    10,
    11,
    10.5,
    12,
    11.2,
    12.8,
    12.2,
    13.5,
    13,
    14.2,
    13.6,
    15,
    14.4,
    14.8,
    15.2,
    14.6
  ),
  close = c(
    11,
    10.5,
    12,
    11.2,
    12.8,
    12.2,
    13.5,
    13,
    14.2,
    13.6,
    15,
    14.4,
    14.8,
    15.2,
    14.6,
    15.4
  ),
  low = c(
    9,
    10,
    10.2,
    10.8,
    11,
    11.6,
    12,
    12.4,
    12.8,
    13.1,
    13.4,
    14,
    14.1,
    14.4,
    14.2,
    14.3
  ),
  high = c(
    12,
    12,
    12.4,
    12.6,
    13.2,
    13.4,
    14,
    14.2,
    14.6,
    14.8,
    15.4,
    15.6,
    15.2,
    15.8,
    15.6,
    16
  ),
  book = c(
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "House",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest",
    "Guest"
  )
)

forest <- data.table(
  label = c(
    "Adams 2019",
    "Berg 2020",
    "Chen 2021",
    "Diaz 2021",
    "Ellis 2022",
    "Ford 2023"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.4, -0.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.8, 1.1)
)

forest_study <- data.table(
  label = c(
    "Adams 2019",
    "Berg 2020",
    "Chen 2021",
    "Diaz 2021",
    "Adams 2019",
    "Berg 2020",
    "Chen 2021",
    "Diaz 2021"
  ),
  estimate = c(1.4, 0.8, 0.3, -0.2, 1.1, 0.5, 0.2, -0.4),
  lower = c(0.6, 0.1, -0.4, -0.9, 0.3, -0.1, -0.5, -1.1),
  upper = c(2.2, 1.5, 1, 0.5, 1.9, 1.1, 0.9, 0.3),
  set = c("One", "One", "One", "One", "Two", "Two", "Two", "Two")
)

tree <- data.table(
  id = c("root", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "root", "root", "drinks", "drinks", "food", "food"),
  value = c(240, 90, 80, 40, 28, 32, 36),
  label = c("Menu", "Drinks", "Food", "Espresso", "Tea", "Pastry", "Lunch")
)

org <- data.table(
  id = c("owner", "drinks", "food", "espresso", "tea", "pastry", "lunch"),
  parent = c(NA, "owner", "owner", "drinks", "drinks", "food", "food"),
  label = c(
    "Owner",
    "Drinks lead",
    "Food lead",
    "Espresso bar",
    "Tea station",
    "Pastry bench",
    "Lunch line"
  ),
  value = c(1, 1, 1, 4, 2, 3, 5)
)

par <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16)
)

par_group <- data.table(
  id = c("r1", "r2", "r3", "r4", "r5", "r6", "r7", "r8"),
  ticket = c(12, 28, 18, 36, 22, 40, 16, 30),
  wait = c(48, 22, 36, 18, 44, 26, 40, 20),
  remake = c(8, 16, 24, 14, 30, 12, 22, 28),
  score = c(30, 42, 18, 36, 14, 38, 26, 16),
  cohort = c(
    "Weekday",
    "Weekday",
    "Weekday",
    "Weekday",
    "Weekend",
    "Weekend",
    "Weekend",
    "Weekend"
  )
)

par_dense <- data.table(
  id = c(
    "r01",
    "r02",
    "r03",
    "r04",
    "r05",
    "r06",
    "r07",
    "r08",
    "r09",
    "r10",
    "r11",
    "r12",
    "r13",
    "r14",
    "r15",
    "r16",
    "r17",
    "r18",
    "r19",
    "r20",
    "r21",
    "r22",
    "r23",
    "r24"
  ),
  density = c(
    14,
    18,
    22,
    28,
    16,
    24,
    31,
    19,
    26,
    21,
    35,
    17,
    15,
    20,
    27,
    23,
    18,
    33,
    29,
    16,
    25,
    22,
    30,
    19
  ),
  roast = c(
    11,
    9,
    13,
    16,
    10,
    12,
    15,
    8,
    14,
    11,
    17,
    10,
    12,
    10,
    14,
    15,
    9,
    16,
    13,
    8,
    11,
    12,
    15,
    10
  ),
  crema = c(
    4,
    6,
    3,
    7,
    5,
    8,
    2,
    6,
    4,
    5,
    9,
    3,
    5,
    4,
    7,
    6,
    3,
    8,
    5,
    2,
    6,
    4,
    7,
    3
  ),
  acidity = c(
    6,
    4,
    7,
    3,
    5,
    8,
    2,
    6,
    4,
    5,
    3,
    7,
    5,
    6,
    3,
    4,
    8,
    2,
    6,
    7,
    4,
    5,
    3,
    6
  ),
  soluble = c(
    19,
    21,
    18,
    22,
    20,
    23,
    17,
    21,
    19,
    24,
    16,
    22,
    20,
    18,
    23,
    21,
    19,
    22,
    0.004,
    24,
    18,
    21,
    14000,
    20
  ),
  cohort = c(rep("Weekday", 12), rep("Weekend", 12))
)

diag <- data.table(
  fitted = c(8, 14, 18, 22, 27, 31, 36, 40, 45, 49, 54, 58, 63, 68, 72, 78),
  residual = c(
    1.2,
    -0.8,
    2.1,
    -1.4,
    0.6,
    -2.2,
    1.8,
    -0.4,
    2.6,
    -1.1,
    0.3,
    -2.5,
    1.5,
    -0.7,
    2,
    -1.6
  )
)

surf <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0)
)

surf_path <- data.table(
  x = c(0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3, 0, 1, 2, 3),
  y = c(0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3),
  z = c(0, 2, 2, 0, 2, 4, 4, 2, 2, 4, 4, 2, 0, 2, 2, 0),
  path = "one"
)

vecs <- data.table(
  x = c(0, 0, 0),
  y = c(0, 0, 0),
  z = c(0, 0, 0),
  xend = c(2, 1, 1.2),
  yend = c(1, 2, 0.4),
  zend = c(0.4, 0.2, 1.5)
)

plane <- data.table(
  x = c(0, 0, 1, 1),
  y = c(0, 1, 0, 1),
  xend = c(1.4, 0.8, 2.2, 1.6),
  yend = c(0.6, 2, 0.4, 1.8)
)

nodes <- data.table(
  id = c("dock", "storage", "roaster", "kitchen", "bar", "counter", "retail"),
  label = c("Dock", "Storage", "Roaster", "Kitchen", "Bar", "Counter", "Retail")
)

links <- data.table(
  source = c(
    "dock",
    "storage",
    "storage",
    "storage",
    "roaster",
    "kitchen",
    "bar"
  ),
  target = c("storage", "roaster", "kitchen", "retail", "bar", "bar", "counter"),
  value = c(12, 8, 6, 3, 7, 5, 9)
)

chord_nodes <- data.table(
  id = c("Harbor", "Market", "Garden"),
  label = c("Harbor", "Market", "Garden")
)

chord_edges <- data.table(
  edge = c("hm-a", "hm-b", "mg", "gh"),
  source = c("Harbor", "Harbor", "Market", "Garden"),
  target = c("Market", "Market", "Garden", "Harbor"),
  value = c(12, 4, 9, 7)
)

states <- data.table(
  id = c("a", "b", "c", "d"),
  label = c("Arrive", "Queue", "Serve", "Leave")
)

trans <- data.table(
  source = c("a", "b", "c", "b", "c"),
  target = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

trans_r <- data.table(
  from = c("a", "b", "c", "b", "c"),
  to = c("b", "c", "d", "b", "b"),
  value = c(8, 6, 5, 2, 1)
)

evo <- data.table(
  t = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3),
  id = c(
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden"
  ),
  x = c(1, 2, 3, 1.4, 2.2, 3.1, 1.8, 2.5, 3.4, 2.2, 2.8, 3.6),
  y = c(12, 18, 9, 20, 16, 14, 28, 22, 18, 24, 30, 21)
)

panel <- data.table(
  month = c(
    "Jan",
    "Jan",
    "Jan",
    "Feb",
    "Feb",
    "Feb",
    "Mar",
    "Mar",
    "Mar",
    "Apr",
    "Apr",
    "Apr",
    "May",
    "May",
    "May",
    "Jun",
    "Jun",
    "Jun",
    "Jan",
    "Jan",
    "Jan",
    "Feb",
    "Feb",
    "Feb",
    "Mar",
    "Mar",
    "Mar",
    "Apr",
    "Apr",
    "Apr",
    "May",
    "May",
    "May",
    "Jun",
    "Jun",
    "Jun"
  ),
  region = c(
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden",
    "Harbor",
    "Market",
    "Garden"
  ),
  amount = c(
    18,
    24,
    12,
    22,
    26,
    16,
    28,
    30,
    20,
    34,
    33,
    24,
    40,
    36,
    27,
    36,
    34,
    22,
    21,
    27,
    15,
    26,
    29,
    19,
    33,
    34,
    23,
    39,
    37,
    28,
    46,
    40,
    31,
    41,
    38,
    26
  ),
  plan = c(
    20,
    25,
    14,
    23,
    27,
    17,
    27,
    29,
    19,
    32,
    32,
    23,
    38,
    35,
    26,
    37,
    35,
    24,
    22,
    26,
    16,
    25,
    28,
    18,
    31,
    33,
    22,
    36,
    35,
    26,
    42,
    38,
    29,
    40,
    37,
    27
  ),
  scenario = c(
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "base",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt",
    "alt"
  )
)

guide_frame <- data.table(
  t = c(1, 2, 3),
  id = c("a", "a", "a"),
  x = c(0, 1, 2),
  y = c(3, 5, 4),
  heading = c("Open", "Next", "Later"),
  note = c("Start", "Middle", "Close"),
  xmin = c(0, 0, 0),
  xmax = c(3, 3, 3),
  ymin = c(0, 0, 0),
  ymax = c(8, 8, 8),
  px = c(0, 1, 2),
  py = c(3, 5, 4),
  plabel = c("A", "A", "A")
)

tern <- data.table(
  a = c(0.2, 0.5, 0.1, 0.4, 0.3, 0.15),
  b = c(0.3, 0.2, 0.6, 0.4, 0.1, 0.25),
  c = c(0.5, 0.3, 0.3, 0.2, 0.6, 0.6),
  name = c("Espresso", "Cortado", "Tea", "Latte", "Mocha", "Cappuccino")
)
