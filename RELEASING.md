# Releasing

Each release on GitHub carries two files:

- `send-to-download-station-vX.Y.Z.zip`, for Brave / Chrome (loaded unpacked).
- `send-to-download-station-vX.Y.Z.xpi`, for Firefox, signed by Mozilla. Firefox installs
  only signed extensions, so this one has to go through addons.mozilla.org (AMO) as an
  unlisted add-on: it is signed but not published there.

## Once: AMO credentials

Create API credentials at <https://addons.mozilla.org/developers/addon/api/key/> (free AMO
account) and save them in the macOS Keychain, pasting each value at the prompt:

```sh
security add-generic-password -U -a "$USER" -s amo-jwt-issuer -w   # the JWT issuer
security add-generic-password -U -a "$USER" -s amo-jwt-secret -w   # the JWT secret
```

`npm run sign` reads them from there (or from `WEB_EXT_API_KEY` / `WEB_EXT_API_SECRET` when
those are set).

## Each release

1. Run `npm test`, and `npm run smoke` if Download Station or DSM changed (see the
   README).
2. Bump `version` in `manifest.json` (minor for features, patch for fixes) and commit it
   as "Bump version to X.Y.Z". Mozilla signs each version once, so a version cannot be
   reused.
3. Tag and push:

   ```sh
   git push origin main
   git tag vX.Y.Z && git push origin vX.Y.Z
   ```

4. Build the zip with only the files the extension needs:

   ```sh
   git archive --format=zip --prefix=send-to-download-station/ \
     -o send-to-download-station-vX.Y.Z.zip vX.Y.Z \
     LICENSE README.md background.js content.js icons lib manifest.json options.html options.js
   ```

   Add any new file the extension loads to that list.

5. Sign for Firefox with `npm run sign`. It takes a few minutes and saves the signed file
   in `web-ext-artifacts/`. If it stops waiting, the review goes on: download the signed
   file from the version's page in the [Developer Hub](https://addons.mozilla.org/developers/addons).
   Do not run it again for the same version. Rename the file to
   `send-to-download-station-vX.Y.Z.xpi`.
6. Publish the release with both files:

   ```sh
   gh release create vX.Y.Z send-to-download-station-vX.Y.Z.zip \
     send-to-download-station-vX.Y.Z.xpi --title vX.Y.Z --notes-file notes.md
   ```

   The notes say what is new for users, then how to update: for Brave / Chrome, unzip over
   the previous folder and reload the extension; for Firefox, install the new `.xpi` from
   `about:addons`. Settings are kept in both.
