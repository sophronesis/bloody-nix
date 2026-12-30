# The derivation paths of the packages of nixpkgs, one slice of them. `scripts/nixpkgs_parity.sh` compares two
# evaluators with it. It looks at the top level only, or with `nested` also at everything in the package sets
# (`python3Packages`, `kdePackages` and all others with `recurseForDerivations`).
{
  nixpkgs,
  slice ? 0,
  slices ? 1,
  system ? "x86_64-linux",
  config ? { },
  set ? "",
  nested ? false,
  skip ? null,
}:
let
  top = import nixpkgs {
    inherit system;
    overlays = [ ];
    config = {
      allowAliases = false;
      allowUnfree = true;
    }
    // config;
  };
  pkgs = if set == "" then top else top.lib.getAttrFromPath (top.lib.splitString "." set) top;

  # evaluates `e`, or says that it cannot be evaluated
  try =
    e:
    let
      r = builtins.tryEval e;
    in
    if r.success then r.value else "failed";
  kind =
    v:
    try (
      if v.type or null == "derivation" then
        "package"
      else if nested && v.recurseForDerivations or false then
        "set"
      else
        "not a package"
    );
  show =
    path: v:
    let
      k = kind v;
    in
    if skip != null && builtins.match skip path != null then
      [ ]
    else if k == "set" then
      builtins.concatMap (name: show "${path}.${name}" v.${name}) (builtins.attrNames v)
    else
      [
        {
          name = path;
          value = if k == "package" then try v.drvPath else k;
        }
      ];

  # sets are opened here already, so that a big one is shared out between the slices
  all = builtins.concatMap (
    name:
    if kind pkgs.${name} == "set" then
      map (inner: {
        path = "${name}.${inner}";
        value = pkgs.${name}.${inner};
      }) (builtins.attrNames pkgs.${name})
    else
      [
        {
          path = name;
          value = pkgs.${name};
        }
      ]
  ) (builtins.attrNames pkgs);
  mine = builtins.filter (i: i - (i / slices) * slices == slice) (
    builtins.genList (i: i) (builtins.length all)
  );
in
builtins.listToAttrs (
  builtins.concatMap (
    i:
    let
      p = builtins.elemAt all i;
    in
    show p.path p.value
  ) mine
)
