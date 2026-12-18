#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static void (*origLoad)(id, SEL);

static void hookedLoad(UIViewController *self, SEL _cmd) {
    origLoad(self, _cmd);
    if (![NSStringFromClass([self class]) isEqualToString:@"XXPopupViewController"]) return;

    self.view.alpha = 0;
    dispatch_async(dispatch_get_main_queue(), ^{
        self.view.alpha = 0;
        self.view.userInteractionEnabled = NO;
        SEL s1 = NSSelectorFromString(@"dismissTapped");
        SEL s2 = NSSelectorFromString(@"dismissPopup");
        if ([self respondsToSelector:s1]) [self performSelector:s1];
        else if ([self respondsToSelector:s2]) [self performSelector:s2];
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        if (self.view.superview) [self.view removeFromSuperview];
    });
}

__attribute__((constructor)) static void init(void) {
    Method m = class_getInstanceMethod([UIViewController class], @selector(viewDidLoad));
    origLoad = (void *)method_setImplementation(m, (IMP)hookedLoad);
}
