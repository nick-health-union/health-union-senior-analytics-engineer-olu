# Notes for the Community Director and the analytics team

## Summary

This project turns five WordPress `_posts` tables into tables that answer three questions, for each community:

| Question | Table |
| --- | --- |
| How many posts did an author publish in a month? | `marts.fct_author_monthly_activity` |
| How many comments did those posts receive? | `marts.fct_author_monthly_activity` |
| How often does an author publish, and have they gone quiet? | `marts.fct_author_publishing_health` |

What the data shows, up to August 22, 2019:

- There are 412 live items by 89 community authors, with 339 comments.
- Two authors have gone quiet, both on advancedbreastcancer.net. Author 117 used to publish about every 25 days and has been silent for 98. Author 39 used to publish about every 21 days and has been silent for 136.
- 66 of the 89 authors have published on fewer than three days, which is too little history to judge a routine. Many of them are readers who shared one story.

| Community | Items | Comments | Authors |
| --- | --- | --- | --- |
| abc, advancedbreastcancer.net | 147 | 34 | 29 |
| aks, ankylosingspondylitis.net | 85 | 166 | 28 |
| alz, alzheimersdisease.net | 24 | 3 | 5 |
| cf, not in the site lookup | 4 | 0 | 2 |
| macd, maculardegeneration.net | 152 | 136 | 25 |

## How to run it

From inside the dbt container:

```
dbt deps
dbt build
```

Two warnings are expected. They are the two site lookup problems described under "Known data issues".
`sqlfluff lint models tests` checks the SQL style.

## How the project is organized

- **Staging** (`stg_`): one view per raw table, with clear names and cleaned dates. The five posts tables share one macro.
- **Intermediate** (`int_`): combines the communities, and defines "published content" in one place (`int_published_content`).
- **Marts**: the Kimball tables.

| Table | One row per |
| --- | --- |
| `dim_communities` | community |
| `dim_authors` | author ID per community |
| `dim_dates` | UTC day |
| `fct_published_posts` | live item in a community |
| `fct_author_monthly_activity` | author, community and month |
| `fct_author_publishing_health` | author and community |

## Decisions

**Published content means posts, stories and Q&As with a "publish" status.**
WordPress also marks pages, menu items and forum containers as published, and those would make up most of the count. Every comment on a live item sits on a post, story or Q&A. The monthly table has a separate count for each type, so a count of posts alone is `article_count`. The list of types is a setting in `dbt_project.yml`. Forum topics and replies are left out because they are conversation between members.

**Dates and months are in UTC.**
They come from `post_date_gmt`. A post published late in the evening in the US can fall in the next day or month. Blank GMT dates only occur on content that was never published, so no live content is lost. This extract has no 1970 dates, but staging turns any date before 2000 into a blank in case they appear.

**An author is identified by community and author ID together.**
WordPress gives out author IDs separately on each site. The interview says authors write across communities, but the data can't confirm that a shared ID is the same person: 7 of the 81 IDs that published content appear in more than one community, and there are no names or emails to match on. Keeping them separate gives correct results per community either way. The cost is that adding up authors across communities could count one person twice. A user table from each site would settle it.

**Months with no posts are kept as zeros.**
Each author has a row for every month from their first published item to the latest month in the data, so gaps are visible instead of missing.

**"Quiet" is measured against the author's own routine.**
An author is quiet when they have been silent for at least 30 days and at least twice their usual gap. A weekly author is flagged after a month, and a monthly author is given longer. The usual gap is the median number of days between publishing days, and needs at least three publishing days. These thresholds are proposals for the Community Director to confirm, and are settings in `dbt_project.yml`.

**"Today" is the last published date in the data, August 22, 2019.**
Using the real current date would mark every author as quiet.

**Two items are excluded:** the WordPress placeholder "Hello world!" on cf, and "test question" on macd.

## Known data issues

- **cf is missing from the site lookup.** Its content is kept and labelled "Unknown (cf)". It has no launch date, so it can't be compared by launch.
- **cd is listed twice in the site lookup**, as site 3 and site 19 with the same details. Site 3 is kept. No cd posts are in this data.
- **Comments have no dates.** `comment_count` is a total at the time of the extract. The monthly figure means comments on items published that month, so recent months will look lower because those items have had less time to collect comments.
- **August 2019 is a partial month.**

## Testing

- **Row uniqueness:** every table is tested for its stated grain.
- **Business rules:** live content must have a real, past publish date and a real author. The three content types must add up to the total.
- **Nothing lost or counted twice:** monthly posts and comments must equal the post-level totals for each community.
- **The definition still holds:** a test fails if comments appear on a live content type that is left out.
- **Quiet rule:** a unit test checks a weekly, a monthly and a new author.
- **Known source problems** warn and don't fail the build, because they need fixing in the source.

## Next steps

- Confirm the content types and quiet thresholds with the Community Director.
- Get each site's user table, to name authors and match people across communities.
- Get comment-level data, to show engagement over time.

Built with help from an AI assistant (Claude).
