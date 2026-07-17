# Privacy and sharing

Raw pet photos are private source material, not a default open-source artifact. Share the method, identity template, finished package, and sanitized QA—not the user's photo library or session data.

## Pre-publication checklist

- [ ] no raw photos or unapproved screenshots;
- [ ] no faces, watch notifications, addresses, shipping labels, location data, or screen content;
- [ ] no medical records, case numbers, or enclosure labels;
- [ ] no EXIF location or device metadata;
- [ ] no email, account IDs, tokens, cookies, private keys, or `.env`;
- [ ] no absolute local paths, usernames, downloads, or cloud-drive paths;
- [ ] no JSONL sessions, agent logs, caches, temporary files, or run manifests;
- [ ] `pet.json` contains only a public name, public description, version, and relative spritesheet path;
- [ ] every public art asset has an explicit license and attribution.

## Recommended public package

Minimum:

```text
<pet-id>/
├── pet.json
└── spritesheet.webp
```

Teaching packages may add a contact sheet, direction sheet, GIFs, and a rewritten QA summary. Do not copy raw run reports because they can contain local paths and internal filenames.

## Technical ID and display name

Use a stable lowercase ASCII, digit, and hyphen identifier for paths. Keep the human-facing display name separate. A nickname can then change without breaking directories, scripts, or links.

## Licensing

Owning the reference photo does not automatically mean it should be public. State whether generated art allows modification, commercial use, and redistribution, and whether attribution is required. This repository uses CC BY-NC 4.0 for the Layue Didi art and Apache-2.0 for code and documentation.
