#import "WQAuthorizedPaths.h"
#import "../../WQAccess.h"
#import <sys/stat.h>

static BOOL WQValidAbsoluteDirectoryPath(NSString *path)
{
    if (![path isKindOfClass:NSString.class] || !path.isAbsolutePath || path.length == 0) return NO;
    for (NSString *component in path.pathComponents) {
        if ([component isEqualToString:@"."] || [component isEqualToString:@".."]) return NO;
    }
    return YES;
}

static BOOL WQIsDirectChildName(NSString *name)
{
    if (![name isKindOfClass:NSString.class] || name.length == 0 ||
        [name isEqualToString:@"."] || [name isEqualToString:@".."] ||
        [name containsString:@"/"] || [name containsString:@"\\"]) return NO;
    return YES;
}

NSArray<NSString *> *WQAuthorizedChildPaths(NSString *directory, NSString **errorText)
{
    if (errorText) *errorText = nil;
    if (!WQValidAbsoluteDirectoryPath(directory)) {
        if (errorText) *errorText = @"Expected a normalized absolute directory path";
        return nil;
    }

    NSString *listError = nil;
    NSArray<NSString *> *names = wq_list(directory, &listError);
    if (!names) {
        if (errorText) *errorText = listError ?: @"Directory listing was denied or failed";
        return nil;
    }

    NSMutableArray<NSString *> *paths = [NSMutableArray arrayWithCapacity:names.count];
    for (id value in names) {
        if (![value isKindOfClass:NSString.class]) continue;
        NSString *name = value;
        if (!WQIsDirectChildName(name)) continue;

        NSString *child = [directory stringByAppendingPathComponent:name];
        struct stat st;
        if (lstat(child.fileSystemRepresentation, &st) != 0) continue;
        // Do not follow links, sockets, devices, or FIFOs during discovery.
        if (!S_ISREG(st.st_mode) && !S_ISDIR(st.st_mode)) continue;
        [paths addObject:child];
    }
    [paths sortUsingSelector:@selector(localizedStandardCompare:)];
    return [paths copy];
}

NSArray<NSString *> *WQAuthorizedPathsInDirectory(NSString *directory,
                                                   NSUInteger maximumDepth,
                                                   NSUInteger maximumResults,
                                                   NSString **errorText)
{
    if (errorText) *errorText = nil;
    if (maximumResults == 0) {
        if (errorText) *errorText = @"maximumResults must be greater than zero";
        return nil;
    }
    if (!WQValidAbsoluteDirectoryPath(directory)) {
        if (errorText) *errorText = @"Expected a normalized absolute directory path";
        return nil;
    }

    NSMutableArray<NSString *> *results = [NSMutableArray new];
    NSMutableArray<NSDictionary<NSString *, id> *> *stack = [NSMutableArray new];
    [stack addObject:@{ @"path": directory, @"depth": @0 }];

    while (stack.count && results.count < maximumResults) {
        NSDictionary *entry = stack.lastObject;
        [stack removeLastObject];
        NSString *current = entry[@"path"];
        NSUInteger depth = [entry[@"depth"] unsignedIntegerValue];

        NSString *listError = nil;
        NSArray<NSString *> *children = WQAuthorizedChildPaths(current, &listError);
        if (!children) {
            if (errorText) *errorText = [NSString stringWithFormat:@"%@: %@",
                                         current.lastPathComponent ?: current,
                                         listError ?: @"listing failed"];
            return nil;
        }

        for (NSString *child in children) {
            if (results.count >= maximumResults) break;
            [results addObject:child];

            if (depth < maximumDepth) {
                struct stat st;
                if (lstat(child.fileSystemRepresentation, &st) == 0 && S_ISDIR(st.st_mode)) {
                    [stack addObject:@{ @"path": child, @"depth": @(depth + 1) }];
                }
            }
        }
    }
    return [results copy];
}
