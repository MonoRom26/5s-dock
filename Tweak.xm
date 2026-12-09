#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
@end

@interface SBIconListView : UIView
- (NSArray *)icons;
- (SBIconView *)viewForIcon:(id)icon;
@end

@interface SBIconScrollView : UIScrollView
@end

@interface SBDockView : UIView
- (UIView *)backgroundView;
@end

@interface SBFloatingDockView : UIView
- (UIView *)backgroundView;
@end

@interface UISegmentedControl (LegacyCompat)
- (void)setSelectedSegmentTintColor:(UIColor *)color;
@end

static const void *kWheelAngleKey = &kWheelAngleKey;
static const void *kWheelVelocityKey = &kWheelVelocityKey;
static const void *kDisplayLinkKey = &kDisplayLinkKey;
static const void *kLastTimestampKey = &kLastTimestampKey;
static const void *kGestureAddedKey = &kGestureAddedKey;
static const void *kClockViewKey = &kClockViewKey;
static const void *kModeControlKey = &kModeControlKey;
static const void *kClockPageKey = &kClockPageKey;
static const void *kWatchPageKey = &kWatchPageKey;
static const void *kTimeLabelKey = &kTimeLabelKey;
static const void *kDateLabelKey = &kDateLabelKey;
static const void *kBatteryLabelKey = &kBatteryLabelKey;
static const void *kWatchLabelKey = &kWatchLabelKey;
static const void *kStartStopBtnKey = &kStartStopBtnKey;
static const void *kResetBtnKey = &kResetBtnKey;
static const void *kClockTimerKey = &kClockTimerKey;
static const void *kWatchDisplayLinkKey = &kWatchDisplayLinkKey;
static const void *kWatchRunningKey = &kWatchRunningKey;
static const void *kWatchStartTimeKey = &kWatchStartTimeKey;
static const void *kWatchAccumulatedKey = &kWatchAccumulatedKey;
static const void *kAutoSpinTimerKey = &kAutoSpinTimerKey;
static const void *kAutoSpinningKey = &kAutoSpinningKey;
static const void *kCachedIconViewsKey = &kCachedIconViewsKey;
static const void *kIsUpdatingLayoutKey = &kIsUpdatingLayoutKey;

static const void *kAssistiveNeonContainerKey = &kAssistiveNeonContainerKey;
static const void *kAssistiveNeonGlowKey      = &kAssistiveNeonGlowKey;
static const void *kAssistiveNeonCoreKey      = &kAssistiveNeonCoreKey;
static const void *kDockNeonBgViewKey         = &kDockNeonBgViewKey;

static NSArray *RRNeonRainbowColors(NSInteger offset) {
    NSArray *base = @[
        (id)[UIColor colorWithRed:1.00 green:0.08 blue:0.45 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:1.00 green:0.85 blue:0.05 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.05 green:1.00 blue:0.55 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.05 green:0.75 blue:1.00 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.68 green:0.15 blue:1.00 alpha:1.0].CGColor
    ];
    NSMutableArray *shifted = [NSMutableArray arrayWithCapacity:base.count + 1];
    for (NSUInteger i = 0; i < base.count; i++) {
        [shifted addObject:base[(i + offset) % base.count]];
    }
    [shifted addObject:shifted[0]];
    return shifted;
}

static void RRUpdateNeonBorderLayout(UIView *view) {
    CALayer *container = objc_getAssociatedObject(view, kAssistiveNeonContainerKey);
    CAGradientLayer *glowLayer = objc_getAssociatedObject(view, kAssistiveNeonGlowKey);
    CAGradientLayer *coreLayer = objc_getAssociatedObject(view, kAssistiveNeonCoreKey);
    if (!container || !glowLayer || !coreLayer) return;

    CGRect bounds = view.bounds;
    CGFloat w = bounds.size.width;
    CGFloat h = bounds.size.height;
    if (w <= 0.0 || h <= 0.0) return;

    CGFloat cornerRadius = view.layer.cornerRadius > 0.0 ? view.layer.cornerRadius : 18.0;
    CGFloat glowExpand = 6.0;
    CGRect glowBounds = CGRectInset(bounds, -glowExpand, -glowExpand);

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    container.frame = bounds;
    glowLayer.frame = glowBounds;
    coreLayer.frame = bounds;

    CAShapeLayer *glowMask = (CAShapeLayer *)glowLayer.mask;
    glowMask.frame = glowLayer.bounds;
    glowMask.lineWidth = 7.0;
    glowMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(glowLayer.bounds, 3.0, 3.0)
                                              cornerRadius:cornerRadius + 2.0].CGPath;

    CAShapeLayer *coreMask = (CAShapeLayer *)coreLayer.mask;
    coreMask.frame = coreLayer.bounds;
    coreMask.lineWidth = 3.5;
    coreMask.path = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(coreLayer.bounds, 1.5, 1.5)
                                              cornerRadius:cornerRadius].CGPath;

    [CATransaction commit];
}

static void RRApplyClockwiseNeonAnimations(CAGradientLayer *layer, NSString *prefix) {
    CFTimeInterval duration = 1.3;

    CAKeyframeAnimation *colorAnim = [CAKeyframeAnimation animationWithKeyPath:@"colors"];
    colorAnim.values = @[
        RRNeonRainbowColors(0),
        RRNeonRainbowColors(1),
        RRNeonRainbowColors(2),
        RRNeonRainbowColors(3),
        RRNeonRainbowColors(4),
        RRNeonRainbowColors(0)
    ];
    colorAnim.duration = duration;
    colorAnim.repeatCount = HUGE_VALF;
    colorAnim.removedOnCompletion = NO;

    CAKeyframeAnimation *startAnim = [CAKeyframeAnimation animationWithKeyPath:@"startPoint"];
    startAnim.values = @[
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)]
    ];
    startAnim.duration = duration;
    startAnim.repeatCount = HUGE_VALF;
    startAnim.removedOnCompletion = NO;

    CAKeyframeAnimation *endAnim = [CAKeyframeAnimation animationWithKeyPath:@"endPoint"];
    endAnim.values = @[
        [NSValue valueWithCGPoint:CGPointMake(1.0, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 1.0)]
    ];
    endAnim.duration = duration;
    endAnim.repeatCount = HUGE_VALF;
    endAnim.removedOnCompletion = NO;

    [layer addAnimation:colorAnim forKey:[prefix stringByAppendingString:@"Colors"]];
    [layer addAnimation:startAnim forKey:[prefix stringByAppendingString:@"Start"]];
    [layer addAnimation:endAnim forKey:[prefix stringByAppendingString:@"End"]];
}

static void RRAttachNeonBorderToView(UIView *view) {
    if (!view) return;
    if (objc_getAssociatedObject(view, kAssistiveNeonContainerKey)) {
        RRUpdateNeonBorderLayout(view);
        CAGradientLayer *glowLayer = objc_getAssociatedObject(view, kAssistiveNeonGlowKey);
        CAGradientLayer *coreLayer = objc_getAssociatedObject(view, kAssistiveNeonCoreKey);
        if (glowLayer && ![glowLayer animationForKey:@"rrGlowColors"]) {
            RRApplyClockwiseNeonAnimations(glowLayer, @"rrGlow");
        }
        if (coreLayer && ![coreLayer animationForKey:@"rrCoreColors"]) {
            RRApplyClockwiseNeonAnimations(coreLayer, @"rrCore");
        }
        return;
    }

    view.layer.masksToBounds = NO;

    CALayer *container = [CALayer layer];
    container.frame = view.bounds;
    container.zPosition = 9999;

    CAGradientLayer *glowLayer = [CAGradientLayer layer];
    glowLayer.colors = RRNeonRainbowColors(0);
    glowLayer.startPoint = CGPointMake(0.0, 0.0);
    glowLayer.endPoint = CGPointMake(1.0, 1.0);
    glowLayer.opacity = 0.65;

    CAShapeLayer *glowMask = [CAShapeLayer layer];
    glowMask.lineWidth = 7.0;
    glowMask.fillColor = [UIColor clearColor].CGColor;
    glowMask.strokeColor = [UIColor blackColor].CGColor;
    glowLayer.mask = glowMask;

    CAGradientLayer *coreLayer = [CAGradientLayer layer];
    coreLayer.colors = RRNeonRainbowColors(0);
    coreLayer.startPoint = CGPointMake(0.0, 0.0);
    coreLayer.endPoint = CGPointMake(1.0, 1.0);

    CAShapeLayer *coreMask = [CAShapeLayer layer];
    coreMask.lineWidth = 3.5;
    coreMask.fillColor = [UIColor clearColor].CGColor;
    coreMask.strokeColor = [UIColor blackColor].CGColor;
    coreLayer.mask = coreMask;

    [container addSublayer:glowLayer];
    [container addSublayer:coreLayer];
    [view.layer addSublayer:container];

    objc_setAssociatedObject(view, kAssistiveNeonContainerKey, container, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(view, kAssistiveNeonGlowKey, glowLayer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(view, kAssistiveNeonCoreKey, coreLayer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    RRUpdateNeonBorderLayout(view);
    RRApplyClockwiseNeonAnimations(glowLayer, @"rrGlow");
    RRApplyClockwiseNeonAnimations(coreLayer, @"rrCore");
}

static void RRCleanupNestedDockNeonViews(UIView *rootView, UIView *keepView) {
    for (UIView *sub in [rootView.subviews copy]) {
        if (sub == keepView) continue;
        UIView *nestedNeon = objc_getAssociatedObject(sub, kDockNeonBgViewKey);
        if (nestedNeon) {
            [nestedNeon removeFromSuperview];
            objc_setAssociatedObject(sub, kDockNeonBgViewKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        RRCleanupNestedDockNeonViews(sub, keepView);
    }
}

static BOOL RRIsHomeButtonStyleDevice(void) {
    if (@available(iOS 11.0, *)) {
        UIWindow *keyWin = [UIApplication sharedApplication].keyWindow;
        if (!keyWin) {
            for (UIWindow *win in [UIApplication sharedApplication].windows) {
                if (win.isKeyWindow || win.windowLevel == UIWindowLevelNormal) {
                    keyWin = win;
                    break;
                }
            }
        }
        if (keyWin && keyWin.safeAreaInsets.bottom > 0.0) {
            return NO; // iPhone X and newer (notched / Dynamic Island)
        }
    }
    return YES; // iPhone 7 Plus / 8 Plus / SE (classic flat edge-to-edge dock)
}

static void RRSetupDockNeonBackground(UIView *dockView) {
    if (!dockView || dockView.bounds.size.width <= 0.0 || dockView.bounds.size.height <= 0.0) return;

    // Prevent double neon border when SBFloatingDockView contains an inner SBDockView (common on iPhone X / 7 Plus)
    UIView *parent = dockView.superview;
    while (parent) {
        if ([parent isKindOfClass:objc_getClass("SBDockView")] ||
            [parent isKindOfClass:objc_getClass("SBFloatingDockView")]) {
            UIView *existingSelfNeon = objc_getAssociatedObject(dockView, kDockNeonBgViewKey);
            if (existingSelfNeon) {
                [existingSelfNeon removeFromSuperview];
                objc_setAssociatedObject(dockView, kDockNeonBgViewKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            }
            return;
        }
        parent = parent.superview;
    }

    // Hide all stock dock blur / platter / highlight background views to prevent double lines
    UIView *stockBg = nil;
    if ([dockView respondsToSelector:@selector(backgroundView)]) {
        stockBg = [(id)dockView backgroundView];
    }

    for (UIView *sub in dockView.subviews) {
        if (sub == objc_getAssociatedObject(dockView, kDockNeonBgViewKey)) continue;
        NSString *cls = NSStringFromClass([sub class]);
        if (sub == stockBg ||
            [cls rangeOfString:@"Background"].location != NSNotFound ||
            [cls rangeOfString:@"Platter"].location != NSNotFound ||
            [cls rangeOfString:@"WallpaperEffect"].location != NSNotFound ||
            [sub isKindOfClass:[UIVisualEffectView class]]) {
            if (!stockBg && sub.frame.size.width > 50.0) {
                stockBg = sub;
            }
            sub.hidden = YES;
            sub.alpha = 0.0;
        }
    }

    // Find the dock's SBIconListView (and also hide any inner SBDockView stock background if wrapped in SBFloatingDockView)
    UIView *dockIconList = nil;
    for (UIView *sub in dockView.subviews) {
        if ([sub isKindOfClass:objc_getClass("SBIconListView")]) {
            dockIconList = sub;
            break;
        }
        for (UIView *inner in sub.subviews) {
            NSString *innerCls = NSStringFromClass([inner class]);
            if ([innerCls rangeOfString:@"Background"].location != NSNotFound ||
                [innerCls rangeOfString:@"Platter"].location != NSNotFound ||
                [inner isKindOfClass:[UIVisualEffectView class]]) {
                inner.hidden = YES;
                inner.alpha = 0.0;
            }
            if ([inner isKindOfClass:objc_getClass("SBIconListView")]) {
                dockIconList = inner;
            }
        }
    }

    UIView *neonBg = objc_getAssociatedObject(dockView, kDockNeonBgViewKey);
    if (!neonBg) {
        neonBg = [[UIView alloc] initWithFrame:CGRectZero];
        neonBg.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.82];
        neonBg.userInteractionEnabled = NO;
        neonBg.clipsToBounds = NO;
        [dockView insertSubview:neonBg atIndex:0];
        objc_setAssociatedObject(dockView, kDockNeonBgViewKey, neonBg, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    RRCleanupNestedDockNeonViews(dockView, neonBg);

    BOOL isHomeBtnDevice = RRIsHomeButtonStyleDevice();
    CGRect targetFrame = CGRectZero;
    CGFloat radius = 26.0;

    if (isHomeBtnDevice) {
        // iPhone 7 Plus / 8 Plus: convert stock flat bottom bar into a clean floating pill around dock icons
        if (dockIconList && !CGRectIsEmpty(dockIconList.frame)) {
            CGRect listFrame = [dockIconList.superview convertRect:dockIconList.frame toView:dockView];
            CGFloat pillW = MIN(dockView.bounds.size.width - 24.0, listFrame.size.width + 16.0);
            CGFloat pillH = MIN(dockView.bounds.size.height - 10.0, MAX(78.0, listFrame.size.height - 6.0));
            CGFloat pillX = (dockView.bounds.size.width - pillW) * 0.5;
            CGFloat pillY = listFrame.origin.y + (listFrame.size.height - pillH) * 0.5;
            targetFrame = CGRectMake(pillX, pillY, pillW, pillH);
        } else {
            targetFrame = CGRectInset(dockView.bounds, 12.0, 8.0);
        }
        radius = MIN(26.0, targetFrame.size.height * 0.32);
    } else {
        // iPhone X / XS / 11+: match the native floating dock pill geometry
        if (stockBg && !CGRectIsEmpty(stockBg.frame) && stockBg.frame.size.width > 50.0) {
            targetFrame = [stockBg.superview convertRect:stockBg.frame toView:dockView];
        } else if (dockIconList && !CGRectIsEmpty(dockIconList.frame)) {
            CGRect listFrame = [dockIconList.superview convertRect:dockIconList.frame toView:dockView];
            targetFrame = CGRectInset(listFrame, -8.0, -4.0);
        } else {
            targetFrame = CGRectInset(dockView.bounds, 10.0, 6.0);
        }
        radius = (stockBg && stockBg.layer.cornerRadius > 0.0) ? stockBg.layer.cornerRadius : MIN(30.0, targetFrame.size.height * 0.34);
    }

    neonBg.frame = targetFrame;
    neonBg.layer.cornerRadius = radius;

    if (dockView.subviews.firstObject != neonBg) {
        [dockView sendSubviewToBack:neonBg];
    }

    RRAttachNeonBorderToView(neonBg);
}

@interface SBIconListView (RadialWheel) <UIGestureRecognizerDelegate>
- (BOOL)rr_isExcludedIconList;
- (BOOL)rr_isPageVisible;
- (CGFloat)rr_angle;
- (void)rr_setAngle:(CGFloat)angle;
- (CGFloat)rr_velocity;
- (void)rr_setVelocity:(CGFloat)velocity;
- (BOOL)rr_isAutoSpinning;
- (void)rr_setAutoSpinning:(BOOL)spinning;
- (void)rr_refreshIconViewsCache;
- (void)rr_layoutRadialIcons;
- (void)rr_setupWheelIfNeeded;
- (void)rr_setupCenterCardIfNeeded;
- (void)rr_modeChanged:(UISegmentedControl *)sender;
- (void)rr_updateClockAndBatteryText;
- (void)rr_toggleStopwatch;
- (void)rr_resetStopwatch;
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link;
- (void)rr_stopAllSpinning;
- (void)rr_scheduleAutoSpinAfterDelay;
- (void)rr_startAutoSpin;
- (void)rr_ensureDisplayLinkRunning;
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture;
- (void)rr_stepAnimation:(CADisplayLink *)link;
- (void)rr_onPageBecameVisible;
- (UIScrollView *)rr_parentScrollView;
@end

static void RRTriggerIconListLayout(SBIconListView *self) {
    if (!self) return;
    if ([objc_getAssociatedObject(self, kIsUpdatingLayoutKey) boolValue]) return;
    if ([self rr_isExcludedIconList]) return;

    objc_setAssociatedObject(self, kIsUpdatingLayoutKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    [self rr_refreshIconViewsCache];
    [self rr_setupWheelIfNeeded];
    [self rr_setupCenterCardIfNeeded];
    [self rr_layoutRadialIcons];
    objc_setAssociatedObject(self, kIsUpdatingLayoutKey, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%hook SBDockView

- (void)layoutSubviews {
    %orig;
    RRSetupDockNeonBackground(self);
}

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        RRSetupDockNeonBackground(self);
    }
}

%end

%hook SBFloatingDockView

- (void)layoutSubviews {
    %orig;
    RRSetupDockNeonBackground(self);
}

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        RRSetupDockNeonBackground(self);
    }
}

%end

%hook SBIconListView

- (void)layoutIconsNow {
    %orig;
    RRTriggerIconListLayout(self);
}

- (void)layoutIconsIfNeeded {
    %orig;
    RRTriggerIconListLayout(self);
}

- (void)layoutIconsIfNeeded:(double)arg1 animationType:(long long)arg2 options:(unsigned long long)arg3 {
    %orig;
    RRTriggerIconListLayout(self);
}

- (void)layoutIconsIfNeeded:(double)arg1 domino:(BOOL)arg2 {
    %orig;
    RRTriggerIconListLayout(self);
}

- (void)layoutSubviews {
    %orig;
    RRTriggerIconListLayout(self);
}

- (void)didAddSubview:(UIView *)subview {
    %orig;
    if ([subview isKindOfClass:objc_getClass("SBIconView")]) {
        RRTriggerIconListLayout(self);
    }
}

- (void)didMoveToWindow {
    %orig;
    if (!self.window) {
        [self rr_stopAllSpinning];
    } else {
        RRTriggerIconListLayout(self);
    }
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
    }
    %orig;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    %orig;
    if (![self rr_isExcludedIconList] && [self rr_isPageVisible]) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    NSTimer *clockTimer = objc_getAssociatedObject(self, kClockTimerKey);
    if (clockTimer) [clockTimer invalidate];

    NSTimer *idleTimer = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (idleTimer) [idleTimer invalidate];

    CADisplayLink *link = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (link) [link invalidate];

    CADisplayLink *watchLink = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
    if (watchLink) [watchLink invalidate];

    %orig;
}

%new
- (BOOL)rr_isExcludedIconList {
    NSString *clsName = NSStringFromClass([self class]);
    if ([clsName rangeOfString:@"Dock"].location != NSNotFound ||
        [clsName rangeOfString:@"Folder"].location != NSNotFound ||
        [clsName rangeOfString:@"Library"].location != NSNotFound ||
        [clsName rangeOfString:@"Pod"].location != NSNotFound ||
        [clsName rangeOfString:@"Today"].location != NSNotFound ||
        [clsName rangeOfString:@"Widget"].location != NSNotFound) {
        return YES;
    }

    if (self.bounds.size.width > 0 && self.bounds.size.height > 0) {
        if (self.bounds.size.height < 220.0 || self.bounds.size.width < 220.0) {
            return YES;
        }
    }

    UIView *parent = self.superview;
    while (parent) {
        NSString *pName = NSStringFromClass([parent class]);
        if ([pName rangeOfString:@"Dock"].location != NSNotFound ||
            [pName rangeOfString:@"FolderIconList"].location != NSNotFound ||
            [pName rangeOfString:@"Library"].location != NSNotFound ||
            [pName rangeOfString:@"Pod"].location != NSNotFound ||
            [pName rangeOfString:@"Today"].location != NSNotFound ||
            [pName rangeOfString:@"Widget"].location != NSNotFound) {
            return YES;
        }
        parent = parent.superview;
    }

    return NO;
}

%new
- (BOOL)rr_isPageVisible {
    if (!self.window || self.hidden || self.alpha < 0.05) return NO;
    UIScrollView *scrollView = [self rr_parentScrollView];
    if (!scrollView) return YES;

    CGRect pageFrameInScroll = [self convertRect:self.bounds toView:scrollView];
    CGRect visibleBounds = scrollView.bounds;
    CGRect intersection = CGRectIntersection(pageFrameInScroll, visibleBounds);
    if (CGRectIsNull(intersection) || intersection.size.width < (self.bounds.size.width * 0.25)) {
        return NO;
    }
    return YES;
}

%new
- (CGFloat)rr_angle {
    NSNumber *val = objc_getAssociatedObject(self, kWheelAngleKey);
    return val ? [val doubleValue] : 0.0;
}

%new
- (void)rr_setAngle:(CGFloat)angle {
    objc_setAssociatedObject(self, kWheelAngleKey, @(angle), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (CGFloat)rr_velocity {
    NSNumber *val = objc_getAssociatedObject(self, kWheelVelocityKey);
    return val ? [val doubleValue] : 0.0;
}

%new
- (void)rr_setVelocity:(CGFloat)velocity {
    objc_setAssociatedObject(self, kWheelVelocityKey, @(velocity), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (BOOL)rr_isAutoSpinning {
    NSNumber *val = objc_getAssociatedObject(self, kAutoSpinningKey);
    return [val boolValue];
}

%new
- (void)rr_setAutoSpinning:(BOOL)spinning {
    objc_setAssociatedObject(self, kAutoSpinningKey, @(spinning), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (UIScrollView *)rr_parentScrollView {
    UIView *parent = self.superview;
    while (parent) {
        if ([parent isKindOfClass:[UIScrollView class]]) {
            return (UIScrollView *)parent;
        }
        parent = parent.superview;
    }
    return nil;
}

%new
- (void)rr_refreshIconViewsCache {
    Class iconViewClass = objc_getClass("SBIconView");
    NSArray *subviewsSnapshot = [self.subviews copy];
    NSMutableArray *iconViews = [NSMutableArray arrayWithCapacity:subviewsSnapshot.count];
    for (UIView *subview in subviewsSnapshot) {
        if ([subview isKindOfClass:iconViewClass] && !subview.hidden && subview.superview == self) {
            [iconViews addObject:subview];
        }
    }
    objc_setAssociatedObject(self, kCachedIconViewsKey, iconViews, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_setupWheelIfNeeded {
    NSNumber *added = objc_getAssociatedObject(self, kGestureAddedKey);
    if ([added boolValue]) return;
    objc_setAssociatedObject(self, kGestureAddedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(rr_handlePan:)];
    pan.cancelsTouchesInView = NO;
    pan.delegate = self;
    [self addGestureRecognizer:pan];

    [self rr_scheduleAutoSpinAfterDelay];
}

%new
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if (![gestureRecognizer isKindOfClass:[UIPanGestureRecognizer class]]) return YES;
    if (![self rr_isPageVisible]) return NO;

    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:self];
    CGPoint location = [pan locationInView:self];

    CGPoint center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    CGFloat dx = location.x - center.x;
    CGFloat dy = location.y - center.y;
    CGFloat dist = hypot(dx, dy);
    CGFloat ringRadius = MIN(self.bounds.size.width, self.bounds.size.height) * 0.42;

    if (dist > (ringRadius * 0.48)) {
        return YES;
    }

    if (fabs(velocity.x) > fabs(velocity.y) * 1.15) {
        return NO;
    }

    return YES;
}

%new
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return NO;
}

%new
- (void)rr_setupCenterCardIfNeeded {
    UIView *card = objc_getAssociatedObject(self, kClockViewKey);
    if (!card) {
        CGFloat cardW = 166.0;
        CGFloat cardH = 136.0;
        card = [[UIView alloc] initWithFrame:CGRectMake(0, 0, cardW, cardH)];
        card.backgroundColor = [UIColor colorWithWhite:0.06 alpha:0.82];
        card.layer.cornerRadius = 18.0;
        card.clipsToBounds = NO;
        card.userInteractionEnabled = YES;

        RRAttachNeonBorderToView(card);

        UISegmentedControl *modeControl = [[UISegmentedControl alloc] initWithItems:@[@"Clock", @"Watch"]];
        modeControl.frame = CGRectMake(12, 9, cardW - 24, 24);
        modeControl.selectedSegmentIndex = 0;
        if ([modeControl respondsToSelector:@selector(setSelectedSegmentTintColor:)]) {
            [modeControl setSelectedSegmentTintColor:[UIColor colorWithRed:0.05 green:0.75 blue:1.00 alpha:0.95]];
        } else if ([modeControl respondsToSelector:@selector(setTintColor:)]) {
            modeControl.tintColor = [UIColor colorWithRed:0.05 green:0.75 blue:1.00 alpha:1.0];
        }
        NSDictionary *textAttrs = @{
            NSFontAttributeName: [UIFont boldSystemFontOfSize:11.0],
            NSForegroundColorAttributeName: [UIColor whiteColor]
        };
        [modeControl setTitleTextAttributes:textAttrs forState:UIControlStateNormal];
        [modeControl setTitleTextAttributes:textAttrs forState:UIControlStateSelected];
        [modeControl addTarget:self action:@selector(rr_modeChanged:) forControlEvents:UIControlEventValueChanged];
        [card addSubview:modeControl];

        UIView *clockPage = [[UIView alloc] initWithFrame:CGRectMake(0, 36, cardW, cardH - 36)];
        clockPage.backgroundColor = [UIColor clearColor];

        UILabel *timeLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 2, cardW - 8, 42)];
        timeLabel.backgroundColor = [UIColor clearColor];
        timeLabel.textColor = [UIColor whiteColor];
        timeLabel.textAlignment = NSTextAlignmentCenter;
        timeLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:35.0] ?: [UIFont systemFontOfSize:35.0];
        timeLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.7];
        timeLabel.shadowOffset = CGSizeMake(0, 1);

        UILabel *dateLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 45, cardW - 8, 20)];
        dateLabel.backgroundColor = [UIColor clearColor];
        dateLabel.textColor = [UIColor colorWithWhite:0.95 alpha:0.95];
        dateLabel.textAlignment = NSTextAlignmentCenter;
        dateLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:13.0] ?: [UIFont boldSystemFontOfSize:13.0];

        UILabel *batteryLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 68, cardW - 8, 22)];
        batteryLabel.backgroundColor = [UIColor clearColor];
        batteryLabel.textColor = [UIColor colorWithRed:0.18 green:0.92 blue:0.45 alpha:1.0];
        batteryLabel.textAlignment = NSTextAlignmentCenter;
        batteryLabel.font = [UIFont boldSystemFontOfSize:14.0];

        [clockPage addSubview:timeLabel];
        [clockPage addSubview:dateLabel];
        [clockPage addSubview:batteryLabel];
        [card addSubview:clockPage];

        UIView *watchPage = [[UIView alloc] initWithFrame:CGRectMake(0, 36, cardW, cardH - 36)];
        watchPage.backgroundColor = [UIColor clearColor];
        watchPage.hidden = YES;

        UILabel *watchLabel = [[UILabel alloc] initWithFrame:CGRectMake(4, 8, cardW - 8, 40)];
        watchLabel.backgroundColor = [UIColor clearColor];
        watchLabel.textColor = [UIColor whiteColor];
        watchLabel.textAlignment = NSTextAlignmentCenter;
        watchLabel.text = @"00:00.00";
        watchLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:30.0] ?: [UIFont systemFontOfSize:30.0];
        watchLabel.adjustsFontSizeToFitWidth = YES;

        UIButton *startStopBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        startStopBtn.frame = CGRectMake(12, 56, 66, 28);
        startStopBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.72 blue:0.32 alpha:0.95];
        startStopBtn.layer.cornerRadius = 8.0;
        startStopBtn.titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        [startStopBtn setTitle:@"Start" forState:UIControlStateNormal];
        [startStopBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [startStopBtn addTarget:self action:@selector(rr_toggleStopwatch) forControlEvents:UIControlEventTouchUpInside];

        UIButton *resetBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        resetBtn.frame = CGRectMake(cardW - 78, 56, 66, 28);
        resetBtn.backgroundColor = [UIColor colorWithWhite:0.32 alpha:0.92];
        resetBtn.layer.cornerRadius = 8.0;
        resetBtn.titleLabel.font = [UIFont boldSystemFontOfSize:12.0];
        [resetBtn setTitle:@"Reset" forState:UIControlStateNormal];
        [resetBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [resetBtn addTarget:self action:@selector(rr_resetStopwatch) forControlEvents:UIControlEventTouchUpInside];

        [watchPage addSubview:watchLabel];
        [watchPage addSubview:startStopBtn];
        [watchPage addSubview:resetBtn];
        [card addSubview:watchPage];

        [self addSubview:card];

        objc_setAssociatedObject(self, kClockViewKey, card, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kModeControlKey, modeControl, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kClockPageKey, clockPage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchPageKey, watchPage, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kTimeLabelKey, timeLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kDateLabelKey, dateLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kBatteryLabelKey, batteryLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchLabelKey, watchLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kStartStopBtnKey, startStopBtn, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kResetBtnKey, resetBtn, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        [UIDevice currentDevice].batteryMonitoringEnabled = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateClockAndBatteryText)
                                                     name:UIDeviceBatteryLevelDidChangeNotification
                                                   object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(rr_updateClockAndBatteryText)
                                                     name:UIDeviceBatteryStateDidChangeNotification
                                                   object:nil];

        [self rr_updateClockAndBatteryText];

        NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:1.0
                                                          target:self
                                                        selector:@selector(rr_updateClockAndBatteryText)
                                                        userInfo:nil
                                                         repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:timer forMode:NSRunLoopCommonModes];
        objc_setAssociatedObject(self, kClockTimerKey, timer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (self.bounds.size.width > 0 && self.bounds.size.height > 0) {
        card.center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
        RRAttachNeonBorderToView(card);
        if (self.subviews.firstObject != card) {
            [self sendSubviewToBack:card];
        }
    }
}

%new
- (void)rr_modeChanged:(UISegmentedControl *)sender {
    UIView *clockPage = objc_getAssociatedObject(self, kClockPageKey);
    UIView *watchPage = objc_getAssociatedObject(self, kWatchPageKey);
    if (!clockPage || !watchPage) return;

    BOOL showWatch = (sender.selectedSegmentIndex == 1);
    UIView *fromView = showWatch ? clockPage : watchPage;
    UIView *toView = showWatch ? watchPage : clockPage;

    [UIView transitionWithView:fromView.superview
                      duration:0.32
                       options:UIViewAnimationOptionTransitionFlipFromLeft | UIViewAnimationOptionShowHideTransitionViews
                    animations:^{
                        fromView.hidden = YES;
                        toView.hidden = NO;
                    }
                    completion:nil];
}

%new
- (void)rr_updateClockAndBatteryText {
    UILabel *timeLabel = objc_getAssociatedObject(self, kTimeLabelKey);
    UILabel *dateLabel = objc_getAssociatedObject(self, kDateLabelKey);
    UILabel *batteryLabel = objc_getAssociatedObject(self, kBatteryLabelKey);
    if (!timeLabel || !dateLabel) return;

    NSDate *now = [NSDate date];

    static NSDateFormatter *timeFormatter = nil;
    static NSDateFormatter *dateFormatter = nil;
    if (!timeFormatter) {
        timeFormatter = [[NSDateFormatter alloc] init];
        [timeFormatter setDateFormat:@"HH:mm"];
    }
    if (!dateFormatter) {
        dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateFormat:@"EEE, MMM d"];
    }

    timeLabel.text = [timeFormatter stringFromDate:now];
    dateLabel.text = [dateFormatter stringFromDate:now];

    if (batteryLabel) {
        UIDevice *dev = [UIDevice currentDevice];
        dev.batteryMonitoringEnabled = YES;
        float level = dev.batteryLevel;
        NSInteger pct = (level < 0.0f) ? 100 : (NSInteger)roundf(level * 100.0f);
        UIDeviceBatteryState state = dev.batteryState;
        BOOL isCharging = (state == UIDeviceBatteryStateCharging || state == UIDeviceBatteryStateFull);

        if (isCharging) {
            batteryLabel.textColor = [UIColor colorWithRed:0.18 green:0.95 blue:0.45 alpha:1.0];
            batteryLabel.text = [NSString stringWithFormat:@"\u26A1 %ld%%", (long)pct];
        } else {
            batteryLabel.textColor = [UIColor colorWithRed:1.00 green:0.26 blue:0.26 alpha:1.0];
            batteryLabel.text = [NSString stringWithFormat:@"%ld%%", (long)pct];
        }
    }
}

%new
- (void)rr_toggleStopwatch {
    BOOL running = [objc_getAssociatedObject(self, kWatchRunningKey) boolValue];
    UIButton *startStopBtn = objc_getAssociatedObject(self, kStartStopBtnKey);

    if (!running) {
        objc_setAssociatedObject(self, kWatchRunningKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchStartTimeKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        if (startStopBtn) {
            [startStopBtn setTitle:@"Pause" forState:UIControlStateNormal];
            startStopBtn.backgroundColor = [UIColor colorWithRed:0.88 green:0.52 blue:0.12 alpha:0.95];
        }

        CADisplayLink *link = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
        if (!link) {
            link = [CADisplayLink displayLinkWithTarget:self selector:@selector(rr_updateStopwatchDisplay:)];
            [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
            objc_setAssociatedObject(self, kWatchDisplayLinkKey, link, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    } else {
        CFTimeInterval start = [objc_getAssociatedObject(self, kWatchStartTimeKey) doubleValue];
        CFTimeInterval acc = [objc_getAssociatedObject(self, kWatchAccumulatedKey) doubleValue];
        acc += (CACurrentMediaTime() - start);

        objc_setAssociatedObject(self, kWatchAccumulatedKey, @(acc), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(self, kWatchRunningKey, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        if (startStopBtn) {
            [startStopBtn setTitle:@"Start" forState:UIControlStateNormal];
            startStopBtn.backgroundColor = [UIColor colorWithRed:0.16 green:0.72 blue:0.32 alpha:0.95];
        }

        CADisplayLink *link = objc_getAssociatedObject(self, kWatchDisplayLinkKey);
        if (link) {
            [link invalidate];
            objc_setAssociatedObject(self, kWatchDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
}

%new
- (void)rr_resetStopwatch {
    BOOL running = [objc_getAssociatedObject(self, kWatchRunningKey) boolValue];
    objc_setAssociatedObject(self, kWatchAccumulatedKey, @(0.0), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    if (running) {
        objc_setAssociatedObject(self, kWatchStartTimeKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    UILabel *watchLabel = objc_getAssociatedObject(self, kWatchLabelKey);
    if (watchLabel) {
        watchLabel.text = @"00:00.00";
    }
}

%new
- (void)rr_updateStopwatchDisplay:(CADisplayLink *)link {
    UILabel *watchLabel = objc_getAssociatedObject(self, kWatchLabelKey);
    if (!watchLabel) return;

    CFTimeInterval start = [objc_getAssociatedObject(self, kWatchStartTimeKey) doubleValue];
    CFTimeInterval acc = [objc_getAssociatedObject(self, kWatchAccumulatedKey) doubleValue];
    CFTimeInterval elapsed = acc + (CACurrentMediaTime() - start);

    NSInteger totalHundredths = (NSInteger)(elapsed * 100.0);
    NSInteger minutes = (totalHundredths / 6000) % 100;
    NSInteger seconds = (totalHundredths / 100) % 60;
    NSInteger hundredths = totalHundredths % 100;

    watchLabel.text = [NSString stringWithFormat:@"%02ld:%02ld.%02ld", (long)minutes, (long)seconds, (long)hundredths];
}

%new
- (void)rr_stopAllSpinning {
    NSTimer *idleTimer = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (idleTimer) {
        [idleTimer invalidate];
        objc_setAssociatedObject(self, kAutoSpinTimerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    [self rr_setAutoSpinning:NO];
    [self rr_setVelocity:0.0];

    CADisplayLink *existingLink = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (existingLink) {
        [existingLink invalidate];
        objc_setAssociatedObject(self, kDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

%new
- (void)rr_scheduleAutoSpinAfterDelay {
    NSTimer *existing = objc_getAssociatedObject(self, kAutoSpinTimerKey);
    if (existing) {
        [existing invalidate];
    }

    if (![self rr_isPageVisible]) return;

    NSTimer *idleTimer = [NSTimer scheduledTimerWithTimeInterval:2.00
                                                          target:self
                                                        selector:@selector(rr_startAutoSpin)
                                                        userInfo:nil
                                                         repeats:NO];
    [[NSRunLoop mainRunLoop] addTimer:idleTimer forMode:NSRunLoopCommonModes];
    objc_setAssociatedObject(self, kAutoSpinTimerKey, idleTimer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%new
- (void)rr_startAutoSpin {
    objc_setAssociatedObject(self, kAutoSpinTimerKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (![self rr_isPageVisible]) return;

    [self rr_setAutoSpinning:YES];
    [self rr_setVelocity:1.00];
    [self rr_ensureDisplayLinkRunning];
}

%new
- (void)rr_ensureDisplayLinkRunning {
    CADisplayLink *existingLink = objc_getAssociatedObject(self, kDisplayLinkKey);
    if (!existingLink) {
        objc_setAssociatedObject(self, kLastTimestampKey, @(CACurrentMediaTime()), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        CADisplayLink *link = [CADisplayLink displayLinkWithTarget:self selector:@selector(rr_stepAnimation:)];
        [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
        objc_setAssociatedObject(self, kDisplayLinkKey, link, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

%new
- (void)rr_onPageBecameVisible {
    if ([self rr_isExcludedIconList]) return;
    RRTriggerIconListLayout(self);
    UIView *card = objc_getAssociatedObject(self, kClockViewKey);
    if (card) {
        RRAttachNeonBorderToView(card);
    }
    if (![self rr_isAutoSpinning] && fabs([self rr_velocity]) < 0.05) {
        [self rr_scheduleAutoSpinAfterDelay];
    }
}

%new
- (void)rr_layoutRadialIcons {
    if ([self rr_isExcludedIconList]) return;

    NSArray *iconViews = objc_getAssociatedObject(self, kCachedIconViewsKey);
    if (!iconViews || iconViews.count == 0) {
        [self rr_refreshIconViewsCache];
        iconViews = objc_getAssociatedObject(self, kCachedIconViewsKey);
    }

    NSUInteger count = iconViews.count;
    if (count == 0) return;

    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    if (width <= 0 || height <= 0) return;

    CGFloat centerX = width * 0.5;
    CGFloat centerY = height * 0.5;
    CGFloat radius = MIN(width, height) * 0.42;
    CGFloat baseAngle = [self rr_angle];
    CGFloat step = (2.0 * M_PI) / (CGFloat)count;

    CGFloat circumference = 2.0 * M_PI * radius;
    CGFloat iconWidth = ((UIView *)iconViews[0]).bounds.size.width;
    CGFloat scale = 1.0;
    if (iconWidth > 0 && (iconWidth * count) > (circumference * 0.85)) {
        scale = (circumference * 0.85) / (iconWidth * count);
        scale = MAX(0.55, MIN(1.0, scale));
    }

    [CATransaction begin];
    [CATransaction setDisableActions:YES];

    for (NSUInteger i = 0; i < count; i++) {
        UIView *iconView = iconViews[i];
        if (!iconView.superview) continue;

        CGFloat theta = baseAngle + (i * step) - M_PI_2;

        CGFloat x = centerX + radius * cos(theta);
        CGFloat y = centerY + radius * sin(theta);

        CALayer *layer = iconView.layer;
        if (!layer.shouldRasterize) {
            layer.shouldRasterize = YES;
            layer.rasterizationScale = [UIScreen mainScreen].scale;
        }
        layer.position = CGPointMake(x, y);

        CGFloat rotation = theta + M_PI_2;
        CGAffineTransform transform = CGAffineTransformMakeRotation(rotation);
        if (scale < 0.999) {
            transform = CGAffineTransformScale(transform, scale, scale);
        }
        layer.affineTransform = transform;
    }

    [CATransaction commit];
}

%new
- (void)rr_handlePan:(UIPanGestureRecognizer *)gesture {
    if (![self rr_isPageVisible]) return;

    CGPoint center = CGPointMake(self.bounds.size.width * 0.5, self.bounds.size.height * 0.5);
    CGPoint location = [gesture locationInView:self];
    CGPoint velocity = [gesture velocityInView:self];

    CGFloat dx = location.x - center.x;
    CGFloat dy = location.y - center.y;
    CGFloat distSq = dx * dx + dy * dy;

    if (gesture.state == UIGestureRecognizerStateBegan) {
        [self rr_stopAllSpinning];
    } else if (gesture.state == UIGestureRecognizerStateChanged) {
        CGPoint translation = [gesture translationInView:self];
        [gesture setTranslation:CGPointZero inView:self];

        if (distSq > 64.0) {
            CGFloat dTheta = (dx * translation.y - dy * translation.x) / distSq;
            [self rr_setAngle:[self rr_angle] + dTheta];
            [self rr_layoutRadialIcons];
        }
    } else if (gesture.state == UIGestureRecognizerStateEnded || gesture.state == UIGestureRecognizerStateCancelled || gesture.state == UIGestureRecognizerStateFailed) {
        if (distSq > 64.0) {
            CGFloat angularVel = (dx * velocity.y - dy * velocity.x) / distSq;
            angularVel = MAX(-15.0, MIN(15.0, angularVel));
            [self rr_setAutoSpinning:NO];
            [self rr_setVelocity:angularVel];
            [self rr_ensureDisplayLinkRunning];
        } else {
            [self rr_scheduleAutoSpinAfterDelay];
        }
    }
}

%new
- (void)rr_stepAnimation:(CADisplayLink *)link {
    if (![self rr_isPageVisible]) {
        [self rr_stopAllSpinning];
        return;
    }

    CFTimeInterval now = link.timestamp;
    CFTimeInterval last = [objc_getAssociatedObject(self, kLastTimestampKey) doubleValue];
    CFTimeInterval dt = (last > 0) ? (now - last) : (1.0 / 60.0);
    if (dt <= 0 || dt > 0.1) dt = 1.0 / 60.0;
    objc_setAssociatedObject(self, kLastTimestampKey, @(now), OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    if ([self rr_isAutoSpinning]) {
        CGFloat vel = [self rr_velocity];
        [self rr_setAngle:[self rr_angle] + vel * dt];
        [self rr_layoutRadialIcons];
        return;
    }

    CGFloat vel = [self rr_velocity];
    if (fabs(vel) < 0.05) {
        [link invalidate];
        objc_setAssociatedObject(self, kDisplayLinkKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self rr_setVelocity:0.0];
        [self rr_scheduleAutoSpinAfterDelay];
        return;
    }

    [self rr_setAngle:[self rr_angle] + vel * dt];
    [self rr_setVelocity:vel * pow(0.94, dt * 60.0)];
    [self rr_layoutRadialIcons];
}

%end

%hook SBIconScrollView

- (void)layoutSubviews {
    %orig;
    NSArray *subs = [self.subviews copy];
    for (UIView *sub in subs) {
        if ([sub isKindOfClass:objc_getClass("SBIconListView")]) {
            SBIconListView *listView = (SBIconListView *)sub;
            if ([listView rr_isPageVisible]) {
                [listView rr_onPageBecameVisible];
            } else {
                [listView rr_stopAllSpinning];
            }
        }
    }
}

%end

%ctor {
    %init;
}
