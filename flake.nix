{
  description = "VinaMCU DFT Academy - SKY130 ASIC and DFT environment";

  inputs = {
    librelane.url = "github:librelane/librelane";
  };

  outputs = { self, librelane, ... }:
    let
      nix-eda = librelane.inputs.nix-eda;
    in
    {
      devShells = nix-eda.forAllSystems (
        system:
        let
          pkgs = import nix-eda.inputs.nixpkgs {
            inherit system;

            overlays = [
              nix-eda.overlays.default
              librelane.inputs.devshell.overlays.default
              librelane.overlays.default
            ];
          };
        in
        {
          default = pkgs.librelane-shell.override {
            extra-packages = with pkgs; [
              git
              gnumake
              iverilog
              verilator
              gtkwave
            ];

            extra-python-packages = ps: with ps; [
              pytest
              cocotb
              pyyaml
              numpy
            ];
          };
        }
      );
    };
}
