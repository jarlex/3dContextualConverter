#define UNICODE
#define _UNICODE
#include <windows.h>
#include <shobjidl.h>
#include <shlwapi.h>
#include <strsafe.h>
#include <cwchar>
#include <new>

static const CLSID CLSID_Converter = {0xd3c0a2b1,0x7c71,0x4b44,{0x97,0xa1,0x3d,0x2f,0xce,0x41,0x00,0x01}};
static const CLSID CLSID_ConvertSTL = {0xd3c0a2b1,0x7c71,0x4b44,{0x97,0xa1,0x3d,0x2f,0xce,0x41,0x00,0x02}};
static long g_objects = 0;
BOOL WINAPI DllMain(HINSTANCE, DWORD, LPVOID);

class Command final : public IExplorerCommand {
    ULONG refs_ = 1;
    bool child_;
public:
    explicit Command(bool child) : child_(child) { InterlockedIncrement(&g_objects); }
    ~Command() { InterlockedDecrement(&g_objects); }
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid, void **out) override {
        if (!out) return E_POINTER;
        *out = nullptr;
        if (iid == IID_IUnknown || iid == IID_IExplorerCommand) *out = static_cast<IExplorerCommand*>(this);
        else return E_NOINTERFACE;
        AddRef(); return S_OK;
    }
    ULONG STDMETHODCALLTYPE AddRef() override { return InterlockedIncrement(reinterpret_cast<volatile LONG*>(&refs_)); }
    ULONG STDMETHODCALLTYPE Release() override { ULONG n = InterlockedDecrement(reinterpret_cast<volatile LONG*>(&refs_)); if (!n) delete this; return n; }
    HRESULT STDMETHODCALLTYPE GetTitle(IShellItemArray*, LPWSTR *title) override {
        return SHStrDupW(child_ ? L"Convert to STL" : L"3DConverter", title);
    }
    HRESULT STDMETHODCALLTYPE GetIcon(IShellItemArray*, LPWSTR *icon) override { if (icon) *icon = nullptr; return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetToolTip(IShellItemArray*, LPWSTR *tip) override { if (tip) *tip = nullptr; return E_NOTIMPL; }
    HRESULT STDMETHODCALLTYPE GetCanonicalName(GUID *name) override { if (!name) return E_POINTER; *name = child_ ? CLSID_ConvertSTL : CLSID_Converter; return S_OK; }
    HRESULT STDMETHODCALLTYPE GetState(IShellItemArray *items, BOOL, EXPCMDSTATE *state) override {
        if (!state) return E_POINTER;
        *state = ECS_HIDDEN;
        if (!items) return S_OK;
        DWORD count = 0;
        HRESULT hr = items->GetCount(&count);
        if (FAILED(hr)) return hr;
        if (count == 1) *state = ECS_ENABLED;
        return S_OK;
    }
    HRESULT STDMETHODCALLTYPE GetFlags(EXPCMDFLAGS *flags) override { if (!flags) return E_POINTER; *flags = child_ ? ECF_DEFAULT : ECF_HASSUBCOMMANDS; return S_OK; }
    HRESULT STDMETHODCALLTYPE EnumSubCommands(IEnumExplorerCommand **commands) override;
    HRESULT STDMETHODCALLTYPE Invoke(IShellItemArray *items, IBindCtx*) override {
        if (!child_) return S_OK;
        if (!items) return E_INVALIDARG;
        DWORD count = 0;
        HRESULT hr = items->GetCount(&count);
        if (FAILED(hr)) return hr;
        if (count != 1) return E_INVALIDARG;
        IShellItem *item = nullptr;
        hr = items->GetItemAt(0, &item);
        if (FAILED(hr)) return hr;
        PWSTR path = nullptr;
        hr = item->GetDisplayName(SIGDN_FILESYSPATH, &path);
        item->Release();
        if (FAILED(hr)) return hr;
        HMODULE module = nullptr;
        if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                reinterpret_cast<LPCWSTR>(&DllMain), &module)) { CoTaskMemFree(path); return HRESULT_FROM_WIN32(GetLastError()); }
        wchar_t exe[MAX_PATH];
        DWORD length = GetModuleFileNameW(module, exe, ARRAYSIZE(exe));
        if (!length || length >= ARRAYSIZE(exe)) { CoTaskMemFree(path); return HRESULT_FROM_WIN32(GetLastError()); }
        wchar_t *slash = wcsrchr(exe, L'\\');
        if (!slash) { CoTaskMemFree(path); return E_FAIL; }
        *(slash + 1) = L'\0';
        StringCchCatW(exe, ARRAYSIZE(exe), L"3DConverter.exe");
        wchar_t args[32768];
        hr = StringCchPrintfW(args, ARRAYSIZE(args), L"\"%s\" \"%s\"", exe, path);
        CoTaskMemFree(path);
        if (FAILED(hr)) return hr;
        STARTUPINFOW startup = {sizeof(startup)}; PROCESS_INFORMATION process = {};
        if (!CreateProcessW(exe, args, nullptr, nullptr, FALSE, 0, nullptr, nullptr, &startup, &process)) return HRESULT_FROM_WIN32(GetLastError());
        CloseHandle(process.hThread); CloseHandle(process.hProcess);
        return S_OK;
    }
};

class CommandEnumerator final : public IEnumExplorerCommand {
    ULONG refs_ = 1; bool emitted_ = false;
public:
    CommandEnumerator() { InterlockedIncrement(&g_objects); }
    ~CommandEnumerator() { InterlockedDecrement(&g_objects); }
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid, void **out) override { if (!out) return E_POINTER; *out=nullptr; if(iid==IID_IUnknown||iid==IID_IEnumExplorerCommand)*out=this; else return E_NOINTERFACE; AddRef(); return S_OK; }
    ULONG STDMETHODCALLTYPE AddRef() override { return InterlockedIncrement(reinterpret_cast<volatile LONG*>(&refs_)); }
    ULONG STDMETHODCALLTYPE Release() override { ULONG n=InterlockedDecrement(reinterpret_cast<volatile LONG*>(&refs_)); if(!n) delete this; return n; }
    HRESULT STDMETHODCALLTYPE Next(ULONG count, IExplorerCommand **out, ULONG *fetched) override { if(fetched)*fetched=0; if(!out)return E_POINTER; if(count==0)return S_OK; if(emitted_){out[0]=nullptr;return S_FALSE;} auto *command=new(std::nothrow) Command(true); if(!command)return E_OUTOFMEMORY; out[0]=command; emitted_=true; if(fetched)*fetched=1; return count==1?S_OK:S_FALSE; }
    HRESULT STDMETHODCALLTYPE Skip(ULONG count) override { if(count && !emitted_){emitted_=true;return count==1?S_OK:S_FALSE;} return S_FALSE; }
    HRESULT STDMETHODCALLTYPE Reset() override { emitted_=false; return S_OK; }
    HRESULT STDMETHODCALLTYPE Clone(IEnumExplorerCommand **out) override { if(!out)return E_POINTER; auto *copy=new(std::nothrow) CommandEnumerator(); if(!copy)return E_OUTOFMEMORY; copy->emitted_=emitted_; *out=copy; return S_OK; }
};
HRESULT Command::EnumSubCommands(IEnumExplorerCommand **commands) { if(!commands)return E_POINTER; *commands=nullptr; if(child_)return E_NOTIMPL; *commands=new(std::nothrow) CommandEnumerator(); return *commands?S_OK:E_OUTOFMEMORY; }

class Factory final : public IClassFactory {
    ULONG refs_=1; bool child_;
public:
    explicit Factory(bool child):child_(child){InterlockedIncrement(&g_objects);} ~Factory(){InterlockedDecrement(&g_objects);}
    HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid,void **out) override {if(!out)return E_POINTER;*out=nullptr;if(iid==IID_IUnknown||iid==IID_IClassFactory)*out=this;else return E_NOINTERFACE;AddRef();return S_OK;}
    ULONG STDMETHODCALLTYPE AddRef() override{return InterlockedIncrement(reinterpret_cast<volatile LONG*>(&refs_));}
    ULONG STDMETHODCALLTYPE Release() override{ULONG n=InterlockedDecrement(reinterpret_cast<volatile LONG*>(&refs_));if(!n)delete this;return n;}
    HRESULT STDMETHODCALLTYPE CreateInstance(IUnknown *outer,REFIID iid,void **out) override {if(outer)return CLASS_E_NOAGGREGATION;auto *object=new(std::nothrow) Command(child_);if(!object)return E_OUTOFMEMORY;HRESULT hr=object->QueryInterface(iid,out);object->Release();return hr;}
    HRESULT STDMETHODCALLTYPE LockServer(BOOL){return S_OK;}
};
extern "C" HRESULT __declspec(dllexport) WINAPI DllGetClassObject(REFCLSID clsid,REFIID iid,void **out){bool child;if(clsid==CLSID_Converter)child=false;else if(clsid==CLSID_ConvertSTL)child=true;else return CLASS_E_CLASSNOTAVAILABLE;auto *factory=new(std::nothrow) Factory(child);if(!factory)return E_OUTOFMEMORY;HRESULT hr=factory->QueryInterface(iid,out);factory->Release();return hr;}
extern "C" HRESULT __declspec(dllexport) WINAPI DllCanUnloadNow(){return g_objects==0?S_OK:S_FALSE;}
BOOL WINAPI DllMain(HINSTANCE,DWORD,LPVOID){return TRUE;}
