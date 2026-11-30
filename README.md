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
