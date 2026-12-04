# carrier-config

Hosting for the Remote Carrier Config POC. It mirrors the shipping DISH carrier app's layout: a
small `version.json` and a `confs.zip` bundle of `carrier_config_mccmnc_*.xml` files.

```
secureConfs/
  version.json          { "VERSION_CODE": "N", "URL": ".../confs.zip" }
  confs.zip             built from confs/ by build-bundle.sh
  confs/
    carrier_config_mccmnc_*.xml        DISH 8.1.0 files; 313340 has an override="0008" test block
build-bundle.sh         rebuilds confs.zip and bumps version.json
```

## How the app uses it

1. The app checks `version.json` (every 25 h, on SIM load, on boot, and when a SIM selects an
   override not yet installed). If `VERSION_CODE` is higher than what's installed, it downloads
   `confs.zip` and unzips the `confs/` files into the app's private storage.
2. When telephony asks for config, the app opens `carrier_config_mccmnc_<PLMN>.xml` and merges every
   `<carrier_config>` block whose attributes match the SIM: `gid1`/`gid2` (case-insensitive) and the
   new `override` attribute, matched to the 4-hex-digit id in the SIM's EF 4457 record.

## The `override` attribute

A block with `override="0008"` applies only to a SIM whose record selects id `0008`. A SIM with no
override gets the generic and GID blocks only. Put override blocks at the end of the file so they
win. To change an override, edit the file, run `build-bundle.sh`, and push.

## Editing

```
# edit secureConfs/confs/carrier_config_mccmnc_313340.xml
./build-bundle.sh          # rebuilds confs.zip, bumps version.json
git add -A && git commit -m "config: ..." && git push
```

## Notes

- Everything here is public (GitHub Pages). The `confs/` files are DISH's 8.1.0 carrier config
  files (the same ones inside the 8.1.0 APK), with a test override block appended to 313340.
- The app only downloads a bundle whose `VERSION_CODE` is above its own `versionCode` (80100 for
  the 8.1.0-based test build), so keep the version above that.
- Production (their build) keeps the DISH jar-signature check on `confs.zip` before trusting it; the
  POC does a safe unzip (HTTPS-only, host-pinned, size caps, zip-slip guarded) without that
  signature step.
