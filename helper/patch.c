/* Runs Ephinea's own updater (patchclient.dll) without its window.
 * Same calls as online.exe: SetCurrentPath, ConnectServer, PatchLoop until done.
 * usage: patch.exe <path to patchclient.dll> <game folder> <status file>
 * (Proton drops the output of programs it starts, hence the file.)
 * Writes "@P <total %> <file>" while working, then "@OK" or "@ERR <message>". */
typedef void *H; typedef unsigned short W; typedef unsigned long D; typedef long long I64;
#define IMP __declspec(dllimport)
#define API __stdcall
IMP H API CreateFileW(const W *, D, D, void *, D, D, H); IMP int API WriteFile(H, const void *, D, D *, void *);
IMP H API LoadLibraryW(const W *); IMP void *API GetProcAddress(H, const char *);
IMP W *API GetCommandLineW(void); IMP void API Sleep(D); IMP void API ExitProcess(unsigned); IMP D API GetTickCount(void);
IMP int API WideCharToMultiByte(unsigned, D, const W *, int, char *, int, const char *, int *);
IMP int API SetCurrentDirectoryW(const W *);

static H log;
static char buf[2048]; static W line[2048];
static int len(const char *s) { int n = 0; while (s[n]) n++; return n; }
static void out(const char *s) { D n; WriteFile(log, s, len(s), &n, 0); }
static void outw(const W *s) {
    if (s && WideCharToMultiByte(65001, 0, s, -1, buf, sizeof buf, 0, 0)) out(buf);
}
static void num(int v) {
    char t[12]; int i = 11; t[i] = 0;
    if (v < 0) v = 0;
    do t[--i] = '0' + v % 10; while (v /= 10);
    out(t + i);
}
static W *next(W **p) {          /* next command-line argument, quotes removed */
    W *s = *p, *start;
    while (*s == ' ') s++;
    if (*s == '"') { start = ++s; while (*s && *s != '"') s++; }
    else { start = s; while (*s && *s != ' ') s++; }
    if (*s) *s++ = 0;
    *p = s; return start;
}

void __cdecl start(void) {
    W *c = GetCommandLineW(), *p = line; int i;
    for (i = 0; i < 2047 && c[i]; i++) line[i] = c[i];
    next(&p); W *dll = next(&p), *dir = next(&p), *status = next(&p);
    log = CreateFileW(status, 0x40000000 /* write */, 3 /* share */, 0, 2 /* create */, 0x80, 0);
    if (log == (H)-1) ExitProcess(3);
    H m = LoadLibraryW(dll);
#define F(ret, name, args, sym) ret (API *name) args = (void *)GetProcAddress(m, sym)
    F(int, set_path, (const W *), "_PatchDLL_SetCurrentPath@4");
    F(void, connect, (int), "_PatchDLL_ConnectServer@4");
    F(void, loop, (void), "_PatchDLL_PatchLoop@0");
    F(int, state, (void), "_PatchDLL_IsPatching@0");
    F(W *, error, (void), "_PatchDLL_ErrorMessage@0");
    F(W *, file, (void), "_PatchDLL_CurrentFilename@0");
    F(I64, total, (void), "_PatchDLL_TotalPercentage@0");
    F(I64, size, (void), "_PatchDLL_TotalPatchSize@0");
    F(I64, written, (void), "_PatchDLL_TotalPatchWritten@0");
    if (!*dir || !m || !set_path || !connect || !loop || !state || !error || !file || !total || !size || !written) {
        out("@ERR The official updater could not be loaded.\n"); ExitProcess(2);
    }
    SetCurrentDirectoryW(dir);
    set_path(dir);
    connect(0);                  /* 0 = English */
    int s = state(), n = 0;
    I64 seen = -1; D since = GetTickCount();
    while (s == 1) {
        loop(); s = state();
        if (n++ % 20 == 0) { out("@P "); num((int)total()); out(" "); outw(file()); out("\n"); }
        Sleep(10);
        if (written() != seen) { seen = written(); since = GetTickCount(); }
        else if (GetTickCount() - since > 60000) {   /* the DLL itself never gives up */
            out("@ERR The update server stopped responding. Try again later.\n"); ExitProcess(1);
        }
    }
    if (s == -1) { out("@ERR "); outw(error()); out("\n"); ExitProcess(1); }
    if (written() != size()) {   /* the DLL reports a dropped connection as finished */
        out("@ERR The connection was lost. Run the update again to finish it.\n"); ExitProcess(1);
    }
    out("@OK\n"); ExitProcess(0);
}
