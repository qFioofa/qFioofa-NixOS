{ pkgs, ... }:

let
  # plantuml 1.2026.3 in nixpkgs cannot export mindmaps to PDF
  # (UnsupportedOperationException in TextBlockExporter12026).
  plantuml = pkgs.plantuml.overrideAttrs (old: {
    version = "1.2026.10";
    src = pkgs.fetchurl {
      url = "https://github.com/plantuml/plantuml/releases/download/v1.2026.10/plantuml-1.2026.10.jar";
      hash = "sha256-6byeay63FejAySnz3LX8GSO+E/N1mbCcKTxm01TohoY=";
    };
  });
in
{
  home.packages = with pkgs; [
    plantuml
    graphviz
  ];
}
