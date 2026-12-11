// Лабораторна робота №3 (Лекція №5) — Завдання №3 (Optional)
// Робота з MRR (Manual Retain-Release), Objective-C, macOS Command Line Tool
//
// Як вимкнути ARC для файлу:
//   Target → Build Phases → Compile Sources → цей файл → Compiler Flags: -fno-objc-arc
//   (або для всього проєкту: Build Settings → Objective-C Automatic Reference Counting = No)
// Збірка з терміналу:  clang -fno-objc-arc -framework Foundation Task3_MRR_ObjC.m -o mrr

#import <Foundation/Foundation.h>

#if __has_feature(objc_arc)
#error "Цей файл потрібно компілювати з прапорцем -fno-objc-arc"
#endif

// ───────────── MyNumber ─────────────

@interface MyNumber : NSObject
@property (nonatomic, assign) NSInteger value;     // примітив — assign
@property (nonatomic, retain) NSString *title;     // об'єкт — retain (MRR)

- (instancetype)initWithValue:(NSInteger)value;
+ (instancetype)numberWithValue:(NSInteger)value;  // повертає autoreleased-об'єкт
@end

@implementation MyNumber

- (instancetype)initWithValue:(NSInteger)value {
    self = [super init];
    if (self) {
        _value = value;
        _title = [@"MyNumber" copy];               // власний об'єкт, retainCount = 1
        NSLog(@"init MyNumber(%ld)", (long)value);
    }
    return self;
}

- (instancetype)init {
    return [self initWithValue:0];
}

+ (instancetype)numberWithValue:(NSInteger)value {
    // Об'єкт створено через alloc (ми ним володіємо), але метод не "alloc/new/copy",
    // тому за конвенцією повертаємо його autorelease.
    return [[[self alloc] initWithValue:value] autorelease];
}

// Ручна реалізація retain-сеттера (так виглядає синтезований код при MRR)
- (void)setTitle:(NSString *)title {
    if (_title != title) {
        [title retain];
        [_title release];
        _title = title;
    }
}

- (void)dealloc {
    NSLog(@"dealloc MyNumber(%ld)", (long)_value);
    [_title release];
    [super dealloc];                               // обов'язково при MRR
}

- (NSString *)description {
    return [NSString stringWithFormat:@"%@ = %ld", _title, (long)_value];
}

@end

// ───────────── main ─────────────

int main(int argc, const char * argv[]) {

    // п.4–7: звичайне керування пам'яттю через retain / release
    NSLog(@"--- MRR: retain / release ---");
    MyNumber *first = [[MyNumber alloc] init];          // retainCount = 1
    MyNumber *second = [[MyNumber alloc] initWithValue:20];

    first.value = 10;                                    // п.5
    first.title = @"First";
    second.title = @"Second";

    NSLog(@"%@", first);                                 // п.6
    NSLog(@"%@", second);
    NSLog(@"retainCount(first) = %lu", (unsigned long)[first retainCount]);

    [first retain];                                      // retainCount = 2
    NSLog(@"після retain: %lu", (unsigned long)[first retainCount]);
    [first release];                                     // retainCount = 1
    NSLog(@"після release: %lu", (unsigned long)[first retainCount]);

    [first release];                                     // п.7: 0 → dealloc
    [second release];
    first = nil;                                         // уникаємо dangling pointer (zombie)
    second = nil;

    // п.8: альтернатива — autorelease + autorelease pool
    NSLog(@"--- NSAutoreleasePool ---");
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    MyNumber *third = [MyNumber numberWithValue:30];     // autoreleased
    MyNumber *fourth = [[[MyNumber alloc] initWithValue:40] autorelease];
    NSLog(@"%@, %@", third, fourth);
    NSLog(@"перед drain");
    [pool drain];                                        // тут викликається dealloc для 30 і 40
    NSLog(@"після drain");

    NSLog(@"--- @autoreleasepool ---");
    @autoreleasepool {
        MyNumber *fifth = [MyNumber numberWithValue:50];
        fifth.title = @"Fifth";
        NSLog(@"%@", fifth);
    }                                                    // dealloc MyNumber(50)

    return 0;
}
