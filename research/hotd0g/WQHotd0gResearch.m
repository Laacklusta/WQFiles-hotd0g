#import "WQHotd0gResearch.h"

static const NSUInteger kWQHotd0gResearchMaximumRecords = 128;
static NSMutableArray<NSDictionary<NSString *, id> *> *WQHotd0gResearchRecords;
static NSLock *WQHotd0gResearchLock;

static void WQHotd0gResearchInitialize(void)
{
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        WQHotd0gResearchRecords = [NSMutableArray array];
        WQHotd0gResearchLock = [NSLock new];
    });
}

static NSString *WQHotd0gResearchFixtureLabel(NSString *value)
{
    if (![value isKindOfClass:NSString.class] || value.length == 0 || value.length > 64) return @"";
    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:
                               @"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_"];
    if ([value rangeOfCharacterFromSet:allowed.invertedSet].location != NSNotFound) return @"";
    return value;
}

void WQHotd0gResearchRecord(WQHotd0gResearchStage stage,
                            WQHotd0gResearchOutcome outcome,
                            NSInteger statusCode,
                            NSString * _Nullable fixtureIdentifier)
{
    if (stage < WQHotd0gResearchStageServiceDiscovery || stage > WQHotd0gResearchStageFixtureWrite ||
        outcome < WQHotd0gResearchOutcomeNotRun || outcome > WQHotd0gResearchOutcomeFailed) return;

    WQHotd0gResearchInitialize();
    NSDictionary *entry = @{
        @"stage": @(stage),
        @"outcome": @(outcome),
        @"statusCode": @(statusCode),
        @"fixture": WQHotd0gResearchFixtureLabel(fixtureIdentifier ?: @""),
        @"timestamp": @([NSDate date].timeIntervalSince1970),
    };

    [WQHotd0gResearchLock lock];
    [WQHotd0gResearchRecords addObject:entry];
    if (WQHotd0gResearchRecords.count > kWQHotd0gResearchMaximumRecords) {
        [WQHotd0gResearchRecords removeObjectsInRange:
         NSMakeRange(0, WQHotd0gResearchRecords.count - kWQHotd0gResearchMaximumRecords)];
    }
    [WQHotd0gResearchLock unlock];
}

NSArray<NSDictionary<NSString *, id> *> *WQHotd0gResearchSnapshot(void)
{
    WQHotd0gResearchInitialize();
    [WQHotd0gResearchLock lock];
    NSArray *snapshot = [WQHotd0gResearchRecords copy];
    [WQHotd0gResearchLock unlock];
    return snapshot;
}

void WQHotd0gResearchReset(void)
{
    WQHotd0gResearchInitialize();
    [WQHotd0gResearchLock lock];
    [WQHotd0gResearchRecords removeAllObjects];
    [WQHotd0gResearchLock unlock];
}
