//
//  MPFencedCodeBlock.m
//  MacDown
//
//  Created for the terminal-pane feature on 2026-07-05.
//

#import "MPFencedCodeBlock.h"


/** Parses one line (without its trailing newline) as a fence line.
 * Returns YES and fills the out-parameters if the line opens or closes a
 * fence: at most 3 leading spaces, then 3+ of the same ` or ~ character.
 * For backtick fences an info string containing a backtick disqualifies
 * the line (CommonMark), so ``` inside inline-code-heavy prose stays text.
 */
static BOOL MPParseFenceLine(NSString *line, unichar *outChar,
                             NSUInteger *outLength, NSString **outInfo)
{
    NSUInteger length = line.length;
    NSUInteger i = 0;
    while (i < length && i < 4 && [line characterAtIndex:i] == ' ')
        i++;
    if (i >= 4 || i >= length)
        return NO;
    unichar c = [line characterAtIndex:i];
    if (c != '`' && c != '~')
        return NO;
    NSUInteger runStart = i;
    while (i < length && [line characterAtIndex:i] == c)
        i++;
    NSUInteger runLength = i - runStart;
    if (runLength < 3)
        return NO;
    NSString *info = [[line substringFromIndex:i] stringByTrimmingCharactersInSet:
                      [NSCharacterSet whitespaceCharacterSet]];
    if (c == '`' && [info rangeOfString:@"`"].location != NSNotFound)
        return NO;
    *outChar = c;
    *outLength = runLength;
    *outInfo = info;
    return YES;
}

/** First word of the info string, cut at "{", lowercased. */
static NSString *MPLanguageFromInfoString(NSString *info)
{
    NSCharacterSet *stops = [NSCharacterSet whitespaceCharacterSet];
    NSUInteger end = info.length;
    for (NSUInteger i = 0; i < info.length; i++)
    {
        unichar c = [info characterAtIndex:i];
        if (c == '{' || [stops characterIsMember:c])
        {
            end = i;
            break;
        }
    }
    return [[info substringToIndex:end] lowercaseString];
}


@interface MPFencedCodeBlock ()
@property (nonatomic, copy) NSString *language;
@property (nonatomic, copy) NSString *body;
@property (nonatomic) NSRange range;
@end


@implementation MPFencedCodeBlock

+ (instancetype)blockInString:(NSString *)text atLocation:(NSUInteger)location
{
    NSUInteger textLength = text.length;
    if (location > textLength)
        return nil;

    BOOL inBlock = NO;
    unichar openChar = 0;
    NSUInteger openLength = 0;
    NSUInteger blockStart = 0;
    NSUInteger bodyStart = 0;
    NSString *language = @"";

    NSUInteger pos = 0;
    while (pos < textLength)
    {
        NSRange lineRange = [text lineRangeForRange:NSMakeRange(pos, 0)];
        NSRange contentRange = lineRange;
        while (contentRange.length > 0)
        {
            unichar last = [text characterAtIndex:NSMaxRange(contentRange) - 1];
            if (last != '\n' && last != '\r')
                break;
            contentRange.length--;
        }
        NSString *line = [text substringWithRange:contentRange];

        unichar fenceChar = 0;
        NSUInteger fenceLength = 0;
        NSString *info = nil;
        BOOL isFence = MPParseFenceLine(line, &fenceChar, &fenceLength, &info);

        if (!inBlock)
        {
            if (isFence)
            {
                inBlock = YES;
                openChar = fenceChar;
                openLength = fenceLength;
                blockStart = lineRange.location;
                bodyStart = NSMaxRange(lineRange);
                language = MPLanguageFromInfoString(info);
            }
            else if (NSMaxRange(lineRange) > location)
            {
                return nil;    // Cursor sits in plain text before any fence.
            }
        }
        else if (isFence && fenceChar == openChar && fenceLength >= openLength
                 && info.length == 0)
        {
            NSUInteger blockEnd = NSMaxRange(lineRange);
            if (location >= blockStart
                && (location < blockEnd
                    || (location == textLength && blockEnd == textLength)))
            {
                NSString *body =
                    [text substringWithRange:
                     NSMakeRange(bodyStart, lineRange.location - bodyStart)];
                return [self blockWithLanguage:language body:body
                                         range:NSMakeRange(blockStart,
                                                           blockEnd - blockStart)];
            }
            inBlock = NO;
        }
        pos = NSMaxRange(lineRange);
    }

    if (inBlock && location >= blockStart)
    {
        NSUInteger safeBodyStart = MIN(bodyStart, textLength);
        NSString *body =
            [text substringWithRange:
             NSMakeRange(safeBodyStart, textLength - safeBodyStart)];
        return [self blockWithLanguage:language body:body
                                 range:NSMakeRange(blockStart,
                                                   textLength - blockStart)];
    }
    return nil;
}

+ (instancetype)blockWithLanguage:(NSString *)language body:(NSString *)body
                            range:(NSRange)range
{
    MPFencedCodeBlock *block = [[self alloc] init];
    block.language = language;
    block.body = body;
    block.range = range;
    return block;
}

@end
