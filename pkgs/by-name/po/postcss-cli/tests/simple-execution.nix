{
  lib,
  postcss-cli,
  runCommand,
  autoprefixer,
}:

# TODO: use some builtin test thingies instead of manually checking the version
runCommand "${postcss-cli.pname}-tests" { meta.timeout = 60; } ''
  export PATH="$PATH:${autoprefixer}/bin"
  echo "$PATH"
  exit 1
  # get version of installed program and compare with package version
  claimed_version="$('${lib.getExe postcss-cli}' --version)"
  if [[ "$claimed_version" != "${postcss-cli.version}" ]]; then
    echo "Error: program version does not match package version ($claimed_version != ${postcss-cli.version})"
    exit 1
  fi

  # run basic help command
  '${lib.getExe postcss-cli}' --help > /dev/null

  # basic autoprefixer test
  # TODO: use TMPDIR instead
  config_dir="$(mktemp -d)"
  clean_up() {
    rm -rf "$config_dir"
  }
  trap clean_up EXIT
  echo "
    module.exports = {
      plugins: {
        'autoprefixer': { overrideBrowserslist: 'chrome 40' },
      },
    }
  " > "$config_dir/postcss.config.js"
  input='a{ user-select: none; }'
  expected_output='a{ -webkit-user-select: none; user-select: none; }'
  actual_output="$(echo $input | '${lib.getExe postcss-cli}' --no-map --config $config_dir)"
  if [[ "$actual_output" != "$expected_output" ]]; then
    echo "Error: autoprefixer did not output the correct CSS:"
    echo "$actual_output"
    echo "!="
    echo "$expected_output"
    exit 1
  fi

  # needed for Nix to register the command as successful
  touch $out
''
