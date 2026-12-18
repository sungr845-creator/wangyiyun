#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static void (*orig)(id, SEL, UIViewController *, BOOL, void (^)(void));

static void hooked(id self, SEL _cmd, UIViewController *vc, BOOL animated, void (^done)(void)) {
    UIViewController *top = vc;
    if ([vc isKindOfClass:[UINavigationController class]])
        top = ((UINavigationController *)vc).viewControllers.firstObject;

    if ([NSStringFromClass([top class]) isEqualToString:@"XXPopupViewController"]) {
        vc.view.alpha = 0;
        orig(self, _cmd, vc, NO, ^{
            if (done) done();
            dispatch_async(dispatch_get_main_queue(), ^{
                SEL s1 = NSSelectorFromString(@"dismissTapped");
                SEL s2 = NSSelectorFromString(@"dismissPopup");
                if ([top respondsToSelector:s1]) [top performSelector:s1];
                else if ([top respondsToSelector:s2]) [top performSelector:s2];
            });
        });
        return;
    }
    orig(self, _cmd, vc, animated, done);
}

__attribute__((constructor)) static void init(void) {
    SEL sel = @selector(presentViewController:animated:completion:);
    Method m = class_getInstanceMethod([UIViewController class], sel);
    orig = (void *)method_setImplementation(m, (IMP)hooked);
}
