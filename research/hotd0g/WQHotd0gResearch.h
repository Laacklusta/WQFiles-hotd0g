#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Sanitized observation categories for controlled iOS security research.
// This module does not resolve bookmarks, request sandbox extensions, or access
// filesystem paths. Callers submit only outcomes they independently observed.
typedef NS_ENUM(NSInteger, WQHotd0gResearchStage) {
    WQHotd0gResearchStageServiceDiscovery = 0,
    WQHotd0gResearchStageBookmarkResolution,
    WQHotd0gResearchStageAuthorization,
    WQHotd0gResearchStageResourceMetadata,
    WQHotd0gResearchStageDirectoryListing,
    WQHotd0gResearchStageFixtureRead,
    WQHotd0gResearchStageFixtureWrite,
};

typedef NS_ENUM(NSInteger, WQHotd0gResearchOutcome) {
    WQHotd0gResearchOutcomeNotRun = 0,
    WQHotd0gResearchOutcomeSucceeded,
    WQHotd0gResearchOutcomeDenied,
    WQHotd0gResearchOutcomeUnavailable,
    WQHotd0gResearchOutcomeFailed,
};

/// Adds a sanitized observation to the bounded in-memory research log.
/// fixtureIdentifier must be a researcher-created opaque label, not a path,
/// bundle identifier, bookmark, filename, or file content.
FOUNDATION_EXPORT void WQHotd0gResearchRecord(WQHotd0gResearchStage stage,
                                               WQHotd0gResearchOutcome outcome,
                                               NSInteger statusCode,
                                               NSString * _Nullable fixtureIdentifier);

/// Returns an immutable snapshot of sanitized observations.
FOUNDATION_EXPORT NSArray<NSDictionary<NSString *, id> *> *WQHotd0gResearchSnapshot(void);

/// Clears the in-memory observations.
FOUNDATION_EXPORT void WQHotd0gResearchReset(void);

NS_ASSUME_NONNULL_END
