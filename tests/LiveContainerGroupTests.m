#import <Foundation/Foundation.h>
#import "../RegionCode/GXEntitlementsReader.h"

static id hostGroup;
@interface LCSharedUtils : NSObject
+ (NSString *)appGroupID;
@end
@implementation LCSharedUtils
+ (NSString *)appGroupID { return hostGroup; }
@end

int main(void) {
    @autoreleasepool {
        unsetenv("LC_HOME_PATH"); unsetenv("LP_HOME_PATH");
        hostGroup = @"group.com.SideStore.SideStore.TESTTEAM";
        NSCAssert([GXEntitlementsReader liveContainerAppGroup] == nil, @"Standalone must not select a host group");
        setenv("LC_HOME_PATH", "/fixture/host", 1);
        NSCAssert([[GXEntitlementsReader liveContainerAppGroup] isEqual:hostGroup], @"Use actual host group in classic mode");
        unsetenv("LC_HOME_PATH"); setenv("LP_HOME_PATH", "/fixture/process", 1);
        NSCAssert([[GXEntitlementsReader liveContainerAppGroup] isEqual:hostGroup], @"Use actual host group in multitasking mode");
        for (id invalid in @[@"Unknown", @42, NSNull.null]) {
            hostGroup = invalid;
            NSCAssert([GXEntitlementsReader liveContainerAppGroup] == nil, @"Reject invalid host group values");
        }
        puts("PASS: LiveContainer host-group discovery, classic/multitasking modes and invalid host values");
    }
    return 0;
}
