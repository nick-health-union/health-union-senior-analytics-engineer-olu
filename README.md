# Senior Analytics Engineer Take-Home Challenge

## Overview

This challenge asks you to build a small analytics project on top of WordPress community data. Our transformation tool is dbt. There is no single correct answer. It's okay to use AI. Please show how you think about data modeling, project structure, and testing.

**Questions?:** Feel free to ask questions because that's a realistic part of doing work. Email the hiring manager, who will put you in touch with an engineer on the team.

---

## Setup

### Docker

The environment runs in Docker with a Postgres database.

1. Install Docker if you don't have it. On Mac or Windows, use [Docker Desktop](https://docs.docker.com/get-docker/). On Linux, install [Docker Engine](https://docs.docker.com/engine/install/) and the [Compose plugin](https://docs.docker.com/compose/install/linux/).
2. Start the environment:
   ```
   docker compose up -d --build
   docker compose exec dbt bash
   ```
3. Inside the container, install dbt packages and load seed data:
   ```
   dbt deps
   dbt seed --full-refresh
   ```

> **Port conflict?** This environment uses ports 5432 (Postgres), 5050 (pgAdmin), and 8092 (dbt). If any of these are already in use, `docker compose up` will fail with a "port is already allocated" error. Please stop the conflicting service first.

#### Postgres access
- **Host:** `localhost:5432` (or `datastreet_pg` from inside Docker)
- **User / Password:** `postgres` / `postgres`
- **Database:** `datastreet`

#### PgAdmin
- **URL:** `http://localhost:5050`
- **Email / Password:** `pgadmin4@pgadmin.org` / `admin`

---

## The Data

Health Union operates online communities built on WordPress. Each community has its own `{prefix}_posts` table. Five of these are included as seed data, along with a `site_lookup` table that maps prefixes to site names and URLs.

Explore the data. Understand what a row represents in each table before you start modeling.

---

## Business Context

You've just joined Health Union's analytics team, so you meet with the Community Director to understand what's needed from the data.

### Stakeholder Interview: Community Director

> **How does data help your team?**
>
> We need to understand how our communities are performing. Are authors actively publishing? Are readers engaging with the content? When we launch a new site, we need to know if we're on track compared to our other communities.
>
> **What questions are you trying to answer?**
>
> We want a health check on author activity. If an author goes quiet or a community's engagement drops, we want to catch it early. Authors write across multiple communities, so the same `post_author` ID might appear on different sites. Each community also runs on its own WordPress install, so post IDs restart from 1 per site. We need to see activity per community, not just overall.
>
> **What are your top KPIs?**
>
> 1. **Content published**: How many posts are our authors publishing per month?
> 2. **Comment count**: How much engagement are those posts generating?
> 3. **Publishing frequency**: How consistently is each author posting? If someone used to publish weekly and now it's been a month, we want to know.
>
> **How do you define "published content"?**
>
> In WordPress, we consider anything with a "publish" status to be live content. There may be other statuses in the data like drafts, revisions, etc. We only care about what's actually live on the site.
>
> **Are there any known data issues?**
>
> WordPress is quirky. You'll probably see some odd dates in there. I think posts that were never actually published sometimes show a date from 1970 or something. And not every community in the posts data may have a match in the site lookup table. Our records aren't always clean. Use your judgment.

---

## Questions

Work through these in order. Each builds on the previous one. Commit your work as you go.

### 1. Model the Data

Define the raw data as dbt sources. Then build the models needed to make this data usable for downstream analysis. We follow a Kimball dimensional modeling approach, so please make your models accordingly.

Based on the stakeholder interviews above, the end goal is a model that could power a dashboard answering:

- How many posts did a given author publish in a given month, per community?
- How much engagement (how many comments) did those posts receive?
- How frequently does an author publish, and are there gaps?

### 2. Test the Data

Add tests that reflect real business rules and data quality concerns.

---

## What We're Looking For

- How you structure a dbt project
- How you think about grain and data quality
- SQL readability and technique
- What you test, not just how many tests
- Use of dbt best practices

---

## Submitting

1. Make sure your project builds and tests pass: `dbt build`
2. Write a short summary of your approach in `MY_NOTES.MD` and any notes, assumptions, or other commentary too.
3. Create a pull request to the main branch