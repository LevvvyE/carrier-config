# carrier-config

Test carrier config files for the Remote Carrier Config POC app.

The app reads a config ID and version from the SIM (EF 4457, record 7) and downloads:

    https://levvvye.github.io/carrier-config/override/<config id>/<version>/cc_v1.xml

IDs and versions are 4 lowercase hex digits, for example `override/0007/0003/cc_v1.xml`.

To add a config or a new version, add a new folder and commit. Don't edit a published
version; publish a new one instead.

Everything here is public. Don't put anything sensitive in these files.
