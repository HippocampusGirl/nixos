{ lib, buildGoModule, fetchFromGitHub }:
buildGoModule (finalAttrs: {
  pname = "garm-provider-openstack";
  version = "0.1.5";

  src = fetchFromGitHub {
    owner = "cloudbase";
    repo = "garm-provider-openstack";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r4dwtNhK5pONvyM8YlTIodc3lK9S1SvGI5UzGb/+UsQ=";
  };

  vendorHash = null;

  checkFlags = [ "-tags=testing" ];

  ldflags = [
    "-s"
    "-X github.com/cloudbase/garm-provider-openstack/provider.Version=v${finalAttrs.version}"
  ];

  meta = {
    description = "OpenStack external provider for GARM";
    homepage = "https://github.com/cloudbase/garm-provider-openstack";
    license = lib.licenses.asl20;
    mainProgram = "garm-provider-openstack";
  };
})
