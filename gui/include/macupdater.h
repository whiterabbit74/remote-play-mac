// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#ifndef CHIAKI_MACUPDATER_H
#define CHIAKI_MACUPDATER_H

// Starts Sparkle and adds "Check for Updates…" to the app menu. Does nothing in a bundle without
// SUFeedURL, so a build of your own never replaces itself with the published one.
void MacUpdaterStart();

#endif
