#!/bin/sh
# Signs the extension for Firefox as an unlisted add-on and saves the .xpi in
# web-ext-artifacts/. Bump "version" in manifest.json first: AMO signs each version once.
#
# The AMO API credentials come from WEB_EXT_API_KEY / WEB_EXT_API_SECRET when set,
# otherwise from the macOS Keychain items amo-jwt-issuer and amo-jwt-secret.
set -eu
cd "$(dirname "$0")/.."

WEB_EXT_API_KEY="${WEB_EXT_API_KEY:-$(security find-generic-password -s amo-jwt-issuer -w)}"
WEB_EXT_API_SECRET="${WEB_EXT_API_SECRET:-$(security find-generic-password -s amo-jwt-secret -w)}"
export WEB_EXT_API_KEY WEB_EXT_API_SECRET

# web-ext already leaves out dotfiles, node_modules and web-ext-artifacts.
exec npx web-ext sign --channel unlisted --source-dir . \
  --ignore-files 'test/**' 'scripts/**' 'screenshots/**' package.json package-lock.json
