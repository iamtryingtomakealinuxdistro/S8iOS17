#!/bin/bash
set -euo pipefail

# 1. Provide CodeSignature/Entitlements.h wrapper + web browser entitlement macros
mkdir -p EXTERNAL_HEADERS/CodeSignature
cat << 'HEADER' > EXTERNAL_HEADERS/CodeSignature/Entitlements.h
#ifndef _CODESIGNATURE_ENTITLEMENTS_H_
#define _CODESIGNATURE_ENTITLEMENTS_H_

#include <CoreEntitlements/CoreEntitlements.h>

#ifndef kCSWebBrowserNetworkEntitlement
#define kCSWebBrowserNetworkEntitlement (("com.apple.developer.web-browser-engine.networking"))
#endif
#ifndef kCSWebBrowserWebContentEntitlement
#define kCSWebBrowserWebContentEntitlement (("com.apple.developer.web-browser-engine.webcontent"))
#endif
#ifndef kCSWebBrowserGPUEntitlement
#define kCSWebBrowserGPUEntitlement (("com.apple.developer.web-browser-engine.rendering"))
#endif
#ifndef kCSWebBrowserHostEntitlement
#define kCSWebBrowserHostEntitlement (("com.apple.developer.web-browser-engine.host"))
#endif

#endif /* _CODESIGNATURE_ENTITLEMENTS_H_ */
HEADER

# 2. Stub removed xnu-10063 nspace hooks for staged hfs-627.100.6
if [ -f bsd/sweet_hfs/core/hfs.h ]; then
    cat << 'HFSSTUB' >> bsd/sweet_hfs/core/hfs.h

#ifndef nspace_snapshot_event
#define nspace_snapshot_event(...) do { } while (0)
#endif
#ifndef resolve_nspace_item
#define resolve_nspace_item(...) (0)
#endif
HFSSTUB
fi
echo "Staged xnu-10063 CodeSignature and HFS nspace compatibility shims"
