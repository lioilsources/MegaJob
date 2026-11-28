# ADR 0002: Pracovní prostor je v databázi organizace

Stav: přijato, 28. 11. 2026.

## Kontext

Plán v5 (kap. 21.1) pojmenovává tabulky `workspaces` a `workspace_members` a dává `audit_events` vlastní sloupce. Knihovna `ol1n_platform_kit` od aplikace vyžaduje tabulky `users` a `organizations` a funkce `app_user_org_ids()`. Na `organizations` míří cizí klíče jejích tabulek (audit). Plán sám říká, že pracovní prostor = organizace (kap. 20.1).

## Rozhodnutí

- Pracovní prostor je v DB tabulka `organizations` (`kind`: `architect`, `firm`, `platform`; `owner_user_id`; `shift_freeze_hours`).
- Jeho členové jsou `memberships` (role `owner`, `coordinator`, `viewer`).
- Sloupce, které plán dává pracovnímu prostoru, patří do `organizations`. Sloupce s `workspace_id` se v tabulkách MegaJob jmenují `org_id`, aby fungovala RLS politika knihovny.
- V Go kódu, API a UI se dál mluví o pracovním prostoru (`workspace`, `/v1/w/{ws}`).
- Auditní záznam je `audit_events` z knihovny. Důvod (`reason`) a data ukládá do `diff`, pracovní prostor do `org_id` a autora do `actor_id`.

## Důsledky

- MegaJob nepotřebuje vlastní audit ani RLS mechaniku. Bere je z knihovny, kterou už prověřila TerraReality.
- Kdo čte plán, musí tohle mapování znát. Je proto i v CLAUDE.md.
