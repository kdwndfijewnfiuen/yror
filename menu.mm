#import <UIKit/UIKit.h>
#include "patch.h"

@interface YwpModMenu : NSObject
+ (void)install;
@end

@interface YwpModPanel : UIView
@end

@implementation YwpModPanel {
  UIScrollView *_scroll;
}
- (instancetype)initWithFrame:(CGRect)frame {
  self = [super initWithFrame:frame];
  if (self) {
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.88];
    self.layer.cornerRadius = 14;
    self.clipsToBounds = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(12, 8, frame.size.width - 60, 28)];
    title.text = @"YWP Mod";
    title.textColor = [UIColor whiteColor];
    title.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [self addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(frame.size.width - 44, 6, 36, 32);
    [close setTitle:@"✕" forState:UIControlStateNormal];
    [close setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [close addTarget:self action:@selector(onClose) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:close];

    _scroll = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 40, frame.size.width, frame.size.height - 40)];
    [self addSubview:_scroll];

    struct { const char *key; NSString *label; } items[] = {
      {"speed3", @"3倍速"},
      {"onepan", @"ワンパン"},
      {"invincible", @"無敵"},
      {"skill", @"即技"},
      {"fever", @"即フィーバー"},
      {"bonus", @"ボーナス玉"},
      {"nodrop", @"妖怪ドロップ無効"},
      {"straight", @"ステージ直線"},
      {"result_skip", @"リザルトスキップ"},
      {"levelup_skip", @"レベルアップ画面スキップ"},
      {"clear_time10", @"クリアタイム約10秒"},
    };
    CGFloat y = 4;
    for (size_t i = 0; i < sizeof(items)/sizeof(items[0]); i++) {
      UIView *row = [[UIView alloc] initWithFrame:CGRectMake(0, y, frame.size.width, 44)];
      UILabel *lb = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, frame.size.width - 80, 44)];
      lb.text = items[i].label;
      lb.textColor = [UIColor whiteColor];
      lb.font = [UIFont systemFontOfSize:14];
      [row addSubview:lb];

      UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
      sw.center = CGPointMake(frame.size.width - 40, 22);
      sw.tag = (NSInteger)i;
      // store key in accessibilityIdentifier
      sw.accessibilityIdentifier = [NSString stringWithUTF8String:items[i].key];
      [sw addTarget:self action:@selector(onToggle:) forControlEvents:UIControlEventValueChanged];
      [row addSubview:sw];
      [_scroll addSubview:row];
      y += 44;
    }
    _scroll.contentSize = CGSizeMake(frame.size.width, y + 12);
  }
  return self;
}
- (void)onToggle:(UISwitch *)sw {
  const char *key = sw.accessibilityIdentifier.UTF8String;
  if (!key) return;
  bool ok = ywp_apply_named(key, sw.isOn);
  if (!ok && sw.isOn) {
    sw.on = NO;
  }
}
- (void)onClose {
  self.hidden = YES;
}
@end

@implementation YwpModMenu

+ (void)install {
  dispatch_async(dispatch_get_main_queue(), ^{
    UIWindow *win = nil;
    if (@available(iOS 13.0, *)) {
      for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) continue;
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) {
          if (w.isKeyWindow) { win = w; break; }
        }
        if (!win) win = ((UIWindowScene *)scene).windows.firstObject;
        if (win) break;
      }
    }
    if (!win) win = [UIApplication sharedApplication].keyWindow;
    if (!win) return;

    // フローティング開くボタン
    UIButton *fab = [UIButton buttonWithType:UIButtonTypeSystem];
    fab.frame = CGRectMake(12, 120, 52, 52);
    fab.backgroundColor = [[UIColor systemBlueColor] colorWithAlphaComponent:0.9];
    fab.layer.cornerRadius = 26;
    [fab setTitle:@"M" forState:UIControlStateNormal];
    [fab setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    fab.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    fab.tag = 0x5957504D; // YWPM

    CGFloat pw = 280, ph = 420;
    YwpModPanel *panel = [[YwpModPanel alloc] initWithFrame:CGRectMake(16, 180, pw, ph)];
    panel.hidden = YES;
    panel.tag = 0x59575050; // YWPP

    [fab addAction:[UIAction actionWithHandler:^(__kindof UIAction * _Nonnull action) {
      panel.hidden = !panel.hidden;
    }] forControlEvents:UIControlEventTouchUpInside];

    // ドラッグ移動
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    [fab addGestureRecognizer:pan];

    [win addSubview:panel];
    [win addSubview:fab];
    [win bringSubviewToFront:panel];
    [win bringSubviewToFront:fab];
  });
}

+ (void)onPan:(UIPanGestureRecognizer *)pan {
  UIView *v = pan.view;
  CGPoint t = [pan translationInView:v.superview];
  v.center = CGPointMake(v.center.x + t.x, v.center.y + t.y);
  [pan setTranslation:CGPointZero inView:v.superview];
}
@end

__attribute__((constructor))
static void ywp_mod_entry(void) {
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)),
                 dispatch_get_main_queue(), ^{
    ywp_patch_init();
    [YwpModMenu install];
  });
}
