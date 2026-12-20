# CurseForge audit

Every change made to this project's CurseForge pages through the browser: the plan, the backup, the approvals, what was done and the review. Append only; entries are kept at least 2 weeks (wow-mod-seo `references/curseforge-ui.md` §5).

## 2026-12-19: gallery, description and listing settings (plan section 9)

- **Plan:** CurseForge update plan page, section 9 (project 1849379):
  - 9.1.1 delete gallery image `recap-png.png`
  - 9.1.2 delete gallery image `popup-png.png`
  - 9.1.3 delete gallery image `share-png.png`
  - 9.1.4 delete gallery image `snapshots-png.png`
  - 9.1.5 delete gallery image `demo-gif.gif`
  - 9.2.1 upload `01 - recap.png`: title "Weekly recap", caption "Your week at a glance: top wins, this character, your realm and your whole account, and a timeline of every win.", featured
  - 9.2.2 upload `02 - popup.png`: title "Your week in review", caption "The weekly pop-up on your first login after the week ends."
  - 9.2.3 upload `03 - share.png`: title "Share menu", caption "Share your week for one character, your realm or your whole account."
  - 9.2.4 upload `04 - snapshots.png`: title "Snapshot gallery", caption "Landmark snapshots with your gear, gold and professions at that moment."
  - 9.2.5 upload `05 - demo.gif`: title "Switch periods and share", caption "Switch periods, then share the week from the Share menu."
  - 9.3.1 replace the description with the approved text (6,946 characters; shown as a diff against the live text)
- **Approved:** 11 of 11 rows ticked on the plan page and "Proceed with UI driven update" clicked 2026-12-19 18:55 UTC (ticked content matched each row's hash). Then every row of sections 3-15 was approved in chat: "Ok all are approved, run them all then give me the validation page".
- **Backup:** `docs/curseforge-backup/2026-12-19/`: the live description, gallery (images, titles, captions, featured), relations and general settings as read at 19:41 UTC, before any change.
- **Done (2026-12-19, after the backup above; finished by 20:10 UTC):** signed in and on project 1849379 checked first; then:
  - 9.1.1-9.1.5 deleted 5
  - 9.2.1-9.2.5 uploaded 5; titles, captions, featured read back
  - 9.3.1 description saved; words match after reload
- **Not done:** nothing skipped.
- **Validation:** pending: the validation page, checked in incognito.

## 2026-12-20: GitHub social link and source (plan section 16)

- **Plan:** CurseForge update plan page, section 16 "GitHub links" (project 1849379): General → Social Links → Add Socials → Github: https://github.com/MatthewSokol/ProgressReport; Source → Source Code: GitHub, https://github.com/MatthewSokol/ProgressReport; Automatic Packaging stays "No automatic packaging". The repo was private; it was made public 2026-12-20 on the user's go-ahead in chat ("Yes, make public"), after a privacy scan of its files, full history, issues, PRs and every committed image (Windows OCR) found no real names, emails, paths or secrets.
- **Approved:** all 15 rows of section 16 ticked and "Proceed with UI driven update" clicked 2026-12-20 17:58 UTC (ticked content matched each row's hash).
- **Backup:** `docs/curseforge-backup/2026-12-20/links.json`: social links and source settings as read at 17:58 UTC, before the change (no social links; source not public).
- **Done (2026-12-20, finished by 18:07 UTC):** sign-in checked first; social link added and General saved ("Changes saved successfully"); source set to GitHub with the repo URL and saved. Read back: social link GitHub (type 13) https://github.com/MatthewSokol/ProgressReport; source host GitHub, https://github.com/MatthewSokol/ProgressReport, no automatic packaging.
- **Not done:** nothing.
- **Validation:** pending: the validation page, checked in incognito.
