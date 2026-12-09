# IPTV source runners

This public repository contains execution workflows only. Source lists, collector code, state, and generated playlists stay in the private repository `zxcabc2000/iptv-zb-data`.

## SD source collector

- Workflow: `.github/workflows/sd-collect.yml`
- Trigger: manual only (`workflow_dispatch`)
- Each run processes one unprocessed entry from the private repository's `sd.txt`.
- Failed sources are recorded and the cursor advances; large subscriptions resume from a saved checkpoint.
- Only validated, deduplicated playback URLs are appended to the private `sdlive.m3u`.
- No SD-specific channel group or pinned section is added.
- Requires the public runner repository secret `PRIVATE_REPO_TOKEN` with read/write access to the private data repository.

The workflow does not publish private source data or playlist output to this repository.

## Live playlist cleaning

- Workflow: `.github/workflows/live-cleaning.yml`
- Trigger: manual (`workflow_dispatch`); long runs save a checkpoint and
  automatically queue continuation runs.
- The cleaner code lives in `live/` in private repository
  `zxcabc2000/iptv-zb-data`. It probes every unique non-pinned stream in
  `live.m3u`, removes failed sources, and preserves the exact `置顶` entries,
  channel order, and metadata. URLs for the same channel are sorted with the
  fastest measured first-frame startup first.
- A safety floor prevents overwriting a large playlist if fewer than 10
  ordinary streams pass. The workflow serializes with other live playlist
  writers and requires `PRIVATE_REPO_TOKEN` with read/write access.

## Final live playlist builder

- Workflow: `.github/workflows/live-final.yml`
- Trigger: manual (`workflow_dispatch`) and daily at 04:30 Asia/Shanghai.
- Runs only from this public runner; the real code lives in the private
  repository `zxcabc2000/iptv-zb-data` under `final/`.
- Inputs are strictly the private `live.m3u` (its user-managed `置顶` block is
  preserved verbatim), `zb/zblive.m3u` and `sd/sdlive.m3u`.
- Channels are auto-classified into 置顶 / 香港 / 澳门 / 台湾 / 央视 / 卫视 /
  广东 / 大美中国 / 舌尖上的中国 / iPanda, with news channels first in the
  Hong Kong, Macau and Taiwan groups. Names are normalized (traditional to
  simplified, aliases collapsed, CCTV as `cctv-N`); all distinct playback URLs
  per channel are kept. The result overwrites the private `live.m3u`.
- The workflow does not publish private source data or playlist output to this
  repository. It requires the secret `PRIVATE_REPO_TOKEN` with read/write
  access to the private data repository.

## Adult x.m3u playlist builder

- Workflow: `.github/workflows/x-playlist.yml`
- Trigger: manual only (`workflow_dispatch`).
- Runs from this public runner; the builder and its selection rules live in
  `x/` in the private repository `zxcabc2000/iptv-zb-data`.
- Generates a separate private `x.m3u` from `live.m3u`, `zb/zblive.m3u` and
  `sd/sdlive.m3u`. It includes channels in the ZB `私密频道` group and rows
  matching adult-content hints. It does not change `live.m3u`.
- Requires the secret `PRIVATE_REPO_TOKEN` with read/write access to the
  private data repository.
- Private source data and playlist output are not published to this repository.
