{ lib
, buildGoModule
, fetchFromGitHub
, git
, sharness
, ipfs
, go-sleep
, poll-endpoint
, tree
, perlPackages
}:

buildGoModule rec {
  pname = "ipget";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "ipfs";
    repo = "ipget";
    rev = "v${version}";
    sha256 = "sha256-YD05HIVr99b8VmEJgzY2ClNv31I98d0NbfCk3XcB+xk=";
  };

  vendorSha256 = "sha256-bymHVWskCt7bf02CveMXl1VhZYhRSEH7xIoESh31iGg=";

  postPatch = ''
    substituteInPlace sharness/Makefile \
      --replace '$(T): clean-test-results deps' '$(T):' \
      --replace 'aggregate: clean-test-results $(T)' 'aggregate: $(T)'
    substituteInPlace sharness/lib/test-lib.sh \
      --replace 'shellquote' '${perlPackages.StringShellQuote}/bin/shell-quote'

    # main module (github.com/ipfs/ipget) does not contain package github.com/ipfs/ipget/sharness/dependencies
    rm -r sharness/dependencies
  '';

  checkInputs = [ git sharness ipfs go-sleep poll-endpoint tree ];

  checkPhase = ''
    #tree ..
    #env
    PATH="$PATH:$GOPATH/bin"
    type -a ipget
    cd sharness
    #mkdir lib/sharness/
    #ln -s '${sharness}/share/sharness/sharness.sh' 'lib/sharness/sharness.sh'
    cp -r '${sharness}/share/sharness/' 'lib/sharness/'
    ls -la lib/sharness/
    pwd
    substituteInPlace lib/sharness/sharness.sh \
      --replace '$(dirname "$0")' '$(dirname "''${BASH_SOURCE[0]}")' \
      --replace '# Public: Source directory of test code and sharness library.' 'echo $SHARNESS_TEST_SRCDIR; echo $0; echo $(dirname "$0")'
    TEST_VERBOSE=1 make
  '';

  meta = with lib; {
    description = "Retrieve files over IPFS and save them locally";
    homepage = "https://ipfs.io/";
    license = licenses.mit;
    maintainers = with maintainers; [ Luflosi ];
    platforms = platforms.unix;
  };
}
