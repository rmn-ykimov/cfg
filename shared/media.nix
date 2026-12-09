# Media on every host: video and audio, images, DjVu documents.
{
  packages = pkgs: [
    pkgs.ffmpeg
    pkgs.imagemagick
    # djvu2pdf was removed from nixpkgs (unmaintained); `ddjvu
    # -format=pdf` does the same
    pkgs.djvulibre
    #pkgs.blender
  ];
}
