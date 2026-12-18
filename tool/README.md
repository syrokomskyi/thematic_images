# Tools for Package

## Local image dataset

`generate_local_assets.py` is the authoritative generator for the bundled
offline dataset. It creates deterministic procedural WebP scenes, writes the
human-auditable manifest, and embeds compact base64 payloads into
`lib/src/images/local_images_data.dart`.

The generator deliberately reads no third-party image input. Every generated
asset is therefore traceable to this repository's procedural recipe and is
published under CC0-1.0 in the manifest.

Requirements:

```sh
python -m pip install -r tool/requirements.txt
```

Regenerate after changing scene recipes or metadata policy:

```sh
python tool/generate_local_assets.py
```

Verification is repository-local: `dart test --exclude-tags network` checks
that embedded payloads, binary assets, dimensions, licenses, provenance fields,
and SHA-256 digests stay synchronized.
