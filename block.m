#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static void (*origAppear)(id, SEL, BOOL);

static void hookedAppear(UIViewController *self, SEL _cmd, BOOL animated) {
    origAppear(self, _cmd, animated);
    if ([NSStringFromClass([self class]) isEqualToString:@"XXPopupViewController"]) {
        self.view.alpha = 0;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            if ([self respondsToSelector:@selector(dismissTapped)])
                [self performSelector:@selector(dismissTapped)];
        });
    }
}

__attribute__((constructor)) static void init(void) {
    Method m = class_getInstanceMethod([UIViewController class], @selector(viewDidAppear:));
    origAppear = (void *)method_setImplementation(m, (IMP)hookedAppear);
}
