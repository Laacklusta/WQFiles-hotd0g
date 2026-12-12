#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Enumerates paths only beneath a caller-supplied directory that WQ Files can
// already list through wq_list(). This adds no access mechanism or entitlement.
NSArray<NSString *> *_Nullable WQAuthorizedPathsInDirectory(
    NSString *directory,
    NSUInteger maximumDepth,
    NSUInteger maximumResults,
    NSString *_Nullable *_Nullable errorText);

// Returns immediate child paths only. Symlinks and non-regular special files
// are omitted; regular files and directories are included.
NSArray<NSString *> *_Nullable WQAuthorizedChildPaths(
    NSString *directory,
    NSString *_Nullable *_Nullable errorText);

NS_ASSUME_NONNULL_END
