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
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };

        riscvToolchain = pkgs.pkgsCross.riscv64.stdenv.cc;
      in
      {
        # Defines a development shell named 'default'
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Standard build tools
            gnumake

            # Kernel-specific dependencies
            ncurses # For `make menuconfig`
            pkg-config
            bison
            dpkg
            flex
            openssl
            libelf
            bc
            kmod
            rsync
            ubootTools # Provides `mkimage`

            riscvToolchain
          ];

          # This hook runs automatically when you enter the shell via `nix develop`
          shellHook = ''
            echo ""
            echo "--- RISC-V Linux Kernel Cross-Compilation Environment ---"

            # Set environment variables for the kernel's build system
            export ARCH=riscv
            export CROSS_COMPILE=${riscvToolchain.targetPrefix}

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
