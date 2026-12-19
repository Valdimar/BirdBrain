// BirdBrainModule.cpp - the native side of BirdBrain: nui (github.com/jintawk/nui, vendored in
// nui/) compiled into one 32-bit DLL, libs/_birdbrain.dll. Everything BirdBrain draws goes
// through the module table this returns; see nui/../docs/lua-api.md upstream.
#include <windows.h>

#include "host.hpp"

namespace {
// name: how this addon shows in nui's status() (15 characters at most); version: the DLL's own
// number, which only changes when this folder changes (not with every addon version).
nui::HostConfig const kConfig {"birdbrain", "0.1"};
}  // namespace

BOOL WINAPI DllMain(HINSTANCE, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_DETACH) nui::host_detach();
    return TRUE;
}

extern "C" __declspec(dllexport) int __cdecl luaopen__birdbrain(lua_State* L) {
    return nui::host_open(L, kConfig);
}
