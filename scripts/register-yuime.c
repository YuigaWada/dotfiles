#include <Carbon/Carbon.h>
#include <stdio.h>
#include <string.h>

#define YUIME "dev.yuiga.inputmethod.YuiMac"

static TISInputSourceRef lookup(CFStringRef id, Boolean includeDisabled) {
    const void *key = kTISPropertyInputSourceID;
    const void *value = id;
    CFDictionaryRef filter = CFDictionaryCreate(NULL, &key, &value, 1,
        &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFArrayRef list = TISCreateInputSourceList(filter, includeDisabled);
    CFRelease(filter);
    if (!list) return NULL;
    TISInputSourceRef source = CFArrayGetCount(list)
        ? (TISInputSourceRef)CFRetain(CFArrayGetValueAtIndex(list, 0)) : NULL;
    CFRelease(list);
    return source;
}

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL,
        (const UInt8 *)argv[1], strlen(argv[1]), true);
    if (!url || TISRegisterInputSource(url) != noErr) {
        fprintf(stderr, "Cannot register %s\n", argv[1]);
        return 1;
    }
    CFRelease(url);
    // Enable the parent first. Leave the current keyboard alone on later logins.
    CFStringRef ids[] = { CFSTR(YUIME), CFSTR(YUIME ".Japanese") };
    Boolean newlyEnabled = false;
    for (int i = 0; i < 2; i++) {
        TISInputSourceRef source = lookup(ids[i], true);
        if (!source) {
            fprintf(stderr, "YuIME source unavailable. Log out and back in.\n");
            return 1;
        }
        if (TISGetInputSourceProperty(source, kTISPropertyInputSourceIsEnabled) != kCFBooleanTrue) {
            OSStatus status = TISEnableInputSource(source);
            if (status != noErr) {
                fprintf(stderr, "Cannot enable YuIME (%d)\n", (int)status);
                return 1;
            }
            newlyEnabled = true;
        }
        CFRelease(source);
    }
    TISInputSourceRef mode = lookup(ids[1], false);
    if (!mode) return 1;
    OSStatus status = newlyEnabled ? TISSelectInputSource(mode) : noErr;
    CFRelease(mode);
    return status == noErr ? 0 : 1;
}
