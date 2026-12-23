# Direction of the sample

23 December 2026, decided by the owner of the sample.

This page is for the sample code in `src/records`, not for the guide. In a copy of the kit, replace it with your own.

- **For whom:** people in teams who look up the records of their own teams, and take them into a spreadsheet.
- **How it should feel:** predictable. The file holds the rows that the search shows, in the same order. If it was cut
  short, the user is told.
- **What it will not become:**
  - a way to see the records of another team, whatever the reason
  - a reporting tool: no charts, no scheduled exports, no choice of columns
  - an editor: it reads records and changes none
- **Decided already:** one permission check that every read goes through, at most 50,000 rows in a file, CSV as the only
  format, SQLite as the only store. The language, the boundaries and the source of packages are in
  [001: Foundations](decisions/001-foundations.md).
- **What would change this page:** users reach the 50,000 rows again and again, or most of them rework the file by hand
  before they can use it.
