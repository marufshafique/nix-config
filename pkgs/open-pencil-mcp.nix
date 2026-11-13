{ lib
, buildNpmPackage
, fetchurl
}:

buildNpmPackage rec {
  pname = "open-pencil-mcp";
  version = "0.16.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@open-pencil/mcp/-/mcp-${version}.tgz";
    hash = "sha256-xQFGsaUvFOF4Xvq0aOfUMjH7kgKpk/vl8JM0HN2BsZA=";
  };

  npmDepsHash = "sha256-pJg1rBhlpTmJXrwAkaAa7WH0kf5LfBiCtKSsUe/FwQE=";

  # The published npm tarball ships no lockfile; use a vendored one so
  # dependency versions stay pinned. Regenerate with:
  #   npm install --package-lock-only --ignore-scripts (inside the unpacked tarball)
  postPatch = ''
    cp ${./open-pencil-mcp.package-lock.json} package-lock.json
  '';

  dontNpmBuild = true;

  meta = with lib; {
    description = "OpenPencil MCP server: inspect, modify, and export design documents for AI agents";
    homepage = "https://github.com/open-pencil/open-pencil";
    license = licenses.mit;
    platforms = platforms.all;
    mainProgram = "openpencil-mcp";
  };
}
