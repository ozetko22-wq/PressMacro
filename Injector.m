// Touch injection through private IOHIDEvent APIs (needs TrollStore/jailbreak entitlements).
// UNTESTED: symbol signatures follow the pattern used by KIF/XCTest-style injectors.
#import "Injector.h"
#import <dlfcn.h>
#import <mach/mach_time.h>

typedef void *(*FClient)(CFAllocatorRef);
typedef void *(*FDigi)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t,
                       double, double, double, double, double, Boolean, Boolean, uint32_t);
typedef void *(*FFinger)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t,
                         double, double, double, double, double, Boolean, Boolean, uint32_t);
typedef void (*FAppend)(void *, void *, uint32_t);
typedef void (*FSetInt)(void *, uint32_t, int64_t);
typedef void (*FSender)(void *, uint64_t);
typedef void (*FDispatch)(void *, void *);

static void *client;
static FDigi pDigi; static FFinger pFinger; static FAppend pAppend;
static FSetInt pSetInt; static FSender pSender; static FDispatch pDispatch;

BOOL PMInit(void) {
    if (client) return YES;
    void *h = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW);
    if (!h) return NO;
    FClient create = (FClient)dlsym(h, "IOHIDEventSystemClientCreate");
    pDigi     = (FDigi)dlsym(h, "IOHIDEventCreateDigitizerEvent");
    pFinger   = (FFinger)dlsym(h, "IOHIDEventCreateDigitizerFingerEvent");
    pAppend   = (FAppend)dlsym(h, "IOHIDEventAppendEvent");
    pSetInt   = (FSetInt)dlsym(h, "IOHIDEventSetIntegerValue");
    pSender   = (FSender)dlsym(h, "IOHIDEventSetSenderID");
    pDispatch = (FDispatch)dlsym(h, "IOHIDEventSystemClientDispatchEvent");
    if (!create || !pDigi || !pFinger || !pAppend || !pSetInt || !pSender || !pDispatch) return NO;
    client = create(kCFAllocatorDefault);
    return client != NULL;
}

void PMTouch(int finger, double x, double y, BOOL down) {
    if (!PMInit()) return;
    uint64_t ts = mach_absolute_time();
    uint32_t mask = 0x3; // range | touch
    void *hand = pDigi(kCFAllocatorDefault, ts, 3 /*hand*/, 0, 0, mask, 0, 0, 0, 0, 0, 0, down, down, 0);
    pSetInt(hand, 0xB0019 /*IsDisplayIntegrated*/, 1);
    void *f = pFinger(kCFAllocatorDefault, ts, finger + 1, finger + 2, mask, x, y, 0, down ? 0.5 : 0, 0, down, down, 0);
    pAppend(hand, f, 0);
    pSender(hand, 0xDEFACEDBEEFFECE5ULL);
    pDispatch(client, hand);
    CFRelease(f); CFRelease(hand);
}
