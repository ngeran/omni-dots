{ config, pkgs, ... }:

let
  # thunar-archive-plugin only looks for *.tap files in its own compiled-in
  # libexec/thunar-archive-plugin directory, while xarchiver installs its tap
  # into xarchiver's own prefix. Copy xarchiver.tap into the plugin's libexec
  # directory so right-click "Extract Here" / "Create Archive" find xarchiver.
  thunarArchivePlugin = pkgs.thunar-archive-plugin.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      install -Dm755 ${pkgs.xarchiver}/libexec/thunar-archive-plugin/xarchiver.tap \
        "$out/libexec/thunar-archive-plugin/xarchiver.tap"
    '';
  });

  # nvim ships only a Terminal=true desktop entry. GLib starts those through a
  # fixed list of emulators (xterm, gnome-terminal, konsole, ...) that has no
  # ghostty, so Thunar resolves Markdown to nvim and then fails with "Unable to
  # find terminal required for application". This entry starts nvim inside
  # ghostty itself, the same `ghostty -e` call the Velocity launcher makes.
  nvimMarkdown = pkgs.makeDesktopItem {
    name = "nvim-markdown";
    desktopName = "Neovim in Ghostty";
    exec = "${pkgs.ghostty}/bin/ghostty -e nvim %F";
    icon = "nvim";
    categories = [ "Utility" "TextEditor" ];
    mimeTypes = [ "text/markdown" "text/x-markdown" ];
  };
in
{
  # ============================================================================
  # THUNAR FILE MANAGER CONFIGURATION
  # ============================================================================

  programs.thunar = {
    enable = true;
    plugins = [
      thunarArchivePlugin    # Adds "Create Archive" and "Extract Here" to right-click menu
      pkgs.thunar-volman     # Auto-management of removable drives (USB sticks, CDs)
    ];
  };

  # ============================================================================
  # SYSTEM SERVICES (The "Engine" under the hood)
  # ============================================================================

  services = {
    gvfs.enable = true;      # Required for Trash bin, network mounts, and mounting USB drives
    udisks2.enable = true;   # Required for physical disk management and partitioning
    tumbler.enable = true;   # The background daemon that generates file thumbnails
  };

  # Essential for Thunar to remember your settings (View preferences, side-pane width, etc.)
  programs.xfconf.enable = true;

  # ============================================================================
  # PACKAGES (Backends and UI Tools)
  # ============================================================================

  environment.systemPackages = with pkgs; [
    # --- GUI Frontends ---
    xarchiver               # The lightweight window that Thunar uses to show archive contents

    # --- Archiving Backends (Engines) ---
    zip                     # Tool for creating .zip files
    unzip                   # Tool for extracting .zip files
    p7zip                   # Standard 7-Zip implementation (Handles .7z, .zip, and more)
    unrar                   # Essential for extracting .rar files (common in downloads)
    zstd                    # Very fast modern compression used by many Linux distros
    xz                      # Standard high-compression format for Linux (.tar.xz)
    libarchive              # Provides 'bsdtar', a universal tool for many archive types

    # --- Thumbnailer Backends (Enrich the file manager) ---
    ffmpegthumbnailer       # Generates video thumbnails (shows a frame of the movie)
    poppler                 # Generates PDF document thumbnails
    libgsf                  # Generates thumbnails for ODF/Office documents
    webp-pixbuf-loader      # Allows Thunar to show thumbnails for .webp images

    # --- Markdown Reader ---
    nvimMarkdown            # Opens Markdown files in nvim inside ghostty (default for Markdown below)
  ];

  # Default archive files to xarchiver so double-clicking them opens it instead
  # of failing with "no suitable archive manager found".
  xdg.mime.defaultApplications = {
    "application/zip" = "xarchiver.desktop";
    "application/x-tar" = "xarchiver.desktop";
    "application/x-compressed-tar" = "xarchiver.desktop";
    "application/x-bzip2-compressed-tar" = "xarchiver.desktop";
    "application/x-xz-compressed-tar" = "xarchiver.desktop";
    "application/x-zstd-compressed-tar" = "xarchiver.desktop";
    "application/gzip" = "xarchiver.desktop";
    "application/x-7z-compressed" = "xarchiver.desktop";
    "application/x-rar" = "xarchiver.desktop";
    "application/vnd.rar" = "xarchiver.desktop";
    "application/x-xz" = "xarchiver.desktop";
    "application/x-bzip2" = "xarchiver.desktop";
    "application/zstd" = "xarchiver.desktop";

    # Markdown in nvim inside ghostty (nvimMarkdown above).
    "text/markdown" = "nvim-markdown.desktop";
    "text/x-markdown" = "nvim-markdown.desktop";
  };

  # ============================================================================
  # NIXOS SYSTEM POLISH
  # ============================================================================

  # This is a critical NixOS "hack":
  # It tells the system to link thumbnailer configuration files into a place 
  # where the 'tumbler' daemon can actually see them. Without this, you 
  # might install 'ffmpegthumbnailer' but still see no video icons.
  environment.pathsToLink = [ "/share/thumbnailers" ];
}
