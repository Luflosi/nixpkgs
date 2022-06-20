{ lib, buildGoModule, fetchFromGitLab, file, libjpeg, libpng, libtiff, dcraw }:

buildGoModule rec {
  pname = "findimagedupes";
  version = "2020.06.29";

  src = fetchFromGitLab {
    owner = "opennota";
    repo = "findimagedupes";
    rev = "246ed15b86eccbd73bc5cbf4e97dacf9807fa748";
    sha256 = "sha256-YuQPoW33GGgQJm9ULrNN/18b3beKe/3KkTyUjiviD7s=";
  };

  vendorSha256 = "sha256-WsnblleAPtpavYe+32dhh6yFFd0wfn7f5lqQ02pGOs0=";

  runVend = true;

  buildInputs = [ file libjpeg libpng libtiff dcraw ];

  meta = with lib; {
    description = "Find visually similar or duplicate images";
    homepage = "https://gitlab.com/opennota/findimagedupes";
    license = licenses.gpl3Plus;
    platforms = platforms.unix;
    maintainers = with maintainers; [ Luflosi ];
  };
}
