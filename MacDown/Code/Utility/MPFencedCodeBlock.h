//
//  MPFencedCodeBlock.h
//  MacDown
//
//  Created for the terminal-pane feature on 2026-07-05.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** A fenced code block (``` or ~~~) located around a cursor position.
 *
 * Parsing follows CommonMark fence rules closely enough for editor use:
 * fences open with 3+ backticks or tildes indented at most 3 spaces, close
 * with at least as many of the same character and nothing but whitespace
 * after, and a backtick fence's info string may not contain a backtick.
 * An unclosed fence runs to the end of the string.
 */
@interface MPFencedCodeBlock : NSObject

/** Lowercased first word of the info string, cut at "{". Empty if none. */
@property (nonatomic, readonly, copy) NSString *language;

/** Content between the fence lines, newlines preserved. */
@property (nonatomic, readonly, copy) NSString *body;

/** Full range of the block in the source text, fence lines included. */
@property (nonatomic, readonly) NSRange range;

/** Returns the block containing location, or nil if location is not inside
 * one. A location on either fence line counts as inside. */
+ (nullable instancetype)blockInString:(NSString *)text
                            atLocation:(NSUInteger)location;

@end

NS_ASSUME_NONNULL_END
