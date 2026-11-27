{ config, pkgs, ... }:
let
	USER = "Junior";
in {

	# ----- SYSTEM -----
	systemd.tmpfiles.rules = [
		# "d /folder/to/create <chmod-value> <user> <group>"
		"d /srv/samba/Family 755 root users"
		"d /srv/samba/Backups 755 root users"
	];

	# ----- SAMBA -----
	services.samba.settings = {
		"Family" = {
			path = "/srv/samba/Family";
			browseable = "yes";
			public = "no";
			"read only" = "no";
			"guest ok" = "no";
			"valid users" = "${USER}";
		};
		"Backups" = {
			path = "/srv/samba/Backups";
			browseable = "yes";
			public = "no";
			"read only" = "no";
			"guest ok" = "no";
			"valid users" = "${USER}";
		};
	};
}
