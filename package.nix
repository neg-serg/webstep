# webstep — a local GUI agent loop: plan, act, verify. One goal, one window, a
# loop of VLM decisions routed through the host's llama-swap fleet.
#
# The loop is stdlib-only Python, so the package is a wrapper: the interpreter
# and the clipboard tool it shells out to ride in its PATH, and the caller's
# PATH stays behind them — `computer-use-linux` (the CUL binary, a release
# binary kept in ~/.local/bin), `hyprctl` (monitor scale) and the models are
# the session's, not this recipe's.
{
  lib,
  writeShellScriptBin,
  python3,
  wl-clipboard,
}:
let
  wrapper = writeShellScriptBin "webstep" ''
    export PATH="${
      lib.makeBinPath [
        python3
        wl-clipboard # wl-copy: Unicode paths in file pickers cannot be typed
      ]
    }:$PATH"
    exec ${python3}/bin/python3 ${./webstep.py} "$@"
  '';
in
wrapper.overrideAttrs (_: {
  meta = {
    description = "Local GUI agent loop (plan, act, verify) driving one window through computer-use-linux";
    homepage = "https://github.com/neg-serg/webstep";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = [ ];
    mainProgram = "webstep";
  };
})
