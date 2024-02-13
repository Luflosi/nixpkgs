{ lib
, buildGoModule
, fetchFromGitHub
}:

buildGoModule rec {
  pname = "dnslink";
  version = "0.6.0";
  rev = "v${version}";

  src = fetchFromGitHub {
    owner = "dnslink-std";
    repo = "go";
    rev = "v${version}";
    hash = "sha256-aATnNDUogNS4jBoWxUAFYFMa2ZS0+th3XH+1KWqwfWQ=";
  };

  vendorHash = "sha256-RH55yfIO9jHLbjtEdUF5QpL5ILV5ctX2hBYBJWutmUA=";

  subPackages = [ "dnslink" ];

  postPatch = ''
    # This test requires an internet connection
    substituteInPlace dnslink_test.go --replace-fail \
      'func TestUDPLookup(t *testing.T) {' \
      'func TestUDPLookup(t *testing.T) {return'
  '';

  strictDeps = true;

  meta = with lib; {
    description = "The reference implementation for DNSLink in golang";
    homepage = "https://dnslink.dev/";
    license = with licenses; [ mit asl20 ];
    platforms = platforms.unix; # TODO: check
    mainProgram = "dnslink";
    maintainers = with maintainers; [ Luflosi ];
  };
}
