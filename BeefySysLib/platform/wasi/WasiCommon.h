#pragma once

// The wasm32 types and helpers are the same as the Emscripten build's
#include "../wasm/WasmCommon.h"

// The runtime is built without exceptions, so the 'throw' in WasmCommon.h's NOT_IMPL can't be used
#undef NOT_IMPL
#define NOT_IMPL BF_FATAL("Unimplemented");
