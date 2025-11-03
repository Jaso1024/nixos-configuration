{ ... }:

{
  # Forward-import the root hardware module; the module system supplies args.
  imports = [ ../../hardware-configuration.nix ];
}
