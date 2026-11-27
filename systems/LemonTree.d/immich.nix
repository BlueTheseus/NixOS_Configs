# https://wiki.nixos.org/wiki/Immich
# https://mynixos.com/nixpkgs/options/services.immich
{ config, pkgs, ... }:
let
	USER = "Junior";
in {

	# ----- SYSTEM -----
	systemd.tmpfiles.rules = [
		# "d /folder/to/create <chmod-value> <user> <group>"
		"d /srv/immich       755 immich immich"
		"d /srv/immich/media 750 immich immich"
	];

	# ----- IMMICH -----
	services.immich = {
		enable = true;
		port = 42283;
		mediaLocation = "/srv/immich/media";
	};
}
