{ lib, python3Packages, fetchFromGitHub }:

let
  inherit (python3Packages) buildPythonApplication pythonOlder;

in
buildPythonApplication rec {
  pname = "pwgen-secure";
  version = "unstable-2022-01-27";

  # it needs `secrets` which was introduced in 3.6
  disabled = pythonOlder "3.6";

  # GH is newer than Pypi and contains both library *and* the actual program
  # whereas Pypi only has the library
  src = fetchFromGitHub {
    owner = "mjmunger";
    repo = "pwgen_secure";
    rev = "e3626cc4e9300f123b2ce8842c0e561a37254569";
    hash = "sha256-24D/ICiUJCSRzSZ7cL5mf9gYBZljOTMGP0q9ultJxj4=";
  };

  postPatch = ''
    shareDir=$out/share/${pname}

    substituteInPlace pwgen_secure/rpg.py \
      --replace "os.path.join(path, 'words.txt')" "os.path.join('$shareDir', 'words.txt')"
  '';

  propagatedBuildInputs = with python3Packages; [ docopt ];

  postInstall = ''
    install -Dm555 spwgen.py $out/bin/spwgen
    install -Dm444 pwgen_secure/words.txt -t $shareDir
  '';

  # there are no checks
  doCheck = false;

  meta = with lib; {
    description = "Secure password generation library to replace pwgen";
    homepage = "https://github.com/mjmunger/pwgen_secure/";
    license = licenses.mit;
    maintainers = with maintainers; [ peterhoeg ];
    mainProgram = "spwgen";
  };
}
