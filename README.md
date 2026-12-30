# Profilarr Database (fork of Dictionarry-Hub/database, v2 branch)

This is a personal fork of the [Dictionarry database](https://github.com/Dictionarry-Hub/database) (`v2`, the Profilarr 2.x / PCD format).
Everything upstream is kept unchanged. The additions below are appended as two new op files, so upstream changes can still be merged in normally.

| Op file | What it does |
| --- | --- |
| `ops/495.create-custom-profiles-1080p-2160p-remux.sql` | Creates 5 custom formats and 3 quality profiles. |
| `ops/496.set-sensible-quality-size-limits.sql` | Sets size limits (MB per minute) for the Radarr and Sonarr quality definitions. |
| `ops/497.create-anime-custom-profile-dual-audio-required.sql` | Creates a 4th profile, `Anime Custom`: `1080p Custom` plus a required Dual Audio. |

To undo everything, revert the commits that added those files (or delete them). Nothing upstream was edited.

## Why this exists

A review of the Radarr and Sonarr history (Aug 2025 to Dec 2026) showed three problems with the previous profiles:

1. **Constant re-downloads.** 400 of 403 Radarr file deletions were "Upgrade". Out of 397 paired upgrades, 147 gained 10,000 score points or fewer, so tiny differences (audio codec, a repack, a streaming-service tag) were replacing 20 to 60 GB files. The minimum upgrade increment was 1 and the cutoff (400,000) was never reachable.
2. **Huge files.** Every quality had a preferred size of 1999 and a maximum of 2000 MB/min. That is effectively no limit, and the preferred size acts as a tiebreaker that favours the *biggest* release. The 2160p Blu-ray median was 28.8 GB and the largest file 68 GB.
3. **AV1 was blocked.** Dictionarry bans AV1 in its 1080p/2160p profiles, and Radarr's Bluray-2160p minimum size (102 MB/min) would reject typical AV1 files (about 80 MB/min).

The profiles below fix those: explicit upgrade steps, a reachable cutoff, real size limits, and an AV1 > x265 > x264 codec order.

## New profiles

The first three are used for both Radarr and Sonarr (`Anime Custom` is intended for Sonarr) (same scores). Each is built from scratch around a small set of explicit scores; Dictionarry's safety bans are copied across from the matching upstream profile.

| Profile | Allowed qualities | Cutoff score |
| --- | --- | --- |
| `2160p Custom` | Bluray/WEB-DL 2160p, with Bluray/WEB-DL 1080p as a fallback group below it | 134000 |
| `1080p Custom` | Bluray/WEB-DL 1080p only | 77000 |
| `2160p Remux Custom` | Remux-2160p only (assign manually to chosen titles) | 92000 |
| `Anime Custom` | Bluray/WEB-DL 1080p only, **Dual Audio required** (see below) | 577000 |

Shared settings: upgrades allowed, **minimum upgrade increment 10000**, minimum custom format score -5000, language Any.
WEBRip, 720p and lower are disabled in all three profiles, and `1080p Custom` never accepts 2160p.

### How Radarr/Sonarr rank releases

The quality group (resolution/source ordering in the profile) is compared first, then the custom format score. So resolution needs no score of its own: in `2160p Custom` any 2160p release outranks any 1080p one. Scores only choose between releases in the same group.

### Scoring (upgrade steps: each is at least the 10000 increment, so it can replace a file)

| Factor | Score |
| --- | --- |
| Codec: x264 (none) to x265 / HEVC | +15000 |
| Codec: x265 to AV1 | +15000 more (AV1 total +30000) |
| HDR: SDR to HDR10 (2160p and Remux) | +50000 |
| HDR: HDR10 to HDR10+ or Dolby Vision with HDR10 fallback | +12000 (62000 total) |
| Audio: stereo to surround (5.1/7.1, TrueHD, DTS-HD/X) | +10000 |
| Audio: surround to Atmos | +20000 more (30000 total) |
| Source: WEB-DL to Bluray (non-remux) | +12000 |

Release-group tiers (capped at 3000) and the smaller audio/streaming-service scores from Dictionarry (capped at 2000) are kept as **tiebreakers only**. They are below the increment, so they can choose between candidates but cannot trigger a replacement on their own. In `1080p Custom`, HDR is only a +5000 tiebreaker.

Best case in `2160p Custom` is Bluray + AV1 + HDR10+/DV + Atmos = 134000, which is the cutoff. A file stops upgrading there. Each upgrade strictly raises the score, so files cannot flip back and forth.

### Anime Custom (dual audio required)

`Anime Custom` is identical to `1080p Custom` (same qualities, bans, scores, increment and size limits) except for one rule: the upstream `Dual Audio` format is scored **+500000** and the profile's minimum score is **400000**. The best score a release without Dual Audio can reach is under 200000, so every release without it is rejected. Releases that do match score 500000 plus the usual 1080p Custom scores; the cutoff is 577000 (500000 + the 77000 best case).

The upstream `Dual Audio` format already matches `Dual Audio`, `Dual-Audio`, a bare `DUAL`, and language tags such as `JA+EN`, `ZH+EN`, `KO+EN` (and `EN+JA`). It does not match releases that list languages without a `+` (for example `EN JA`). `Banned Dual Audio Groups` (specific Latino dub groups that also say `DUAL`) stays banned. This profile was created because a previous Sonarr "Anime" profile scored Dual Audio at +300000 on top of otherwise normal scores and was deleted during the profile cleanup.

### Dolby Vision and HDR10+

The target display supports HDR10 and HDR10+ but not Dolby Vision, while other screens may support DV. HDR10+ and Dolby Vision with an HDR10 base layer therefore score the same (62000), and DV + HDR10+ hybrids are not scored higher than either. Dolby Vision *without* fallback (profile 5, wrong colours on non-DV displays) stays banned. Plain DV releases that carry no HDR label are matched by `Dolby Vision (No HDR Tag)`.

## New custom formats

| Format | Matches |
| --- | --- |
| `Bluray Source` | Source is Bluray and not a remux. Scored +12000 so WEB-DL to Bluray is a single upgrade. |
| `x265 / HEVC` | `x265`, `h265`, `H.265` or `HEVC` in the title, at any resolution. |
| `Dolby Vision (HDR Tag)` | DV plus a plain HDR/HDR10 label. Scored 12000 on top of the HDR score. |
| `Dolby Vision (No HDR Tag)` | DV with no HDR or HDR10+ label (typical for disc-sourced DV). Scored 50000 so DV totals 62000. |
| `Surround Audio (5.1+)` | 5.1/7.1 labels, TrueHD, DTS-HD/X/MA, Atmos. Regex: new `Surround 5.1+`. |

Existing upstream formats `AV1`, `HDR`, `HDR10+` and `Atmos` are reused. The AV1 and x265 bans, the `HEVC`, `HEVC (UHD Bluray)` and `Banned UHD Bluray` bans, and the 1080p profile's HDR/DV bans were **removed in the new profiles only**; the upstream profiles are untouched.

## Size limits (MB per minute of runtime)

Set in `ops/496`. They apply to the quality definitions shared by all profiles, so they only take effect if the Arr's media-management sync is enabled in Profilarr.

| Quality | Radarr min / preferred / max | Sonarr min / preferred / max |
| --- | --- | --- |
| 2160p Bluray | 40 / 150 / 300 | 30 / 110 / 300 |
| 2160p WEB-DL | 40 / 150 / 300 | 30 / 110 / 250 |
| 1080p Bluray, WEB-DL | 15 / 60 / 150 | 10 / 50 / 120 |
| Remux-2160p | 200 / 700 / 1200 | 100 / 400 / 800 |

Examples: a 2-hour film caps at about 36 GB in 2160p and 18 GB in 1080p. A 45-minute episode caps at about 11 GB in 2160p WEB-DL and 5.4 GB in 1080p. The minimums are low on purpose so efficient AV1 encodes are not rejected as too small.

## Known limitations

- Audio, HDR and codec scoring reads the words in the release title. A release that does not state them scores as plain SDR/stereo and the lowest codec tier, even if the file itself has HDR or surround audio.
- `Anime Custom` only helps series that are assigned to it by hand; Japanese-only releases (SubsPlease, Erai-raws and similar) are rejected by design.
- `Banned UHD Bluray` is removed, so 2160p Blu-ray encodes from groups that Dictionarry does not list can be grabbed. The size limits and the other bans still apply.
- `2160p Remux Custom` keeps `Banned Remux`, so only remuxes from Dictionarry's tiered groups pass.
- These profiles are tuned to one household's displays and storage budget; they are not a replacement for the upstream recommendations.

## Rollback

`git revert <commit>` for the commit that added `ops/495` and `ops/496`, or delete those two files and let Profilarr re-import. The tag `pre-custom-profiles` marks the last upstream-only state of this branch.

---

# Upstream README (Dictionarry Database)

<p align="center">
  <a href="https://dictionarry.dev">
    <img src="https://img.shields.io/badge/Website-dictionarry.dev-blue" alt="Website">
  </a>
  <a href="https://discord.com/invite/Y9TYP6jeYZ">
    <img src="https://img.shields.io/discord/1202375791556431892?color=blue&logo=discord&logoColor=white" alt="Discord">
  </a>
  <a href="https://www.buymeacoffee.com/santiagosayshey">
    <img src="https://img.shields.io/badge/Buy%20Me%20A%20Coffee-Support-blue?logo=buy-me-a-coffee" alt="Buy Me A Coffee">
  </a>
  <a href="https://github.com/sponsors/Dictionarry-Hub">
    <img src="https://img.shields.io/badge/GitHub%20Sponsors-Support-blue?logo=github-sponsors" alt="GitHub Sponsors">
  </a>
</p>

# Dictionarry Database

The [Official Dictionarry Database](https://github.com/Dictionarry-Hub/database) serves two main purposes:

- Powers our [Documentation](https://dictionarry.dev)
- Acts as a [Profilarr Compliant Database](https://dictionarry.dev/profilarr-setup/linking?section=database-spotlight)

## Profiles

- [Dictionarry Profiles](https://dictionarry.dev/quality-profile)

## Support
We Recommend Joining the Dictionarry Discord for any support issues you may have
- [Discord](https://discord.com/invite/Y9TYP6jeYZ)
- [Database Issues](https://github.com/Dictionarry-Hub/database/issues)
- [Profilarr Issues](https://github.com/Dictionarry-Hub/profilarr/issues)
