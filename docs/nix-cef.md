# Nix development shell and local packaging (CEF / WebKitGTK)

Enter the repository's Nix shell with `nix-shell`. It reuses the native build
dependencies from nixpkgs' OrcaSlicer package and provides nixpkgs' CEF binary
distribution to both the dependency and application CMake configurations.

Build the dependencies and application with:

```sh
./build_linux.sh -d -s
```

The CEF distribution is passed through `SLIC3R_CEF_ROOT`; CMake stages its
`Release` libraries and `Resources` beside the executable and into the install
tree. The wxWidgets CEF backend currently requires an X11 display. The shell
sets `GDK_BACKEND=x11` so the application uses XWayland when started from it.

The normal build remains WebKitGTK-based unless `SLIC3R_USE_CEF=ON` is passed to
both the dependency and application configurations.

## Local Nix packaging

`package.nix` wraps an existing local CMake install tree (`./build/OrcaSlicer`)
for quick testing on NixOS (it is not a pure from-source Nix build):

- WebKitGTK (default): `./package-nix.sh` (or `nix-build package.nix`)
- CEF: `./package-nix.sh --cef` (or `nix-build package.nix --arg useCef true`)

CEF uses its own persistent browser profile under wxWidgets' user-local data
directory. The current wxWidgets Chromium backend does not expose the per-view
user-agent override used by OrcaSlicer on other platforms, so CEF sends its
default Chromium user agent. Printer-specific WebKit cookie storage and the
WebKitGTK vue-resize workaround are not applied to CEF.

## Rebuilding after Nix garbage collection

`build/CMakeCache.txt` records absolute `/nix/store` paths for CEF and the other
build inputs. If garbage collection removes them, the existing build tree can no
longer be reconfigured or relinked as-is. Enter `nix-shell` again and rerun the
configure step (`./build_linux.sh -d -s`) before building. An already-built
`build/src/Release/orca-slicer` keeps working because `libcef.so` and the Python
runtime are copied next to the executable.
