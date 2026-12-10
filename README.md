# Cyclistic Bike-Share Case Study

**Google Data Analytics Professional Certificate – Capstone Project**

How do annual members and casual riders use Cyclistic bikes differently?

**Tools:** Excel · SQL (MySQL) · Python (pandas, matplotlib) · Tableau Public

**Links:**
- Tableau dashboard: [https://public.tableau.com/app/profile/saha.lopa.mudra/viz/CyclisticCaseStudy_17959203324420/Dashboard1]
- Python notebook (Google Colab): [https://colab.research.google.com/drive/1YU8OanRF2SlSgnjcWiO3QLBG3d4A9Uv9?authuser=5#scrollTo=7fc5e2a8]

---

## 1. Ask

**Business task:** Identify how annual members and casual riders use Cyclistic bikes differently, so the marketing team can design a strategy to convert casual riders into annual members.

**Stakeholders:** Lily Moreno (Director of Marketing), the Cyclistic marketing analytics team, and the Cyclistic executive team.

Cyclistic is a fictional bike-share company in Chicago. Its finance team found that annual members are much more profitable than casual riders (customers who buy single-ride or full-day passes).

## 2. Prepare

**Data:** Divvy trip data for Q1 2019 and Q1 2020 (January–March), made public by Motivate International Inc. under a data license. These are the files used in the case study's Python starter script.

| File | Rows (trips) | Rider types |
| --- | --- | --- |
| Divvy_Trips_2019_Q1.csv | 365,069 | Subscriber, Customer |
| Divvy_Trips_2020_Q1.csv | 426,887 | member, casual |

- Each row is one bike trip.
- The two files use different column names and rider-type labels.
- The data contains no personally identifiable information.
- **Limitation:** both files cover winter months only, so casual riding may be under-represented.

The raw CSV files are not included in this repository because of their size. They can be downloaded from the 

- [Divvy trip data – Google Sheets (link 1)](https://docs.google.com/spreadsheets/d/1uCTsHlZLm4L7-ueaSLwDg0ut3BP_V4mKDo2IMpaXrk4/template/preview?resourcekey=0-dQAUjAu2UUCsLEQQt20PDA#gid=1797029090)
- [Divvy trip data – Google Sheets (link 2)](https://docs.google.com/spreadsheets/d/179QVLO_yu5BJEKFVZShsKag74ZaUYIF6FevLYzs3hRc/template/preview#gid=640449855)

## 3. Process

| Tool | What it was used for |
| --- | --- |
| Excel | First look at each file (workbooks in [`excel`](excel); click a file, then Download to open it): added `ride_length` and `day_of_week`, checked for errors, built pivot tables |
| SQL (MySQL) | Imported both files, combined them with `UNION ALL`, cleaned and summarized the data, used a `JOIN` to compare casual and member rides by station |
| Python (pandas) | Repeated the cleaning, ran descriptive analysis (including medians), created charts and summary files |
| Tableau Public | Built the final dashboard |

**Cleaning steps**
- Renamed the 2019 columns to match 2020 (e.g. `start_time` → `started_at`).
- Relabeled 2019 rider types: Subscriber → member, Customer → casual.
- Converted start and end times to datetime.
- Added `ride_length`, `day_of_week`, `month` and `year`.
- Removed 3,767 "HQ QR" test/maintenance trips. These included all 117 rides with a negative length and all 93 with zero length.
- Dropped columns that are not in both years (gender, birthyear, tripduration, latitude/longitude).

**Result:** 791,956 raw trips → **788,189 clean trips**. Excel, SQL and Python all produced the same counts.

## 4. Analyze – key findings

| | Casual riders | Members |
| --- | --- | --- |
| Rides (both years) | 67,877 (9%) | 720,312 (91%) |
| Median ride length | 23.2 min | 8.5 min |
| Busiest days | Sunday, Saturday | Tuesday–Thursday |
| Share of rides on weekends | about 47% | about 17% |
| Growth, Q1 2019 → Q1 2020 | +93% (23,163 → 44,714) | +11% (341,906 → 378,406) |
| January → March rides | 3.3× (12,387 → 40,538) | +13% (234,769 → 265,281) |
| Share of riders at top casual stations | 61–72% | 28–39% |

1. **Members ride on weekdays; casual riders ride on weekends.** This suggests commuting vs leisure.
2. **A typical casual ride lasts about 2.7 times longer than a member's** (median 23.2 vs 8.5 minutes). Mean ride lengths are much higher because a few rides lasted over 100 days, so medians are used.
3. **Casual ridership nearly doubled in one year and is strongly seasonal:** casual rides grew 3.3× from January to March, while member rides grew 13%.
4. **Casual riders start most trips at lakefront and tourist stations,** led by Streeter Dr & Grand Ave (2,749 rides), Lake Shore Dr & Monroe St (2,732) and Shedd Aquarium (1,832). At these three stations 61–72% of riders are casual, compared with about 9% across the system.

## 5. Share

The findings are presented in a Tableau Public dashboard with four charts:
- Rides by day of week (members vs casual riders)
- Median ride length by day of week
- Rides by year
- Top 10 start stations for casual riders

The charts are also shown in the Python notebook ([`python`](python)), and the dashboard files are in the [`tableau`](tableau) folder.

## 6. Act – top 3 recommendations

1. **Create a membership option built for leisure riders**, such as a weekend or seasonal (spring–summer) membership, as a stepping stone to an annual membership.
2. **Focus marketing at the top casual stations**, with on-site ads, QR codes at the docks and location-targeted digital ads at lakefront and tourist stations.
3. **Show casual riders the savings of membership at the right time**, using email, app notifications and social media, especially after long rides and before the busy spring season.

