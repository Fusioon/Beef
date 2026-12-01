#pragma once

// WASI preview1 (wasm32-wasip1), built with wasi-sdk. A single-threaded POSIX-like platform
//  without processes, signals, dynamic libraries or virtual memory - see WasiCommon.cpp.

#define BFSTDCALL

#include "WasiCommon.h"

#define BF_PLATFORM_WASI
#define BF_PLATFORM_POSIX
#define BF_PLATFORM_NAME "BF_PLATFORM_WASI"

#define BF_IMPORT extern "C"

#define BF_EXPORT extern "C"
#define BF_CALLTYPE
#define BF_RESOURCES_REL_DIR "../Resources"

#define BF_DEBUG_BREAK()

#include "../PlatformInterface.h"
#define lseek64 lseek
#define ftruncate64 ftruncate
