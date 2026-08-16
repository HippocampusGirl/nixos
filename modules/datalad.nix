{ pkgs, ... }:
let
  python3Packages = pkgs.unstable.python3Packages;
  requests-ftp = python3Packages.buildPythonPackage rec {
    pname = "requests-ftp";
    version = "0.3.1";
    pyproject = true;

    src = pkgs.fetchPypi {
      inherit pname version;
      hash = "sha256-dQTOtcuopcATXtc4WWggp4xfK+ktebKflrqZsYPYBXo=";
    };

    build-system = with python3Packages; [ setuptools ];
    dependencies = with python3Packages; [ legacy-cgi requests ];

    pythonImportsCheck = [ "requests_ftp" ];
  };

  datalad = python3Packages.toPythonApplication (
    python3Packages.datalad.overridePythonAttrs (old: {
      dependencies = (old.dependencies or [ ]) ++ [ requests-ftp ];
    })
  );
in
{
  environment.systemPackages = [ datalad ];
}
