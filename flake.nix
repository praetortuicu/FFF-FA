{
  description = "Free-Form Flows & FlashAttention development environment";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            cudaSupport = false;  # No GPU on this machine!
          };
        };
        pythonEnv = pkgs.python312.withPackages (ps: with ps; [
          pytest
          numpy
          scipy
          matplotlib
          scikit-learn
          tqdm
          pandas
          h5py
          torch
          torchvision
          torchmetrics
          ninja
          cython
          setuptools
          wheel
          packaging
          pip
          ml-collections
          pyevtk
          lightning
          diffusers
          einops
          hydra-core
          imageio
          trimesh
          requests
        ]);
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pythonEnv
            pkgs.pkg-config
            pkgs.cmake
          ];
		  shellHook = ''
			  echo "Entering FFF + FlashAttention dev shell (CPU only)"
			  export PIP_PREFIX=$HOME/.local/pip-nix-shell
			  export PYTHONPATH="$PIP_PREFIX/lib/python3.12/site-packages:$PYTHONPATH"
			  export PATH="$PIP_PREFIX/bin:$PATH"
			  pip install --prefix=$PIP_PREFIX --quiet geomstats
			  pip install --prefix=$PIP_PREFIX --quiet git+https://github.com/LarsKue/lightning-trainable.git
		'';
        };
      }
    );
}
