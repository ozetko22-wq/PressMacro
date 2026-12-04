#import <Foundation/Foundation.h>
// Returns YES if the private HID calls were found and a client was created.
BOOL PMInit(void);
// u,v = normalized 0..1 in the digitizer's native (portrait) space.
void PMTouch(int finger, double x, double y, BOOL down);
