# Sources

Retrieved 8 November 2026. The chart programs read the snapshots in `data/`. They do not download anything. `prepare.py` is the program that built those snapshots from the files saved that day. Raw downloads were not committed.

Nothing in a snapshot was changed to improve the picture. Display encodings are named below and on the chart itself.

## Earthquakes

- Source: U.S. Geological Survey Earthquake Catalog, public domain.
- URL: `https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&starttime=2025-11-01&endtime=2026-11-01&minmagnitude=5&orderby=time`
- Window: 1 November 2025 through 31 October 2026. The request end time is exclusive.
- Kept rows whose type is earthquake. One landslide was dropped. 2,031 events. Magnitude 5.0–7.8. Depth 2.286–665.993 km.
- Snapshot: `data/earthquakes.csv`.
- Display: diameter is linear in magnitude from 5 to 36 pixels. Color is depth, shallow to deep. Place, magnitude, and depth stay in the hover.

## North Atlantic storms

- Source: NOAA IBTrACS v04r01, last-three-years list, public domain.
- URL: `https://www.ncei.noaa.gov/data/international-best-track-archive-for-climate-stewardship-ibtracs/v04r01/access/csv/ibtracs.last3years.list.v04r01.csv`
- Basin NA, season 2025, named storms only. Six-hour points are joined when the gap is greater than 0 and at most 12 hours. The raw list is not in the repository.
- Wind is the USA_WIND column, knots. 13 storms, 718 segments. Longitudes stay inside −98.2 to −6.5, so no track crosses the antimeridian.
- Snapshot: `data/storms.csv`.
- Display: color identifies the storm. It is not a wind scale.

## Treasury yields

- Source: FRED, Federal Reserve Bank of St. Louis. Series DGS1MO, DGS3MO, DGS6MO, DGS1, DGS2, DGS3, DGS5, DGS7, DGS10, DGS20, DGS30. Constant maturity, percent.
- URL pattern: `https://fred.stlouisfed.org/graph/fredgraph.csv?id=SERIES`
- A missing print is `.` and stays missing. Each cell is the last published business day of that month, January 1990 through October 2026. 4,679 cells. The month label on the axis is YYYY-MM. The business day remains in `observation_date`.
- The 1-month series begins in 2001. The 20-year series begins later. The 30-year series is present in every year of this window. Yields of 0.0 are published.
- Snapshot: `data/yields.csv`.
- Display: rows follow the maturity ladder, short at the top. No annual average was taken.

## Temperature

- Source: NASA GISTEMP v4, Global-mean monthly Land-Ocean Temperature Index (GLB.Ts+dSST), public domain.
- URL: `https://data.giss.nasa.gov/gistemp/tabledata_v4/GLB.Ts+dSST.csv`
- January 1880 through the published months of 2026. `***` is missing and stays missing. 1,764 month cells, 3 unpublished.
- Snapshot: `data/gistemp.csv`.
- Display: the color scale is symmetric about zero at 1.48 °C, the largest absolute anomaly in this table. Annual means are not drawn on this chart.

## Carbon dioxide

- Source: NOAA Global Monitoring Laboratory, Mauna Loa monthly mean CO2, public domain.
- URL: `https://gml.noaa.gov/webdata/ccgg/trends/co2/co2_mm_mlo.csv`
- Columns used: year, month, decimal date, monthly average, deseasonalized trend. NOAA’s negative missing sentinel stays missing. 823 months, March 1958 through September 2026. The last two published points are August 2026 (average 427.55, trend 429.48) and September 2026 (average 426.07, trend 429.55).
- Snapshot: `data/co2.csv`.
- Display: the horizontal axis is the published decimal date, with the scale fit to the data. The dashed line at 400 ppm is a round reference, not an observation.

## Electricity

- Source: Our World in Data, grapher `electricity-prod-source-stacked`, compiled from Ember and earlier sources. CC BY. Attribute Our World in Data and Ember.
- URL: `https://ourworldindata.org/grapher/electricity-prod-source-stacked.csv`
- Entity is World only. Years 1900–2025. Nine sources. Published zeros stay zero. 1,134 rows, no nulls in the long table. Units are terawatt-hours.
- Snapshot: `data/electricity.csv`.
- Display: the stack runs bottom to top as Coal, Oil, Gas, Nuclear, Hydropower, Bioenergy, Other renewables, Wind, Solar. Years are categories so the bands stack. The bands connect the published annual totals. Nothing between those years is a new measurement.

## Exoplanets

- Source: NASA Exoplanet Archive, Planetary Systems Composite Parameters (`pscomppars`), public domain.
- URL: `https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query=select+pl_name,hostname,disc_year,discoverymethod,pl_orbper,pl_rade,pl_bmasse,sy_dist+from+pscomppars+where+pl_rade+is+not+null+and+pl_orbper+is+not+null&format=csv`
- Kept rows with a positive period and a positive radius. 6,063 planets. Discovery years 1992–2026. The longest published period stays in the table.
- Snapshot: `data/exoplanets.csv`.
- Display: both axes are logarithmic. Color is the year the planet was reported. The window opens on 0.3 to 1,000 days. The slider still reaches the longest period.

## Income and life expectancy

- Source: World Bank API, indicators NY.GDP.PCAP.PP.KD, SP.DYN.LE00.IN, and SP.POP.TOTL, year 2023. CC BY 4.0.
- URLs: `https://api.worldbank.org/v2/country/all/indicator/NY.GDP.PCAP.PP.KD?format=json&date=2023&per_page=400` and the same pattern for `SP.DYN.LE00.IN` and `SP.POP.TOTL`. Country metadata: `https://api.worldbank.org/v2/country?format=json&per_page=400`. Metadata last updated field seen as 2026-10-08.
- Aggregates whose region id is `NA` are excluded. A country is kept when all three indicators are published and positive. 197 countries.
- Snapshot: `data/wellbeing.csv`.
- Display: the horizontal axis is logarithmic. Diameter is a linear pixel scale of the square root of population, from 6 to 64 pixels. The hover shows the population count. Region colors are a legend, not a measurement.

## Life expectancy map

- Source: World Bank SP.DYN.LE00.IN, 2023, CC BY 4.0. Same retrieval as above.
- Countries are drawn only when the World Bank name, or a documented alias, is a Natural Earth 1:110m country name. 169 countries match. The scale runs from the shortest to the longest matched value, 54.462 to 84.156 years. Missing countries stay unshaded. Hong Kong SAR, Macao SAR, and West Bank and Gaza are not assigned to a neighbor. Greenland is not given Denmark’s value.
- The crosswalk of official labels that differ only in name is `NAME_TO_NATURAL_EARTH` in `prepare.py`.
- Snapshot: `data/life_expectancy.csv`. Column `country` is the World Bank name. Column `region_name` is the map name.
- Map geometry: Natural Earth 1:110m admin-0 countries, public domain, bundled at `inst/examples/plotengine/domains/ne_110m_admin_0_countries.geojson`.

## Population

- Source: World Bank SP.POP.TOTL, 2023, CC BY 4.0. Same retrieval as above.
- The center is the sum of the countries in the chart, 8,039,550,134. It is not the World Bank’s own world aggregate. Each region is the sum of its countries. Sibling order is population, largest first.
- Snapshot: `data/population.csv`. 225 nodes.
- Display: a slice under 14 degrees is unlabeled. Hover still names it. Clicking a region opens it. Series minimum angle is 0, so a small country keeps its published share.

## Not drawn

`data/central_park.csv` is the NOAA daily summary for station USW00094728, Central Park, 2025, retrieved the same day and used in the calendar and distribution previews. A sea-ice series from NSIDC returned 404 and was not invented. HadCRUT5 was not used; GISTEMP is the temperature record in the gallery.
