{
  lib,
  buildPythonPackage,
  fetchgit,
  freezegun,
  gettext,
  pytestCheckHook,
  pythonOlder,
  python,
  hatch-vcs,
  hatchling,
  coverage,
}:

buildPythonPackage rec {
  pname = "humanize";
  version = "4.12.3";
  format = "pyproject";

  disabled = pythonOlder "3.9";

  src = builtins.fetchGit {
    url = "/home/u/Dokumente/repos/humanize";
    rev = "a0de93a693c031a6b9496112573386fe3420057f";
    ref = "tmp";
  };

  nativeBuildInputs = [
    hatch-vcs
    hatchling
    gettext
  ];

  postBuild = ''
    scripts/generate-translation-binaries.sh
  '';

  postInstall = ''
    cp -r 'src/humanize/locale' "$out/${python.sitePackages}/humanize/"
  '';

  nativeCheckInputs = [
    freezegun
    pytestCheckHook
    coverage
  ];

  pythonImportsCheck = [ "humanize" ];

  meta = with lib; {
    description = "Python humanize utilities";
    homepage = "https://github.com/python-humanize/humanize";
    changelog = "https://github.com/python-humanize/humanize/releases/tag/${version}";
    license = licenses.mit;
    maintainers = with maintainers; [
      rmcgibbo
      Luflosi
    ];
  };
}
