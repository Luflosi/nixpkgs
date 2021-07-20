{ runCommand, autoprefixer }:

let
  inherit (autoprefixer) packageName version;
in

runCommand "${packageName}-simple-tests" { meta.timeout = 60; }
  ''
    # get version of installed program and compare with package version
    claimed_version="$(${autoprefixer}/bin/autoprefixer --version | awk '{print $2}')"
    if [[ "$claimed_version" != "${version}" ]]; then
      echo "Error: program version does not match package version ($claimed_version != ${version})"
      exit 1
    fi

    # run dummy commands
    ${autoprefixer}/bin/autoprefixer --help > /dev/null
    ${autoprefixer}/bin/autoprefixer --info > /dev/null

    # needed for Nix to register the command as successful
    touch $out
  ''
