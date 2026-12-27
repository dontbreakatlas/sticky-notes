// Sticky Notes: paper notes above every window, on every desktop and over full-screen apps.
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>
#import <Carbon/Carbon.h>

@interface NotesWebView : WKWebView
@end
@implementation NotesWebView
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
@end

// A non-activating panel takes typing without making this app the active one,
// so macOS never slides away from the app you are in.
@interface NotesPanel : NSPanel
@property (weak) WKWebView *web;
@property (copy) NSDictionary *keys; // shortcuts with Command in them, from the page
@property BOOL recording;
@end
@implementation NotesPanel
- (BOOL)canBecomeKeyWindow { return YES; }
- (BOOL)canBecomeMainWindow { return NO; }
- (NSRect)constrainFrameRect:(NSRect)frame toScreen:(NSScreen *)screen { return frame; }
- (BOOL)run:(NSString *)script {
    [self.web evaluateJavaScript:[script stringByAppendingString:@";0"] completionHandler:nil];
    return YES;
}
- (BOOL)performKeyEquivalent:(NSEvent *)event {
    NSEventModifierFlags flags = event.modifierFlags;
    if (event.type != NSEventTypeKeyDown || !(flags & NSEventModifierFlagCommand)) return [super performKeyEquivalent:event];
    unsigned mods = cmdKey;
    if (flags & NSEventModifierFlagShift) mods |= shiftKey;
    if (flags & NSEventModifierFlagOption) mods |= optionKey;
    if (flags & NSEventModifierFlagControl) mods |= controlKey;
    NSString *typed = event.charactersIgnoringModifiers.lowercaseString ?: @"";
    unichar c = typed.length == 1 ? [typed characterAtIndex:0] : 0;
    NSString *letter = c >= 'a' && c <= 'z' ? typed.uppercaseString : @"";
    // Plus and minus go by what is printed on the key: they sit in other places on other keyboards.
    NSString *plain = [event charactersByApplyingModifiers:0];
    NSString *sign = [plain isEqual:@"+"] || [plain isEqual:@"="] ? @"Plus" : [plain isEqual:@"-"] ? @"Dash" : @"";
    if (self.recording) return [self run:[NSString stringWithFormat:@"notesPress(%d,%u,'%@')", (int)event.keyCode, mods, letter.length ? letter : sign]];
    NSString *key = letter.length ? [@"Key" stringByAppendingString:letter] : [NSString stringWithFormat:@"#%d", (int)event.keyCode];
    NSString *name = self.keys[[NSString stringWithFormat:@"%u:%@", mods, key]] ?: self.keys[[NSString stringWithFormat:@"%u:%@", mods, sign]];
    if (name) return [self run:[NSString stringWithFormat:@"notesRun('%@',%d)", name, (int)event.isARepeat]];
    if (mods == cmdKey) {
        SEL action = NULL;
        if (c == 'c') action = @selector(copy:);
        else if (c == 'x') action = @selector(cut:);
        else if (c == 'v') action = @selector(paste:);
        else if (c == 'a') action = @selector(selectAll:);
        if (action) return [NSApp sendAction:action to:self.web from:self];
    }
    return [super performKeyEquivalent:event];
}
@end

@interface AppDelegate : NSObject <NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate>
@property (strong) NotesPanel *panel;
@property (strong) NotesWebView *web;
@property (strong) NSStatusItem *item;
@property (strong) NSTimer *timer;
@property (copy) NSString *saved;
@property (copy) NSArray *rects;
@property (copy) NSDictionary *global; // the show/hide shortcut: vk, mods, label, combo
@property BOOL quitting;
@property BOOL mending; // the page was loaded again because it gave no answer
@property BOOL moved; // the notes moved since the last look at the mouse
@property NSPoint mouse;
@property NSUInteger under; // which notes are under the mouse, one bit each
@property (copy) NSString *notice;
@property (copy) NSArray *backs; // the shortcuts that give the keyboard back to the notes: vk, mods
@property int held; // the key that was just used to leave the notes, until it is let go
- (void)toggle;
- (void)comeBack;
@end

static EventHotKeyRef hotKey = NULL, backKeys[2] = {NULL, NULL};
static OSStatus onHotKey(EventHandlerCallRef next, EventRef event, void *data) {
    EventHotKeyID ident = {0, 0};
    GetEventParameter(event, kEventParamDirectObject, typeEventHotKeyID, NULL, sizeof ident, NULL, &ident);
    BOOL back = ident.id >= 2;
    dispatch_async(dispatch_get_main_queue(), ^{
        AppDelegate *app = (AppDelegate *)NSApp.delegate;
        if (back) [app comeBack]; else [app toggle];
    });
    return noErr;
}

// Notes that can be opened: readable, with piles and notes in it.
static BOOL usable(NSString *text) {
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *all = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    return [all isKindOfClass:NSDictionary.class] && [all[@"pads"] isKindOfClass:NSArray.class] && [all[@"notes"] isKindOfClass:NSDictionary.class];
}

@implementation AppDelegate

- (NSURL *)file {
    NSURL *base = [NSFileManager.defaultManager URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject;
    NSURL *dir = [base URLByAppendingPathComponent:@"Paper Notes"];
    [NSFileManager.defaultManager createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return [dir URLByAppendingPathComponent:@"notes.json"];
}

- (void)open {
    NSURL *dir = self.file.URLByDeletingLastPathComponent, *backup = [dir URLByAppendingPathComponent:@"notes-backup.json"];
    self.saved = [NSString stringWithContentsOfURL:self.file encoding:NSUTF8StringEncoding error:nil] ?: @"";
    if (usable(self.saved)) { // keep the notes as they were at this start
        [self.saved writeToURL:backup atomically:YES encoding:NSUTF8StringEncoding error:nil];
        return;
    }
    if (![NSFileManager.defaultManager fileExistsAtPath:self.file.path]) return;
    // Damaged: put it aside, never write over it, and go back to the last good copy.
    NSString *name = [NSString stringWithFormat:@"notes-damaged-%.0f.json", NSDate.date.timeIntervalSince1970];
    [NSFileManager.defaultManager moveItemAtURL:self.file toURL:[dir URLByAppendingPathComponent:name] error:nil];
    NSString *last = [NSString stringWithContentsOfURL:backup encoding:NSUTF8StringEncoding error:nil];
    self.saved = usable(last) ? last : @"";
    self.notice = self.saved.length ? @"Your notes file was damaged, so the last backup was opened" : @"Your notes file was damaged. It was kept, and a new one was started";
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    self.held = -1;
    self.rects = @[];
    [self open];

    self.panel = [[NotesPanel alloc] initWithContentRect:[self area] styleMask:NSWindowStyleMaskBorderless | NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
    self.panel.releasedWhenClosed = NO;
    self.panel.opaque = NO;
    self.panel.backgroundColor = NSColor.clearColor;
    self.panel.hasShadow = NO;
    self.panel.hidesOnDeactivate = NO;
    self.panel.ignoresMouseEvents = YES;
    self.panel.level = NSStatusWindowLevel;
    self.panel.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces | NSWindowCollectionBehaviorFullScreenAuxiliary | NSWindowCollectionBehaviorStationary | NSWindowCollectionBehaviorIgnoresCycle;

    WKWebViewConfiguration *config = [WKWebViewConfiguration new];
    [config.userContentController addScriptMessageHandler:self name:@"n"];
    self.web = [[NotesWebView alloc] initWithFrame:self.panel.contentView.bounds configuration:config];
    self.web.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.web.navigationDelegate = self;
    [self.web setValue:@NO forKey:@"drawsBackground"];
    [self.panel.contentView addSubview:self.web];
    self.panel.web = self.web;

    for (NSString *name in @[NSWindowDidBecomeKeyNotification, NSWindowDidResignKeyNotification])
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardMoved:) name:name object:self.panel];

    EventTypeSpec type = {kEventClassKeyboard, kEventHotKeyPressed};
    InstallEventHandler(GetApplicationEventTarget(), onHotKey, 1, &type, NULL, NULL);
    self.item = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    self.item.button.image = [self menuIcon];
    self.item.button.toolTip = @"Sticky Notes";
    NSDictionary *wanted = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"global"];
    NSDictionary *usual = @{@"vk": @(kVK_ANSI_0), @"mods": @(cmdKey | shiftKey), @"label": @"⇧⌘0", @"combo": @"768:Digit0"};
    if (![self useGlobal:wanted ?: usual] && wanted) [self useGlobal:usual];
    [self buildMenu];

    // The shortcut can get lost while the Mac sleeps or another user is logged in, so ask for it again afterwards.
    for (NSString *name in @[NSWorkspaceDidWakeNotification, NSWorkspaceSessionDidBecomeActiveNotification])
        [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(listenAgain) name:name object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(screensChanged) name:NSApplicationDidChangeScreenParametersNotification object:nil];
    [NSTimer scheduledTimerWithTimeInterval:30 target:self selector:@selector(checkKeys) userInfo:nil repeats:YES].tolerance = 10;

    [self loadPage];
}
// Opening the app while it is already running shows the notes.
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)any { [self show:NO]; return NO; }
- (void)listenAgain {
    if (self.panel.recording) return;
    if (hotKey) UnregisterEventHotKey(hotKey);
    hotKey = NULL;
    [self checkKeys];
    [self stopListening];
    [self listenForBack];
}
- (void)checkKeys {
    if (hotKey || self.panel.recording) return;
    NSDictionary *wanted = self.global ?: [NSUserDefaults.standardUserDefaults dictionaryForKey:@"global"];
    if (wanted && [self useGlobal:wanted]) [self buildMenu];
}
- (void)screensChanged {
    if (self.panel.visible) [self.panel setFrame:(self.panel.screen ?: NSScreen.mainScreen).visibleFrame display:YES];
}

- (NSImage *)menuIcon { // a sticky note with its corner turned up
    NSImage *image = [NSImage imageWithSize:NSMakeSize(18, 18) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        NSBezierPath *line = [NSBezierPath bezierPath];
        [line moveToPoint:NSMakePoint(2.5, 15.5)];
        [line lineToPoint:NSMakePoint(15.5, 15.5)];
        [line lineToPoint:NSMakePoint(15.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 2.5)];
        [line lineToPoint:NSMakePoint(2.5, 2.5)];
        [line closePath];
        [line moveToPoint:NSMakePoint(15.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 2.5)];
        [line moveToPoint:NSMakePoint(5.5, 12)];
        [line lineToPoint:NSMakePoint(12.5, 12)];
        [line moveToPoint:NSMakePoint(5.5, 9)];
        [line lineToPoint:NSMakePoint(8.5, 9)];
        line.lineWidth = 1.4;
        line.lineJoinStyle = NSLineJoinStyleRound;
        line.lineCapStyle = NSLineCapStyleRound;
        [NSColor.blackColor setStroke];
        [line stroke];
        return YES;
    }];
    image.template = YES;
    image.accessibilityDescription = @"Sticky Notes";
    return image;
}

- (NSRect)area {
    NSPoint mouse = NSEvent.mouseLocation;
    for (NSScreen *screen in NSScreen.screens)
        if (NSMouseInRect(mouse, screen.frame, NO)) return screen.visibleFrame;
    return NSScreen.mainScreen.visibleFrame;
}

// The panel covers the screen; let clicks through everywhere except on a note. Only while the notes are showing.
- (void)watch:(BOOL)on {
    self.moved = YES;
    if (on && !self.timer) {
        self.timer = [NSTimer timerWithTimeInterval:1.0 / 60 target:self selector:@selector(track) userInfo:nil repeats:YES];
        [NSRunLoop.mainRunLoop addTimer:self.timer forMode:NSRunLoopCommonModes];
    } else if (!on) {
        [self.timer invalidate];
        self.timer = nil;
    }
}
- (void)track {
    if (!self.panel.visible || NSEvent.pressedMouseButtons) return; // never switch in the middle of a drag
    NSPoint mouse = NSEvent.mouseLocation;
    if (!self.moved && NSEqualPoints(mouse, self.mouse)) return;
    self.moved = NO;
    self.mouse = mouse;
    NSRect frame = self.panel.frame;
    CGFloat x = mouse.x - NSMinX(frame), y = NSMaxY(frame) - mouse.y;
    NSUInteger under = 0, bit = 1;
    for (NSArray *r in self.rects) {
        if (x >= [r[0] doubleValue] && x < [r[2] doubleValue] && y >= [r[1] doubleValue] && y < [r[3] doubleValue]) under |= bit;
        bit = bit << 1 ?: 1;
    }
    BOOL over = under != 0;
    if (under != self.under) [self call:@"notesAt" with:over ? (id)@[@(x), @(y)] : (id)@NO]; // a note shows its buttons while the mouse is on it
    self.under = under;
    if (self.panel.ignoresMouseEvents == over) self.panel.ignoresMouseEvents = !over;
}

- (void)loadPage {
    if (self.panel.recording) [self record:NO];
    NSData *json = [NSJSONSerialization dataWithJSONObject:@[self.saved ?: @"", self.global[@"label"] ?: @"", self.global[@"combo"] ?: @""] options:0 error:nil];
    NSString *list = [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding];
    WKUserContentController *scripts = self.web.configuration.userContentController;
    [scripts removeAllUserScripts];
    [scripts addUserScript:[[WKUserScript alloc] initWithSource:[@"window.__start=" stringByAppendingString:list] injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];
    NSString *html = [NSString stringWithContentsOfURL:[NSBundle.mainBundle URLForResource:@"notes" withExtension:@"html"] encoding:NSUTF8StringEncoding error:nil];
    [self.web loadHTMLString:html ?: @"" baseURL:nil];
}
- (void)webView:(WKWebView *)view didFinishNavigation:(WKNavigation *)navigation {
    [self show:NO];
    if (self.notice) [self tell:self.notice];
    self.notice = nil;
}
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)view { [self loadPage]; }

- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
    NSDictionary *body = message.body;
    if (![body isKindOfClass:NSDictionary.class]) return;
    if (body[@"rects"]) { self.rects = body[@"rects"]; self.moved = YES; }
    if (body[@"hide"]) [self hide];
    if (body[@"keys"]) self.panel.keys = body[@"keys"];
    if (body[@"backs"]) {
        [self stopListening];
        self.backs = body[@"backs"];
        [self listenForBack];
    }
    if (body[@"leave"]) [self leave:[body[@"vk"] intValue]];
    if (body[@"recording"]) [self record:[body[@"recording"] boolValue]];
    if (body[@"global"]) {
        BOOL ok = [self useGlobal:body[@"global"]];
        [self buildMenu];
        [self call:@"notesGlobal" with:@[@(ok), body[@"global"][@"combo"] ?: @""]];
    }
    if (body[@"save"]) {
        self.saved = body[@"save"];
        NSError *error = nil;
        if (![self.saved writeToURL:self.file atomically:YES encoding:NSUTF8StringEncoding error:&error])
            [self tell:[@"Your notes could not be saved: " stringByAppendingString:error.localizedDescription ?: @""]];
    }
}

- (void)call:(NSString *)function with:(id)value {
    NSData *json = [NSJSONSerialization dataWithJSONObject:@[value] options:0 error:nil];
    NSString *list = [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding];
    [self.web evaluateJavaScript:[NSString stringWithFormat:@"window.%@&&%@(%@[0]);0", function, function, list] completionHandler:nil];
}
- (void)tell:(NSString *)text { [self call:@"notesTell" with:text]; }

- (void)show:(BOOL)fresh {
    [self.panel setFrame:[self area] display:YES];
    [self.panel orderFrontRegardless];
    [self.panel makeKeyWindow];
    [self.panel makeFirstResponder:self.web];
    [self watch:YES];
    [self call:@"notesShow" with:@(fresh)];
    [self checkPage];
}
// If the page gives no answer within three seconds, load it again with the notes as they were last saved.
- (void)checkPage {
    if (self.mending) return;
    __block BOOL answered = NO;
    [self.web evaluateJavaScript:@"typeof window.notesShow" completionHandler:^(id result, NSError *error) { answered = [result isEqual:@"function"]; }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (answered || self.quitting) return;
        self.mending = YES; // once, not over and over
        [self loadPage];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ self.mending = NO; });
    });
}
- (void)hide {
    if (self.panel.recording) [self record:NO];
    [self call:@"notesCancel" with:@0];
    [self watch:NO];
    self.panel.ignoresMouseEvents = YES;
    [self.panel orderOut:nil];
    [self listenForBack];
}
// Taking the panel off the screen returns the keyboard to the app in front; it comes straight back without asking for it.
- (void)leave:(int)key {
    if (!self.panel.visible) return;
    self.held = key;
    [self.panel orderOut:nil];
    [self.panel orderFrontRegardless];
    [self released:0];
}
// Holding the key down must not switch straight back, so wait until it is let go (two seconds at most).
- (void)released:(int)times {
    if (self.held >= 0 && times < 66 && CGEventSourceKeyState(kCGEventSourceStateHIDSystemState, (CGKeyCode)self.held)) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ [self released:times + 1]; });
        return;
    }
    self.held = -1;
    [self listenForBack];
}
- (void)comeBack {
    if (!self.panel.visible) return;
    [self.panel orderFrontRegardless];
    [self.panel makeKeyWindow];
    [self.panel makeFirstResponder:self.web];
    [self call:@"notesBack" with:@0];
}
- (void)keyboardMoved:(NSNotification *)note { dispatch_async(dispatch_get_main_queue(), ^{ [self listenForBack]; }); }
// Only taken from other apps while the notes are on screen and the keyboard is somewhere else.
- (void)listenForBack {
    if (!self.panel.visible || self.panel.isKeyWindow) return [self stopListening];
    if (self.held >= 0 || backKeys[0] || backKeys[1]) return;
    for (NSUInteger i = 0; i < MIN(self.backs.count, (NSUInteger)2); i++) {
        EventHotKeyID ident = {'PNot', 2 + (UInt32)i};
        if (RegisterEventHotKey([self.backs[i][@"vk"] unsignedIntValue], [self.backs[i][@"mods"] unsignedIntValue], ident, GetApplicationEventTarget(), 0, &backKeys[i]) != noErr) backKeys[i] = NULL;
    }
}
- (void)stopListening {
    for (int i = 0; i < 2; i++) if (backKeys[i]) {
        UnregisterEventHotKey(backKeys[i]);
        backKeys[i] = NULL;
    }
}
// Notes that are on a screen or desktop nobody can see are brought here instead of hidden.
- (BOOL)inSight {
    if (!self.panel.visible || !self.panel.onActiveSpace) return NO;
    for (NSScreen *screen in NSScreen.screens) if (NSIntersectsRect(screen.frame, self.panel.frame)) return YES;
    return NO;
}
- (void)toggle { if ([self inSight]) [self hide]; else [self show:NO]; }
- (void)newNote { [self show:YES]; }
- (void)customize { [self show:NO]; [self call:@"notesKeys" with:@0]; }
- (void)gather { [self show:NO]; [self call:@"notesGather" with:@0]; }

- (BOOL)useGlobal:(NSDictionary *)wanted {
    EventHotKeyRef fresh = NULL;
    EventHotKeyID ident = {'PNot', 1};
    EventHotKeyRef old = hotKey;
    if ([wanted[@"combo"] isEqual:self.global[@"combo"]] && old) return YES;
    if (RegisterEventHotKey([wanted[@"vk"] unsignedIntValue], [wanted[@"mods"] unsignedIntValue], ident, GetApplicationEventTarget(), 0, &fresh) != noErr) return NO;
    if (old) UnregisterEventHotKey(old);
    hotKey = fresh;
    self.global = wanted;
    [NSUserDefaults.standardUserDefaults setObject:wanted forKey:@"global"];
    return YES;
}
// While a new shortcut is being pressed, the current one must not hide the notes.
- (void)record:(BOOL)on {
    self.panel.recording = on;
    if (on && hotKey) {
        UnregisterEventHotKey(hotKey);
        hotKey = NULL;
    } else if (!on && !hotKey && self.global) [self useGlobal:self.global];
}

- (NSMenuItem *)add:(NSString *)title action:(SEL)action to:(NSMenu *)menu {
    NSMenuItem *entry = [menu addItemWithTitle:title action:action keyEquivalent:@""];
    entry.target = self;
    return entry;
}
- (void)buildMenu {
    NSMenu *menu = [NSMenu new];
    [self add:[@"Show or hide notes  " stringByAppendingString:self.global[@"label"] ?: @""] action:@selector(toggle) to:menu];
    [self add:@"New note" action:@selector(newNote) to:menu];
    [self add:@"Bring all notes together" action:@selector(gather) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:@"Customize shortcuts…" action:@selector(customize) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:@"Restart Sticky Notes" action:@selector(restart) to:menu];
    [self add:@"Quit Sticky Notes" action:@selector(quit) to:menu];
    self.item.menu = menu;
}
- (void)restart { // a helper waits until this one is gone, then opens the app again
    if (self.quitting) return;
    NSTask *task = [NSTask new];
    task.executableURL = [NSURL fileURLWithPath:@"/bin/sh"];
    task.arguments = @[@"-c", @"while kill -0 \"$1\" 2>/dev/null; do sleep 0.2; done; open \"$2\"", @"sh",
        [NSString stringWithFormat:@"%d", NSProcessInfo.processInfo.processIdentifier], NSBundle.mainBundle.bundlePath];
    if ([task launchAndReturnError:nil]) [self quit]; else [self tell:@"The app could not restart. Quit it and open it again."];
}
- (void)quit { // let the page hand over the last words typed
    if (self.quitting) return;
    self.quitting = YES;
    [self.web evaluateJavaScript:@"window.notesFlush&&notesFlush();0" completionHandler:^(id result, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
}
@end

int main(void) {
    @autoreleasepool {
        static AppDelegate *delegate;
        NSApplication *app = NSApplication.sharedApplication;
        delegate = [AppDelegate new];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [app run];
    }
    return 0;
}
