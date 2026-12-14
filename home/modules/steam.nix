{ lib, ... }:
{
  # - CS2D (Steam app 666220) is built with BlitzMax, whose audio driver
  #   dlopen()s only the legacy names "libopenal.so" / "libopenal.so.0".
  #   Steam's Linux Runtime (Soldier) ships "libopenal.so.1" only, so the
  #   game finds no audio backend and runs silent.
  #
  #   Put the missing unversioned name next to the game binary: that
  #   directory is on the game's LD_LIBRARY_PATH inside the runtime
  #   container. The target path exists only inside the pressure-vessel
  #   container (where CS2D actually runs), so this link is expected to
  #   dangle on the host.
  home.activation.cs2dOpenAl = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cs2d_dir="$HOME/.local/share/Steam/steamapps/common/CS2D"
    if [ -d "$cs2d_dir" ]; then
      ln -sfn /usr/lib/x86_64-linux-gnu/libopenal.so.1 "$cs2d_dir/libopenal.so"
    fi
  '';
}
