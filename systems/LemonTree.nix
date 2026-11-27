{ config, pkgs, lib, ... }:
let
	HOSTNAME = "LemonTree";
	HOSTID = "1b6ddb21"; # needed for zfs. generate with: head -c4 /dev/urandom | od -A none -t x4
	USER = "Junior";
	TIMEZONE = "America/Los_Angeles";
in {
	imports = [
		../modules/system_core.nix
		../modules/ssh.nix
		../modules/samba.nix

		./LemonTree.d/docker.nix
		./LemonTree.d/immich.nix
		./LemonTree.d/samba.nix
	];

	# ----- BOOT -----
	boot = {
		loader = {
			systemd-boot.enable = true;
			efi.canTouchEfiVariables = true;
		};
		# Optionally use a different kernel:
		#kernelPackages = pkgs.linuxPackages_latest_hardened;
		kernelParams = [ "copytoram" ];
		supportedFilesystems = [ "zfs" ]; # Optionally add ntfs
		zfs.forceImportRoot = false;
	};

	# ----- LOCALISATION -----
	time.timeZone = "${TIMEZONE}";
	
	# ----- NETWORKING -----
	networking = {
		hostName = "${HOSTNAME}";
		hostId = "${HOSTID}"; # for zfs. generated with: head -c4 /dev/urandom | od -A none -t x4
		firewall = {
			allowedTCPPorts = [ 80 81 443 ];
			allowedUDPPorts = [ 80 81 443 ];
		};
	};

	# ----- USERS -----
	users = {
		#mutableUsers = false;
		root.hashedPassword = "*"; # Disable root
		users = {
			"${USER}" = {
				isNormalUser = true;
				extraGroups = [ "networkmanager" "wheel" "docker" ];
				#hashedPasswordFile = "./LemonTree.d/${USER}.password";
			};
		};
	};
	
	# ----- SYSTEM -----
	security = {
		sudo.enable = false;
		doas = {
			enable = true;
			extraRules = [{
				users = [ "${USER}" ];
				keepEnv = true;
				persist = false;
			}];
		};
	};
	system = {
		copySystemConfiguration = true;
		autoUpgrade = {
			enable = true;
			allowReboot = true;
			dates = "Saturday 01:30 ${TIMEZONE}";
		};
	};
	nix = {
		settings = {
			allowed-users = [];
		};
		gc = {
			automatic = true;
			dates = "Saturday 04:00 ${TIMEZONE}";
			options = "--delete-older-than 30d";
		};
		# Auto-garbage collect when less than a certain amount of free space available
		extraOptions = ''
			min-free = ${toString (512 * 1024 * 1024)}
		'';
	};

	# ----- DOCUMENTATION -----
	documentation = {
		dev.enable = true;
		man = {
			cache.enable = true;
		};
	};

	# ----- EXTRA SYSTEM PACKAGES -----
	nixpkgs.config.allowUnfree = true;
	environment.systemPackages = with pkgs; [
		# ~ Info ~
		#exiftool #.................................... file metadata
		fastfetch
		#mediainfo

		# ~ Networking ~
		#cifs-utils #.................................. Samba
		#curl
		#dnsutils
		#mosh #........................................ Mobile shell (ssh replacement)
		#wget

		# ~ Utilities ~
		#borgbackup #.................................. Deduplicating archiver with compression and encryption
		#outils #...................................... Port of OpenBSD-exclusive tools -- included for md5
		rclone #....................................... Like rsync but for cloud storage services
		#restic #...................................... A backup program that is fast, efficient, and secure
		rsync
		#zstd #........................................ Zstandard real-time compression algorithm

		# ~ Productivity ~
		lf #........................................... file manager
		#nnn #......................................... minimal file manager
		tmux #......................................... widely-used terminal multiplexer
		#w3m #......................................... Text-mode web browser
	];
}
