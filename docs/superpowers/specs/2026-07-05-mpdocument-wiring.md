# MPDocument wiring for the terminal pane — reference snippets

Written 2026-07-05 (Fable pre-handoff). **Not applied.** These snippets are
compile-unverified by design — apply during PLAN.md Phases 3–4, build, and
fix drift. Run `gitnexus_impact` on `MPDocument` before applying (binding,
see `macdown/CLAUDE.md`). Line numbers reference MPDocument.m at commit
`b55ca9f` and shift as the file is edited.

All SwiftTerm-facing calls go through `MPTerminalPanelController`
(`Code/View/MPTerminalPanelController.swift`), whose API was verified
against SwiftTerm v1.13.0 source. The only unverified surface here is the
MacDown side (imports, outlets, responder chain), which the compiler checks.

## 1. Import + property (MPDocument.m)

```objc
#import "MacDown-Swift.h"   // Xcode-generated Swift bridging header
#import "MPFencedCodeBlock.h"

// In the class extension (@interface MPDocument () ... near line 186):
@property (strong) MPTerminalPanelController *terminalController;
@property (strong) NSSplitView *terminalSplitView;   // outer vertical split
@property (nonatomic) BOOL terminalVisible;
```

## 2. Split-view wrap (in windowControllerDidLoadNib:, after existing setup)

Programmatic wrap — do NOT touch MPDocument.xib. `self.splitView`
(MPDocumentSplitView, outlet at :187) keeps its autosaveName behavior (:335).

```objc
- (void)mp_installTerminalSplitIfNeeded
{
    if (self.terminalSplitView)
        return;
    NSView *contentView = self.windowForSheet.contentView;
    NSView *existing = self.splitView;  // editor|preview split

    NSSplitView *outer = [[NSSplitView alloc] initWithFrame:contentView.bounds];
    outer.vertical = NO;                // horizontal divider, stacked panes
    outer.dividerStyle = NSSplitViewDividerStyleThin;
    outer.translatesAutoresizingMaskIntoConstraints = NO;

    [existing removeFromSuperview];
    [outer addSubview:existing];
    [contentView addSubview:outer];
    // Pin outer to contentView edges (respect existing toolbar/layout
    // constraints — check what the XIB pinned `splitView` to and mirror it).
    self.terminalSplitView = outer;
}
```

## 3. Toggle action

```objc
- (IBAction)toggleTerminal:(id)sender
{
    [self mp_installTerminalSplitIfNeeded];
    if (!self.terminalController)
    {
        NSString *dir = self.fileURL.URLByDeletingLastPathComponent.path
                        ?: NSHomeDirectory();
        self.terminalController =
            [[MPTerminalPanelController alloc] initWithWorkingDirectory:dir];
    }
    if (!self.terminalVisible)
    {
        NSView *tv = self.terminalController.view;
        [self.terminalSplitView addSubview:tv];
        [self.terminalController startIfNeeded];
        [self.terminalController makeFirstResponderIn:self.windowForSheet];
        self.terminalVisible = YES;
        // Give the terminal ~30% height:
        CGFloat h = self.terminalSplitView.bounds.size.height;
        [self.terminalSplitView setPosition:h * 0.7 ofDividerAtIndex:0];
    }
    else
    {
        [self.terminalController.view removeFromSuperview];
        self.terminalVisible = NO;
    }
}
```

Note: Swift `makeFirstResponder(in:)` surfaces in ObjC as
`makeFirstResponderIn:` — confirm exact selector in generated
`MacDown-Swift.h` after first build.

## 4. Run code block (Cmd+Enter)

```objc
static NSDictionary *MPRunCommandMap(void)
{
    // language → @[interpreter, file extension]; shell languages paste raw
    return @{@"python": @[@"python3 -u", @"py"],
             @"js": @[@"node", @"js"],
             @"javascript": @[@"node", @"js"]};
}

- (IBAction)runCodeBlock:(id)sender
{
    NSRange sel = self.editor.selectedRange;
    MPFencedCodeBlock *block =
        [MPFencedCodeBlock blockInString:self.editor.string
                              atLocation:sel.location];
    if (!block)
    {
        NSBeep();
        return;
    }

    NSString *lang = block.language;
    BOOL isShell = [@[@"sh", @"bash", @"zsh", @"shell", @""] containsObject:lang];
    NSArray *entry = MPRunCommandMap()[lang];
    if (!isShell && !entry)
    {
        NSBeep();   // unmapped language
        return;
    }

    if (!self.terminalVisible)
        [self toggleTerminal:nil];

    if (isShell)
    {
        [self.terminalController feedWithCommand:block.body];
    }
    else
    {
        NSString *name = [NSString stringWithFormat:@"macdown-run-%@.%@",
                          NSUUID.UUID.UUIDString, entry[1]];
        NSString *path =
            [NSTemporaryDirectory() stringByAppendingPathComponent:name];
        NSError *error = nil;
        if (![block.body writeToFile:path atomically:YES
                            encoding:NSUTF8StringEncoding error:&error])
        {
            NSBeep();
            return;
        }
        NSString *cmd = [NSString stringWithFormat:@"%@ '%@'", entry[0], path];
        [self.terminalController feedWithCommand:cmd];
    }
}
```

Swift `feed(command:)` surfaces as `feedWithCommand:` — confirm in
`MacDown-Swift.h`.

## 5. Teardown (existing close, MPDocument.m:473)

Inside `- (void)close`, before `[super close]` (:499), after the existing
double-call guard:

```objc
[self.terminalController terminate];
self.terminalController = nil;
```

## 6. Menu items (MainMenu.xib)

View menu: "Toggle Terminal", action `toggleTerminal:`, key `` ` `` +
Cmd (keyEquivalent="`"). New menu item near the existing editor/preview
items: "Run Code Block", action `runCodeBlock:`, keyEquivalent = Cmd+Enter
(U+000D with command modifier). Both target First Responder → route to
MPDocument. Verified 2026-07-05: neither shortcut is taken in any XIB or
in code.

## 7. Validation

`MPDocument` likely implements `validateUserInterfaceItem:` or menu
validation — add cases so both actions are enabled whenever there is a
window (runCodeBlock: may stay always-enabled; it beeps on no-fence).
