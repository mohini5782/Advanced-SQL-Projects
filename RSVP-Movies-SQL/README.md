# RSVP Movies | IMDb analysis with SQL

**Mohini Patil** · MySQL 8 · 7,997 movies · 2017–2019

Which genres dominate the catalog, and which production companies have a track record with multilingual films? This case study uses six related tables to answer 29 questions about releases, audience ratings, production houses, directors and cast.

[SQL analysis](sql/02_analysis.sql) · [Query results](results/) · [Original case study notes](docs/original-insights.pdf)

![Seven most frequent genres](charts/genres.png)

## Findings for RSVP Movies

- **Genre mix.** Drama appeared on 4,285 films (53.6%), with a mean runtime of 106.77 minutes. Comedy followed with 2,412 films and Thriller with 1,484. Films can have multiple genre tags. Frequency measures supply, not audience demand.
- **Release timing.** March had the most releases across the three years (824). The dataset contains 3,052 films in 2017, 2,944 in 2018 and 2,001 in 2019. These counts supersede the approximate annual average in the original notes.
- **Studio selection.** Marvel Studios led total votes with 2,656,967. For multilingual films with median ratings of 8 or higher, Star Cinema had seven qualifying films and Twentieth Century Fox had four. These measures answer different questions about audience reach and highly rated output.
- **Casting.** Among actresses with at least three qualifying Hindi films from India, Taapsee Pannu ranked first with a vote-weighted rating of 7.74 across three films. The small sample limits comparisons.

For a multilingual project, start with the studio shortlist from Q27 and compare it with Q21's audience reach results. Neither measure establishes financial performance.

## Database relationships

```mermaid
erDiagram
    movie ||--|| ratings : receives
    movie ||--o{ genre : carries
    movie ||--o{ director_mapping : has
    names ||--o{ director_mapping : directs
    movie ||--o{ role_mapping : credits
    names ||--o{ role_mapping : performs
```

The diagram shows logical joins. Movie IDs link titles to ratings and genre tags. Person IDs link cast and director credits to names. Q19 counts distinct movies to prevent multiple genre tags from inflating director totals.

## Query guide

| Questions | Analysis | SQL techniques |
|---|---|---|
| 1–9 | Data quality, releases and genre counts | COUNT, NULL checks, DENSE_RANK |
| 10–18 | Ratings, languages and studios | Conditional aggregation, joins, date filters |
| 19–24 | Directors and cast | CTEs, weighted averages, RANK, CASE |
| 25–29 | Running metrics, yearly rankings and director profiles | ROW_NUMBER, LEAD, DATEDIFF, window aggregates |

Q26 restricts comparisons to dollar-prefixed gross values and ranks each movie once per year. It preserves the source column spelling `worlwide_gross_income`. Q29 calculates gaps between consecutive releases by director ID.

## Run in MySQL 8

1. Open a fresh connection in MySQL Workbench. Confirm the schema name `rsvp_movie_analytics` is unused.
2. Run [01_import.sql](sql/01_import.sql) once. Stop on any error. The script creates a dedicated schema and contains no DROP commands.
3. Run [02_analysis.sql](sql/02_analysis.sql) by question or as a complete script. Q3 returns two tables.
4. Compare Q1 with the [expected counts](results/q01_table_name.csv).

The supplied upGrad IMDb assignment import credits Shreyas M. This edition revises the original SQL and preserves the original findings PDF for context. Selected CSVs were generated with SQLite using a compatible DATEDIFF function. MySQL execution remains unverified. Text matching and tie ordering can vary by database collation.
