#define UNICODE
#define _UNICODE
#include <windows.h>
#include <shobjidl.h>
#include <shlobj.h>
#include <cwchar>
#include <iostream>

static const CLSID CLSID_Converter = {0xd3c0a2b1,0x7c71,0x4b44,{0x97,0xa1,0x3d,0x2f,0xce,0x41,0x00,0x01}};

static bool expectTitle(IExplorerCommand *command, const wchar_t *expected) {
    PWSTR title = nullptr;
    HRESULT hr = command->GetTitle(nullptr, &title);
    bool matches = SUCCEEDED(hr) && title && wcscmp(title, expected) == 0;
    CoTaskMemFree(title);
    if (!matches) std::wcerr << L"Unexpected command title; expected " << expected << L"\n";
    return matches;
}

static bool expectState(IExplorerCommand *command, IShellItemArray *items, EXPCMDSTATE expected) {
    EXPCMDSTATE actual = ECS_ENABLED;
    HRESULT hr = command->GetState(items, FALSE, &actual);
    if (FAILED(hr) || actual != expected) {
        std::wcerr << L"GetState returned HRESULT 0x" << std::hex << hr
                   << L" and state " << actual << L"\n";
        return false;
    }
    return true;
}

int wmain(int argc, wchar_t **argv) {
    if (argc != 2) {
        std::wcerr << L"Usage: ExplorerCommandSmokeTest.exe <existing-file>\n";
        return 2;
    }
    HRESULT hr = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    if (FAILED(hr)) return 3;

    int result = 1;
    IExplorerCommand *root = nullptr;
    IEnumExplorerCommand *enumerator = nullptr;
    IExplorerCommand *child = nullptr;
    IShellItem *selectionItem = nullptr;
    IShellItemArray *oneItem = nullptr;
    IShellItemArray *twoItems = nullptr;
    PIDLIST_ABSOLUTE pidls[2] = {};

    hr = CoCreateInstance(CLSID_Converter, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&root));
    if (FAILED(hr)) { std::wcerr << L"Root activation failed: 0x" << std::hex << hr << L"\n"; goto cleanup; }
    if (!expectTitle(root, L"3DConverter")) goto cleanup;
    hr = root->EnumSubCommands(&enumerator);
    if (FAILED(hr)) { std::wcerr << L"Subcommand enumeration failed: 0x" << std::hex << hr << L"\n"; goto cleanup; }
    {
        ULONG fetched = 0;
        hr = enumerator->Next(1, &child, &fetched);
        if (hr != S_OK || fetched != 1 || !child || !expectTitle(child, L"Convert to STL")) goto cleanup;
        IExplorerCommand *extra = nullptr;
        fetched = 0;
        hr = enumerator->Next(1, &extra, &fetched);
        if (hr != S_FALSE || fetched != 0) { if (extra) extra->Release(); std::wcerr << L"Expected exactly one child command\n"; goto cleanup; }
    }

    hr = SHCreateItemFromParsingName(argv[1], nullptr, IID_PPV_ARGS(&selectionItem));
    if (FAILED(hr)) { std::wcerr << L"Could not create selection item: 0x" << std::hex << hr << L"\n"; goto cleanup; }
    hr = SHGetIDListFromObject(selectionItem, &pidls[0]);
    if (FAILED(hr)) { std::wcerr << L"Could not obtain selection PIDL: 0x" << std::hex << hr << L"\n"; goto cleanup; }
    pidls[1] = ILCloneFull(pidls[0]);
    if (!pidls[1]) { std::wcerr << L"Could not clone selection PIDL\n"; goto cleanup; }
    hr = SHCreateShellItemArrayFromIDLists(1, const_cast<PCIDLIST_ABSOLUTE *>(pidls), &oneItem);
    if (FAILED(hr)) { std::wcerr << L"Could not create single-selection array: 0x" << std::hex << hr << L"\n"; goto cleanup; }
    hr = SHCreateShellItemArrayFromIDLists(2, const_cast<PCIDLIST_ABSOLUTE *>(pidls), &twoItems);
    if (FAILED(hr)) { std::wcerr << L"Could not create multi-selection array: 0x" << std::hex << hr << L"\n"; goto cleanup; }

    if (!expectState(root, nullptr, ECS_HIDDEN) || !expectState(child, nullptr, ECS_HIDDEN) ||
        !expectState(root, oneItem, ECS_ENABLED) || !expectState(child, oneItem, ECS_ENABLED) ||
        !expectState(root, twoItems, ECS_HIDDEN) || !expectState(child, twoItems, ECS_HIDDEN)) goto cleanup;
    result = 0;

cleanup:
    if (twoItems) twoItems->Release();
    if (oneItem) oneItem->Release();
    if (pidls[0]) CoTaskMemFree(pidls[0]);
    if (pidls[1]) CoTaskMemFree(pidls[1]);
    if (selectionItem) selectionItem->Release();
    if (child) child->Release();
    if (enumerator) enumerator->Release();
    if (root) root->Release();
    CoUninitialize();
    return result;
}
