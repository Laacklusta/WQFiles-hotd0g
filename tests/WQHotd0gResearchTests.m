#import <Foundation/Foundation.h>
#import "../research/hotd0g/WQHotd0gResearch.h"

static int failures;
#define Check(condition) do { if (!(condition)) { \
    fprintf(stderr, "FAIL %s:%d: %s\\n", __func__, __LINE__, #condition); failures++; \
} } while (0)

int main(void)
{
    @autoreleasepool {
        WQHotd0gResearchReset();
        Check(WQHotd0gResearchSnapshot().count == 0);

        WQHotd0gResearchRecord(WQHotd0gResearchStageServiceDiscovery,
                               WQHotd0gResearchOutcomeSucceeded, 0, @"own-fixture-01");
        NSArray *records = WQHotd0gResearchSnapshot();
        Check(records.count == 1);
        Check([records[0][@"stage"] integerValue] == WQHotd0gResearchStageServiceDiscovery);
        Check([records[0][@"outcome"] integerValue] == WQHotd0gResearchOutcomeSucceeded);
        Check([records[0][@"fixture"] isEqualToString:@"own-fixture-01"]);
        Check(records[0][@"timestamp"] != nil);

        // Values resembling paths or bookmark payloads are discarded.
        WQHotd0gResearchRecord(WQHotd0gResearchStageFixtureRead,
                               WQHotd0gResearchOutcomeDenied, 13, @"/private/var/mobile/Library");
        records = WQHotd0gResearchSnapshot();
        Check([records.lastObject[@"fixture"] isEqualToString:@""]);

        // Invalid enum values are ignored.
        WQHotd0gResearchRecord((WQHotd0gResearchStage)99,
                               WQHotd0gResearchOutcomeSucceeded, 0, @"bad");
        Check(WQHotd0gResearchSnapshot().count == 2);

        for (NSUInteger i = 0; i < 140; i++) {
            WQHotd0gResearchRecord(WQHotd0gResearchStageFixtureRead,
                                   WQHotd0gResearchOutcomeSucceeded, 0, @"fixture");
        }
        Check(WQHotd0gResearchSnapshot().count == 128);
        WQHotd0gResearchReset();
        Check(WQHotd0gResearchSnapshot().count == 0);
    }
    if (failures) return 1;
    puts("WQHotd0gResearchTests: PASS");
    return 0;
}
