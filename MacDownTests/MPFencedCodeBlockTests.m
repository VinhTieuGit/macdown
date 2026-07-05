//
//  MPFencedCodeBlockTests.m
//  MacDownTests
//
//  Created for the terminal-pane feature on 2026-07-05.
//

#import <XCTest/XCTest.h>
#import "MPFencedCodeBlock.h"


@interface MPFencedCodeBlockTests : XCTestCase
@end


@implementation MPFencedCodeBlockTests

- (void)testCursorInsideBody
{
    NSString *text = @"# Title\n\n```python\nprint(1+1)\n```\n\ntail\n";
    NSUInteger loc = [text rangeOfString:@"1+1"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"python");
    XCTAssertEqualObjects(block.body, @"print(1+1)\n");
}

- (void)testCursorOnOpeningFenceLineCounts
{
    NSString *text = @"```python\nx = 1\n```\n";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:2];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"python");
}

- (void)testCursorOnClosingFenceLineCounts
{
    NSString *text = @"```python\nx = 1\n```\n";
    NSUInteger loc = [text rangeOfString:@"```" options:NSBackwardsSearch].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
}

- (void)testCursorOutsideBlockReturnsNil
{
    NSString *text = @"before\n\n```python\nx = 1\n```\n\nafter\n";
    NSUInteger before = [text rangeOfString:@"before"].location;
    NSUInteger after = [text rangeOfString:@"after"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:before]);
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:after]);
}

- (void)testUnclosedFenceRunsToEndOfString
{
    NSString *text = @"intro\n```sh\necho hi\necho bye";
    NSUInteger loc = [text rangeOfString:@"bye"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"sh");
    XCTAssertEqualObjects(block.body, @"echo hi\necho bye");
}

- (void)testCursorAtEndOfStringInsideUnclosedFence
{
    NSString *text = @"```python\nprint(1)";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:text.length];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.body, @"print(1)");
}

- (void)testInlineBackticksDoNotOpenBlock
{
    NSString *text = @"Use `code` and ``more`` here\nplain\n";
    NSUInteger loc = [text rangeOfString:@"plain"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:loc]);
}

- (void)testTildeFence
{
    NSString *text = @"~~~ruby\nputs 1\n~~~\n";
    NSUInteger loc = [text rangeOfString:@"puts"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"ruby");
    XCTAssertEqualObjects(block.body, @"puts 1\n");
}

- (void)testTildeFenceNotClosedByBackticks
{
    NSString *text = @"~~~sh\necho hi\n```\nstill body\n~~~\n";
    NSUInteger loc = [text rangeOfString:@"still"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.body, @"echo hi\n```\nstill body\n");
}

- (void)testInfoStringAttributesStripped
{
    NSString *text = @"```python {.numberLines startFrom=1}\nx\n```\n";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:[text rangeOfString:@"x\n"].location];
    XCTAssertEqualObjects(block.language, @"python");
}

- (void)testInfoStringCutAtBraceWithoutSpace
{
    NSString *text = @"```python{.x}\ny\n```\n";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:[text rangeOfString:@"y"].location];
    XCTAssertEqualObjects(block.language, @"python");
}

- (void)testLanguageIsLowercased
{
    NSString *text = @"```Python\nz\n```\n";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:[text rangeOfString:@"z"].location];
    XCTAssertEqualObjects(block.language, @"python");
}

- (void)testEmptyLanguage
{
    NSString *text = @"```\nplain code\n```\n";
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:[text rangeOfString:@"plain"].location];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"");
}

- (void)testLongerFenceContainsShorterFenceLiterally
{
    NSString *text = @"````md\nexample:\n```python\nx\n```\n````\ntail\n";
    NSUInteger loc = [text rangeOfString:@"example"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"md");
    XCTAssertEqualObjects(block.body, @"example:\n```python\nx\n```\n");
}

- (void)testBacktickFenceInfoWithBacktickIsNotAFence
{
    NSString *text = @"``` a`b\ntext here\n";
    NSUInteger loc = [text rangeOfString:@"text"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:loc]);
}

- (void)testSecondBlockIsFound
{
    NSString *text = @"```sh\nfirst\n```\nmiddle\n```js\nsecond\n```\n";
    NSUInteger loc = [text rangeOfString:@"second"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"js");
    XCTAssertEqualObjects(block.body, @"second\n");
    NSUInteger middle = [text rangeOfString:@"middle"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:middle]);
}

- (void)testIndentedFenceUpToThreeSpaces
{
    NSString *text = @"   ```sh\n   echo hi\n   ```\n";
    NSUInteger loc = [text rangeOfString:@"echo"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"sh");
}

- (void)testFourSpaceIndentIsNotAFence
{
    NSString *text = @"    ```sh\n    echo hi\n";
    NSUInteger loc = [text rangeOfString:@"echo"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:loc]);
}

- (void)testTwoBackticksIsNotAFence
{
    NSString *text = @"``sh\necho hi\n``\n";
    NSUInteger loc = [text rangeOfString:@"echo"].location;
    XCTAssertNil([MPFencedCodeBlock blockInString:text atLocation:loc]);
}

- (void)testRangeCoversFences
{
    NSString *text = @"pre\n```sh\nx\n```\npost\n";
    NSUInteger loc = [text rangeOfString:@"x\n"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    NSString *covered = [text substringWithRange:block.range];
    XCTAssertEqualObjects(covered, @"```sh\nx\n```\n");
}

- (void)testLocationBeyondTextReturnsNil
{
    XCTAssertNil([MPFencedCodeBlock blockInString:@"abc" atLocation:99]);
}

- (void)testEmptyString
{
    XCTAssertNil([MPFencedCodeBlock blockInString:@"" atLocation:0]);
}

- (void)testCRLFLineEndings
{
    NSString *text = @"```python\r\nprint(1)\r\n```\r\n";
    NSUInteger loc = [text rangeOfString:@"print"].location;
    MPFencedCodeBlock *block = [MPFencedCodeBlock blockInString:text
                                                     atLocation:loc];
    XCTAssertNotNil(block);
    XCTAssertEqualObjects(block.language, @"python");
    XCTAssertEqualObjects(block.body, @"print(1)\r\n");
}

@end
