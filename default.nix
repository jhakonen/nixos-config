let
  inputs = (import ./.tack) // (import ./npins);
in
(inputs.nixpkgs.lib.evalModules {
  modules = [ (inputs.import-tree ./modules) ];
  specialArgs = {
    inherit inputs;
    inherit (inputs) self;
  };
}).config
