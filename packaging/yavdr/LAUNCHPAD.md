# EXTEPG.1 — Launchpad source preparation

The plugin source and binary builds passed in Ubuntu resolute against
vdr-dev 2.8.4-0yavdr1~resolute. The shared object suffix is 14 and the
Debian dependency is vdr-abi-2.8.4-0yavdr. The PPA used for dependency
resolution is seahawk1986-hotmail/vdr-2.8.4, not an authorized upload
destination for this project.

## Prepare a candidate

Use a clean Ubuntu resolute packaging VM with git, dpkg-dev, debhelper,
the compiler, zlib1g-dev and matching yaVDR vdr-dev installed. Do not use the
production VDR or root for builds. On the existing packaging branch:

    packaging/yavdr/prepare-source.sh /absolute/path/to/new-output-directory

The output directory must not exist. The script creates the original
source archive from the pinned upstream commit, copies only debian/,
and builds an unsigned source package with -sa so the original archive
is included. It neither signs nor uploads. CI uses the same helper and
rebuilds the binary from its .dsc.

## Publication gates (not yet satisfied)

- Complete the bundled Asio/Glaze copyright and license audit; retain
  their notices and the complete corresponding source.
- Confirm the actual destination PPA and the Launchpad account's
  registered GPG signing key and changelog identity.
- Add seahawk1986-hotmail/vdr-2.8.4 as a build dependency of the
  destination PPA and confirm Resolute/amd64 is enabled.
- Check the candidate version is newer than any previously accepted
  upload; set the actual uploader identity and a unique revision as
  needed, then commit and revalidate the exact source candidate.
- Sign locally using debsign with the registered key and upload only
  the signed source.changes to the explicitly authorized destination.
- Verify Launchpad acceptance, build logs, published ABI dependencies
  and package contents before isolated installation.

No signing key, credentials or upload destination is embedded in the
repository. No automatic upload or release is configured.
The plugin does not automatically activate on installation.

The server is separate: no recognized upstream license and no
Launchpad-compatible offline source build have been established.
Do not publish the server package based on the synthetic CI test.
