{ pkgs, ... }:
let
  requests-ftp = pkgs.python3Packages.buildPythonPackage rec {
    pname = "requests-ftp";
    version = "0.3.1";
    pyproject = true;

    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-dQTOtcuopcATXtc4WWggp4xfK+ktebKflrqZsYPYBXo=";
    };

    build-system = with pkgs.python3Packages; [ setuptools ];
    dependencies = with pkgs.python3Packages; [ legacy-cgi requests ];

    pythonImportsCheck = [ "requests_ftp" ];
  };

  datalad = pkgs.python3Packages.toPythonApplication (
    pkgs.unstable.python3Packages.datalad.overridePythonAttrs (old: {
      dependencies = (old.dependencies or [ ]) ++ [ requests-ftp ];
    })
  );
in
{
  environment.systemPackages = [ datalad ];
}
