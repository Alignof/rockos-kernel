# flake.nix
{
  description = "A flake for cross-compiling the Linux kernel for RISC-V";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    # Provides outputs for common systems (x86_64-linux, aarch64-linux, etc.)
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        # Import nixpkgs for the host system
        pkgs = import nixpkgs { inherit system; };

        # Define the cross-compilation package set for riscv64-linux
        riscvPkgs = pkgs.pkgsCross.riscv64;

      in
      {
        # Defines a development shell named 'default'
        devShells.default = riscvPkgs.mkShell {
          # Packages needed on the host machine to build the kernel.
          # The RISC-V toolchain itself is provided by `riscvPkgs`.
          nativeBuildInputs = with pkgs; [
            # Standard build tools
            gnumake

            # Kernel-specific dependencies
            ncurses # For `make menuconfig`
            bison
            dpkg
            flex
            openssl
            libelf
            bc
            kmod
            rsync
            ubootTools # Provides `mkimage`
          ];

          # This hook runs automatically when you enter the shell via `nix develop`
          shellHook = ''
            echo ""
            echo "--- RISC-V Linux Kernel Cross-Compilation Environment ---"

            # Set environment variables for the kernel's build system
            export ARCH=riscv
            export CROSS_COMPILE=${riscvPkgs.stdenv.cc.targetPrefix}
            export HOSTCFLAGS="-I${pkgs.openssl.dev}/include"
            export HOSTLDFLAGS="-L${pkgs.openssl.out}/lib"

            echo "  ARCH           = $ARCH"
            echo "  CROSS_COMPILE  = $CROSS_COMPILE"
            echo ""
            echo "You can now run 'make' commands for the RISC-V target."
            echo "-----------------------------------------------------------"
          '';
        };
      }
    );
}
