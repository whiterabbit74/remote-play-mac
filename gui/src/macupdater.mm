// SPDX-License-Identifier: LicenseRef-AGPL-3.0-only-OpenSSL

#include "macupdater.h"

#include <QCoreApplication>
#include <QString>

#import <AppKit/AppKit.h>
#import <Sparkle/Sparkle.h>

@interface MacUpdaterDelegate : NSObject <SPUUpdaterDelegate>
@end

@implementation MacUpdaterDelegate
// A daily check must not put a window over a full screen game. Sparkle tries again later.
- (BOOL)updater:(SPUUpdater *)updater mayPerformUpdateCheck:(SPUUpdateCheck)check error:(NSError *__autoreleasing *)error
{
	if(check == SPUUpdateCheckUpdates)
		return YES;
	for(NSWindow *window in NSApp.windows)
	{
		if(window.visible && (window.styleMask & NSWindowStyleMaskFullScreen))
		{
			if(error)
				*error = [NSError errorWithDomain:@"RemotePlayUpdater" code:1 userInfo:nil];
			return NO;
		}
	}
	return YES;
}
@end

void MacUpdaterStart()
{
	if(![NSBundle.mainBundle objectForInfoDictionaryKey:@"SUFeedURL"])
		return;

	// Both live as long as the app; the controller keeps only a weak reference to its delegate.
	static MacUpdaterDelegate *delegate = [[MacUpdaterDelegate alloc] init];
	static SPUStandardUpdaterController *controller =
		[[SPUStandardUpdaterController alloc] initWithStartingUpdater:YES updaterDelegate:delegate userDriverDelegate:nil];

	NSMenu *app_menu = NSApp.mainMenu.itemArray.firstObject.submenu;
	if(!app_menu)
		return;
	NSMenuItem *item = [[NSMenuItem alloc]
		initWithTitle:QCoreApplication::translate("MacUpdater", "Check for Updates...").toNSString()
			   action:@selector(checkForUpdates:)
		keyEquivalent:@""];
	item.target = controller;
	[app_menu insertItem:item atIndex:MIN(1, app_menu.numberOfItems)];
}
