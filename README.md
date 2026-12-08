# carrier-config

Test hosting for a carrier config POC. It serves a small `version.json` and a `confs.zip` bundle of
`carrier_config_mccmnc_*.xml` files, the layout a carrier config app downloads.

```
secureConfs/
  version.json          { "VERSION_CODE": "N", "URL": ".../confs.zip" }
  confs.zip             built from confs/ by build-bundle.sh
  confs/
    carrier_config_mccmnc_*.xml        PLMN config files; 313340 has override test blocks
build-bundle.sh         rebuilds confs.zip and bumps version.json
```

## How the app uses it

1. The app checks `version.json` (every 25 h, on SIM load, on boot, and when a SIM selects an
   override not yet installed). If `VERSION_CODE` is higher than what it has, and higher than its
   own `versionCode`, it downloads `confs.zip` and unzips the `confs/` files.
2. When Android asks for config, the app opens `carrier_config_mccmnc_<PLMN>.xml` and merges every
   `<carrier_config>` block whose attributes match the SIM: `gid1`/`gid2` (case-insensitive) and the
   `override` attribute, matched to the 4-hex-digit ID the SIM carries.

## Override test blocks (313340)

| ID | Contents |
|---|---|
| 0010 | Passpoint test profile A, matches by PLMN |
| 0011 | Passpoint test profile B, matches by RCOI `02B057` (lab test value) |
| 0012 | Profiles A and B |

A SIM without an override gets the generic and GID blocks only. Override blocks go last so they win.

## Editing

```
# edit secureConfs/confs/carrier_config_mccmnc_*.xml
./build-bundle.sh          # rebuilds confs.zip, bumps version.json
git add -A && git commit -m "config: ..." && git push
```

Everything here is public. Keep secrets out of it.
